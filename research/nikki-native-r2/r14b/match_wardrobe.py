import json,pathlib,base64,io,re,collections
import numpy as np
from PIL import Image,ImageDraw
P=pathlib.Path;import argparse;parser=argparse.ArgumentParser();parser.add_argument('--baseline',type=P,required=True);parser.add_argument('--native',type=P,required=True);parser.add_argument('--out',type=P,required=True);args=parser.parse_args();s=args.baseline.read_text();d=json.loads(s[s.index('const D=')+8:s.index(';if(!D)')]);root=args.native;m=json.loads((root/'manifest.json').read_text());refs=[i for i in d['r9']['items'] if i['id'].startswith(('N','C'))];
def im(k):return Image.open(io.BytesIO(base64.b64decode(d['assets'][k].split(',')[1]))).convert('RGBA')
def mask(i):return np.asarray(i.getchannel('A')).astype(np.float32)/255
ref=[]
for i in refs:
 ims=[im(k) for k in i['layers']];ref.append((i,ims,[mask(x) for x in ims]))
from PIL import ImageOps
# Match visible silhouette at native pixel scale using bbox centroid alignment, and normalized alpha to select reference.
def feat(im):
 a=im.getchannel('A');box=a.point(lambda v:255 if v>16 else 0).getbbox()
 if not box:return None
 cropped=a.crop(box);v=np.asarray(cropped.resize((64,64),Image.Resampling.BILINEAR),np.float32)/255
 return box,v
refdata=[]
for i,ims,b in ref:
 ff=[feat(im) for im in ims];refdata.append((i,ims,ff))
rows=[]
for c in m['items']:
 ls=[l for l in c['layers'] if l['suffix']!=0];ims=[Image.open(root/l['path']).convert('RGBA') for l in ls];ff=[feat(im) for im in ims];matches=[]
 if any(x is None for x in ff):rows.append({'id':c['id'],'matches':[]});continue
 for i,ri,b in refdata:
  if len(ff)!=len(b) or any(x is None for x in b):continue
  dims=[(f[0][2]-f[0][0],f[0][3]-f[0][1]) for f in ff];rd=[(f[0][2]-f[0][0],f[0][3]-f[0][1]) for f in b]
  # same native-scale shape only; tolerate dimensions within 12% (or 3px)
  if any(abs(x-y)>max(3,.12*y) for a,z in zip(dims,rd) for x,y in zip(a,z)):continue
  sim=sum(np.minimum(x[1],y[1]).sum() for x,y in zip(ff,b))/max(1,sum(np.maximum(x[1],y[1]).sum() for x,y in zip(ff,b)))
  # use translation to match bbox centers, average offset across layers in coordinate system
  shifts=[]
  for cand,reference,cf,rf in zip(ims,ri,ff,b):
   cx=(cf[0][0]+cf[0][2])/2-cand.width/2;cy=(cf[0][1]+cf[0][3])/2-cand.height/2
   rx=(rf[0][0]+rf[0][2])/2-reference.width/2;ry=(rf[0][1]+rf[0][3])/2-reference.height/2
   shifts.append([rx-cx,ry-cy])
  shift=np.mean(shifts,axis=0);spread=max(np.linalg.norm(np.array(x)-shift) for x in shifts)
  if spread>3:continue
  matches.append({'sim':float(sim),'ref':i['id'],'slot':i['slot'],'offset':[float(x) for x in shift],'dims':dims,'refdims':rd})
 matches.sort(key=lambda x:x['sim'],reverse=True);rows.append({'id':c['id'],'matches':matches[:3]})
args.out.write_text(json.dumps(rows,indent=2));print(len(rows),sum(bool(r["matches"]) for r in rows))
