#!/usr/bin/env python3
"""R14B.2 private garment calibration. The plan is authored, not source metadata."""
import argparse, pathlib, json, hashlib, base64, io, copy, re, colorsys, collections
from PIL import Image
import numpy as np
P=pathlib.Path; p=argparse.ArgumentParser();p.add_argument('--baseline',type=P,required=True);p.add_argument('--native',type=P,required=True);p.add_argument('--matches',type=P,required=True);p.add_argument('--out',type=P,required=True);p.add_argument('--plan',type=P,default=P(__file__).with_name('plan.txt'));p.add_argument('--approved',type=P);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
sha=lambda b:hashlib.sha256(b).hexdigest();raw=a.baseline.read_bytes();assert sha(raw)=='a571a7a1f4e37df7c31f81bc11626f502fef8d7fa14e62130428191c67a80de4';s=raw.decode();start=s.index('const D=')+8;end=s.index(';if(!D)',start);d=json.loads(s[start:end]);before=copy.deepcopy(d['r9']['items']);assert len(before)==165;by={i['id']:i for i in before};prev={i.get('sourceId') for i in before if i['id'].startswith('W')};manifest=json.loads((a.native/'manifest.json').read_text());rows={r['id']:r for r in manifest['items']};remaining=set(rows)-prev;assert len(remaining)==510;matches={i['id']:i['matches'] for i in json.loads(a.matches.read_text())};plan={}
for line in a.plan.read_text().splitlines():
 if not line or line.startswith('#'):continue
 slot,style,mode,ids=line.split('|');
 for id in map(int,ids.split()):
  if id not in remaining:continue
  assert id not in plan;plan[id]=(int(slot),style,mode)
accepted=set(map(int,a.approved.read_text().split())) if a.approved else None
# These are independently authored style families, deliberately not inferred native stats.
styles={'casual':([-2,0,0,-1,0],['casual','tea']),'cute':([1,1,-3,-2,-1],['cute','garden','tea']),'retro':([1,2,1,-1,1],['retro','tea','formal']),'traditional':([3,2,1,-2,0],['traditional','formal','festival']),'school':([-1,0,-2,-2,0],['school','cute','casual']),'sport':([-2,-3,-1,-2,0],['sport','street','casual']),'office':([-1,2,2,-2,0],['office','formal','casual']),'party':([2,2,2,1,-1],['party','formal','retro']),'winter':([-1,1,1,-2,3],['winter','retro','casual']),'formal':([2,3,2,-1,0],['formal','party','office']),'street':([0,-2,1,0,0],['street','casual','sport'])}
labels=['Tóc','Áo','Áo khoác','Váy liền','Trang phục dưới','Tất','Giày','Phụ kiện đầu','Khuyên tai','Trang sức cổ','Phụ kiện tay'];style_names={'casual':'thường ngày','cute':'ngọt ngào','retro':'hoài cổ','traditional':'cổ điển Á Đông','school':'học đường','sport':'thể thao','office':'công sở','party':'dạ tiệc','winter':'mùa đông','formal':'trang trọng','street':'đường phố'};colors={'white':'trắng','black':'đen','gray':'xám','brown':'nâu','pink':'hồng','red':'đỏ','yellow':'vàng','green':'lục','blue':'lam','purple':'tím','neutral':'trung tính'}
# Coverage/slot metadata is taken only from the existing independent R10 engine's matching slot.
refs={k:[x for x in before if x['slot']==k and x['id'][0]!='V'] for k in range(11)}
def read(k):return Image.open(io.BytesIO(base64.b64decode(d['assets'][k].split(',',1)[1]))).convert('RGBA')
def bbox(im):return im.getchannel('A').point(lambda v:255 if v>16 else 0).getbbox()
def fbox(im,b):return [b[0]-im.width/2,b[1]-im.height/2,b[2]-im.width/2,b[3]-im.height/2]
def globalbb(i):
 im=read(i['layers'][0]);b=fbox(im,bbox(im));x=(i['pos'][0]-645.5)/2;y=(913.5-i['pos'][1])/2;return [b[0]+x,b[1]+y,b[2]+x,b[3]+y]
