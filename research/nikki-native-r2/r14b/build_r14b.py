#!/usr/bin/env python3
import argparse, pathlib, json, hashlib, base64, io, re, copy, html
from PIL import Image
P=pathlib.Path;p=argparse.ArgumentParser();p.add_argument('--baseline',type=P,required=True);p.add_argument('--native',type=P,required=True);p.add_argument('--out',type=P,required=True);p.add_argument('--plan',type=P,default=P(__file__).with_name('profiles.txt'));p.add_argument('--matches',type=P,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
assert hashlib.sha256(a.baseline.read_bytes()).hexdigest()=='727709930834542e361b1d879791d382bebcde862c184a05ef489d6d5b0d7042'
s=a.baseline.read_text();start=s.index('const D=')+8;end=s.index(';if(!D)',start);d=json.loads(s[start:end]);orig=copy.deepcopy(d['r9']['items']);oldD=hashlib.sha256(json.dumps({k:v for k,v in d.items() if k not in ['r9','assets']},sort_keys=True).encode()).hexdigest();by={i['id']:i for i in orig};manifest=json.loads((a.native/'manifest.json').read_text());cands={x['id']:x for x in manifest['items']};assert len(cands)==547
for row in cands.values():
 for l in row['layers']:assert hashlib.sha256((a.native/l['path']).read_bytes()).hexdigest()==l['sha256']
match={x['id']:x['matches'] for x in json.loads(a.matches.read_text())};assets=d['assets'];added=[];receipts=[]
def im(k):return Image.open(io.BytesIO(base64.b64decode(assets[k].split(',',1)[1]))).convert('RGBA')
def uri(raw):return 'data:image/png;base64,'+base64.b64encode(raw).decode()
def bb(x):return x.getchannel('A').point(lambda v:255 if v>16 else 0).getbbox()
def union(ims):
 # Coordinates relative to texture pivot (center), source native pixel units.
 boxes=[bb(im) for im in ims];return [min(b[0]-i.width/2 for b,i in zip(boxes,ims)),min(b[1]-i.height/2 for b,i in zip(boxes,ims)),max(b[2]-i.width/2 for b,i in zip(boxes,ims)),max(b[3]-i.height/2 for b,i in zip(boxes,ims))]
for line in a.plan.read_text().splitlines():
 if not line or line.startswith('#'):continue
 fields=line.split('|');id,ref,name,axes,tags,color,mode=fields[:7];id=int(id);item=copy.deepcopy(by[ref]);row=cands[id];ls=[l for l in row['layers'] if l['suffix']!=0];pics=[Image.open(a.native/l['path']).convert('RGBA') for l in ls];rims=[im(k) for k in item['layers']];assert len(pics)==len(rims),(id,ref)
 b,r=union(pics),union(rims);dx=(r[0]+r[2]-b[0]-b[2])/2;dy=r[1]-b[1] if mode=='top' else r[3]-b[3] if mode=='bottom' else (r[1]+r[3]-b[1]-b[3])/2
 if len(fields)>7:dx+=float(fields[7]);dy+=float(fields[8])
 pos=[round(item['pos'][0]+2*dx,3),round(item['pos'][1]-2*dy,3)];keys=[]
 for l in ls:
  k=f'W{id}_{l["suffix"]}';assets[k]=uri((a.native/l['path']).read_bytes());keys.append(k)
 icon=next((l for l in row['layers'] if l['suffix']==0),None);ik=f'W{id}_icon' if icon else keys[0]
 if icon:assets[ik]=uri((a.native/icon['path']).read_bytes())
 for k in ['base','cloth']:item.pop(k,None)
 item.update(id='W'+str(id),sourceId=id,name=name,pos=pos,layers=keys,icon=ik,method='shop',rarity=2,price=320,origin='R14 · ảnh bundle gốc; neo và hồ sơ phong cách do Atelier thiết kế',style10={**item['style10'],'axes':list(map(int,axes.split(','))),'tags':tags.split(','),'color':color,'provenance':'R14 independent visual review; not native metadata'})
 added.append(item);receipts.append({'id':id,'reference':ref,'slot':item['slot'],'pos':pos,'mode':mode,'offset':[dx,dy],'native_layers':ls,'profile':item['style10'],'similarity':next((x['sim'] for x in match[id] if x['ref']==ref),None)})
d['r9']['items']+=added;assert d['r9']['items'][:128]==orig and len(orig)==128;assert len({i['id'] for i in d['r9']['items']})==len(d['r9']['items']);assert oldD==hashlib.sha256(json.dumps({k:v for k,v in d.items() if k not in ['r9','assets']},sort_keys=True).encode()).hexdigest()
t=s[:start]+'/*DATA*/null'+s[end:];t=t.replace("i.id.startsWith('C')?'Mẫu phục hồi'","(i.id.startsWith('C')||i.id.startsWith('W'))?'Mẫu phục hồi'",1).replace('FASHION JOURNEY / R13A','FASHION JOURNEY / R14B',1).replace('Nikki_Atelier_R13A_Save.json','Nikki_Atelier_R14B_Save.json',1)
# Read-only runtime catalogue API: uses the same real composer, not a drawn imitation.
marker='window.NikkiR9={snapshot:';assert marker in t;t=t.replace(marker,"window.NikkiR14={preview:(eq,c,s)=>composeAvatar11(eq,c,s)};"+marker,1)
f=a.out/'Nikki_R14B_PRIVATE.html';f.write_text(t.replace('/*DATA*/null',json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/'),1),encoding='utf-8')
ids={i['sourceId'] for i in added};status=[{'id':id,'status':'INTEGRATED' if id in ids else 'HOLD','proposals':match[id],'layers':cands[id]['layers']} for id in sorted(cands)]
report={'source':manifest['source'],'baseline_sha256':hashlib.sha256(a.baseline.read_bytes()).hexdigest(),'native_candidates':len(cands),'native_layers':manifest['layer_count'],'icons':manifest['icons'],'added':len(added),'hold':len(cands)-len(added),'total_atelier':len(d['r9']['items']),'legacy_items':len(d['items']),'unchanged_128':True,'native_scoring_unchanged':True,'authored_profiles':receipts,'candidate_status':status,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'html_bytes':f.stat().st_size};(a.out/'build-receipt.json').write_text(json.dumps(report,ensure_ascii=False,indent=2));print({k:v for k,v in report.items() if k not in ['authored_profiles','candidate_status']})