refboxes={i['id']:globalbb(i) for i in before if i['id'][0]!='V'}
def color(im):
 arr=np.array(im);pix=arr[arr[:,:,3]>150,:3];
 if not len(pix):return 'neutral'
 # alpha-weighted dominant color class; this is not a hand-authored native color field.
 pix=pix[::max(1,len(pix)//2000)]/255.;cnt=collections.Counter()
 for r,g,b in pix:
  h,ss,v=colorsys.rgb_to_hsv(r,g,b)
  if v<.22:c='black'
  elif ss<.13:c='white' if v>.82 else 'gray'
  elif v>.7 and ss<.42 and (h>.87 or h<.04):c='pink'
  elif h<.045 or h>.955:c='red' if v>.55 else 'brown'
  elif h<.13:c='yellow' if v>.78 else 'brown'
  elif h<.2:c='yellow'
  elif h<.46:c='green'
  elif h<.73:c='blue'
  elif h<.87:c='purple'
  else:c='pink'
  cnt[c]+=1
 return cnt.most_common(1)[0][0]
def uri(b):return 'data:image/png;base64,'+base64.b64encode(b).decode()
# Per-category anatomical fit. The complete front layer stays at native scale. All layers share one pivot.
# Visible top/foot landmarks calibrated against existing R10–R14 render coordinates.
# Don't automatically activate face, ambiguous tiny accessories, or unsupported secondary depths.
reports=[];added=[]
for id in sorted(remaining):
 row=rows[id];ls=[l for l in row['layers'] if l['suffix']!=0];base={'id':id,'layers':ls,'proposals':matches[id]}
 if id not in plan:reports.append(base|{'status':'HOLD','reason':'unsupported or ambiguous anatomy/category after contact-sheet review'});continue
 slot,style,mode=plan[id];base.update(slot=slot,style=style,anchor_mode=mode)
 if len(ls)>2 or (len(ls)>1 and slot in [5,6,8,9,10]):reports.append(base|{'status':'HOLD','reason':'secondary layer lacks a supported depth in preserved composer'});continue
 pics=[Image.open(a.native/l['path']).convert('RGBA') for l in ls];b=bbox(pics[0]);
 if not b:reports.append(base|{'status':'HOLD','reason':'empty primary alpha'});continue
 x1,y1,x2,y2=fbox(pics[0],b);w=x2-x1;h=y2-y1
 # reference of same category with closest actual silhouette, if an existing proposal agrees with the reviewed category.
 good=[r for r in matches[id] if r['slot']==slot and r['ref'] in by];ref=by[good[0]['ref']] if good else min(refs[slot],key=lambda r:abs((refboxes[r['id']][2]-refboxes[r['id']][0])-w)+.5*abs((refboxes[r['id']][3]-refboxes[r['id']][1])-h))
 rb=refboxes[ref['id']];cx=(x1+x2)/2;cy=(y1+y2)/2
 # Use crown/top garment landmark; for asymmetric hair and long dresses, upper alpha rows determine horizontal alignment.
 arr=np.array(pics[0].getchannel('A'));top=arr[b[1]:min(b[3],b[1]+max(20,min(70,int(h*.32))))];ys,xs=np.where(top>32);crown=(float(np.median(xs))-pics[0].width/2) if len(xs) else cx
 if mode=='head':
  # Long asymmetric styles anchored by crown instead of overall width; preserve upper silhouette at original hairline.
  tx=3.5-crown;ty=-410-y1
 elif mode in ('neck','collar','strap'):
  target=-270 if mode=='neck' else -288 if mode=='collar' else -235
  if good and good[0]['sim']>=.70 and abs(rb[1]-target)<=27:target=rb[1]
  tx=(rb[0]+rb[2])/2-cx if good and good[0]['sim']>=.70 else 1.5-crown
  ty=target-y1
 elif mode=='waist':
  tx=6.5-crown;ty=-108-y1
 elif mode=='foot':tx=2.0-cx;ty=408-y2
 elif mode=='shoe':tx=0-cx;ty=(rb[3] if good and good[0]['sim']>.7 else 414)-y2
 elif mode=='hat':tx=(rb[0]+rb[2])/2-cx;ty=rb[1]-y1
 elif mode=='ear':tx=2-cx;ty=-318-y1
 elif mode=='necklace':tx=-8-cx;ty=-273-y1
 else:tx=(rb[0]+rb[2])/2-cx;ty=(rb[1]+rb[3])/2-cy
 pos=[round(645.5+2*tx,3),round(913.5-2*ty,3)]
 # broad anatomical bounds only: visual gates are separate and mandatory. Oversized primary layer may be an authentic costume, not auto rejected.
 reason=None
 if slot==0 and (w<95 or h<90):reason='head silhouette too small for existing body'
 if slot in (5,6) and not (145<=w<=205):reason='pair-foot width inconsistent with fixed foot separation'
 if slot in (7,8,9,10):reason='accessory pivot ambiguous; separate detailed placement needed'
 if slot==4 and mode=='waist' and h>270 and id in [10435,10766,11242]:reason='suspender top origin needs separate anchor'
 if id in [11026]:reason='default hairstyle already present, avoid duplicate'
 profile=copy.deepcopy(ref['style10']);axes,tags=styles[style];axes=list(axes);tags=list(tags);col=color(pics[0]);
 if slot==5:axes[4]=max(-2,min(3,round((h-260)/95)));tags=list(dict.fromkeys(tags+(['winter'] if h>420 else ['school'] if h>230 else ['summer'])))
 if slot==6:axes[4]=max(-2,min(3,round((h-165)/55)))
 if slot==3 and h>470:axes[0]=max(1,axes[0]);axes[1]=max(1,axes[1]);tags=list(dict.fromkeys(tags+['formal']))
 if slot==4 and h>260:axes[4]=max(0,axes[4]);
 profile.update(axes=axes,tags=tags,color=col,provenance='R14B.2 independent visual category + style family + measured color; not original metadata')
 base.update(reference=ref['id'],pos=pos,profile=profile,bbox=b,similarity=good[0]['sim'] if good else None)
 if reason:reports.append(base|{'status':'HOLD','reason':reason});continue
 if accepted is not None and id not in accepted:reports.append(base|{'status':'HOLD','reason':'visual fit not accepted after preview'});continue
 item=copy.deepcopy(ref);keys=[]
 for l in ls:
  raw=(a.native/l['path']).read_bytes();assert sha(raw)==l['sha256'];key=f'W{id}_{l["suffix"]}';d['assets'][key]=uri(raw);keys.append(key)
 icon=next((l for l in row['layers'] if l['suffix']==0),None);ik=keys[0]
 if icon:
  raw=(a.native/icon['path']).read_bytes();assert sha(raw)==icon['sha256'];ik=f'W{id}_icon';d['assets'][ik]=uri(raw)
 for k in ['base','cloth']:item.pop(k,None)
 item.update(id='W'+str(id),sourceId=id,name=f'{labels[slot]} {colors[col]} · {style_names[style]} {id}',pos=pos,layers=keys,icon=ik,method='shop',rarity=2,price=320,origin='R14B.2 · ảnh bundle gốc; neo giải phẫu và hồ sơ Atelier thiết kế',style10=profile)
 added.append(item);reports.append(base|{'status':'INTEGRATED' if accepted is not None else 'PROVISIONAL','reason':'anatomical fit; visual gate required' if accepted is None else 'runtime contact-sheet accepted'})
assert d['r9']['items']==before;d['r9']['items']+=added;assert len({i['id'] for i in d['r9']['items']})==len(d['r9']['items']);
t=s[:start]+'/*DATA*/null'+s[end:];t=t.replace('FASHION JOURNEY / R14B','FASHION JOURNEY / R14B.2',1).replace('Nikki_Atelier_R14B_Save.json','Nikki_Atelier_R14B2_Save.json',1)
file=a.out/'Nikki_R14B2_PRIVATE.html';file.write_text(t.replace('/*DATA*/null',json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/'),1),encoding='utf-8')
r={'baseline_sha256':sha(raw) if False else sha(a.baseline.read_bytes()),'source':manifest['source'],'remaining_reviewed':510,'classified':len(plan),'proposed':sum('pos'in x for x in reports),'added':len(added),'total':len(d['r9']['items']),'hold':510-len(added),'unchanged_165':True,'original_source_metadata_invented':False,'html_sha256':sha(file.read_bytes()),'html_bytes':file.stat().st_size,'candidate_status':reports}
(a.out/'build-receipt.json').write_text(json.dumps(r,ensure_ascii=False,indent=2));print({k:v for k,v in r.items() if k!='candidate_status'})
