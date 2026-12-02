"""Naru Studio visual-track compiler and atlas audit.

Original implementation informed by spritefx timeline/audit and pixelfx authoring.
The simulation remains the sole authority for cast, release and damage.
"""
import hashlib, math, pathlib
from PIL import Image, ImageChops
import studio

ANCHORS={'hand','target-body','target-ground','release-origin','projectile'}
PHASES={'cast','release','contact','travel'}
MODES={'progress','loop','age'}
SCALES={'fixed','actor','reach','sky'}

def compile_tracks(spec, clips, authority):
 studio.require(spec['schema']==1,'choreography schema')
 result={}
 for family, definition in spec['families'].items():
  ids=definition['skill_ids']
  studio.require(ids and len(set(ids))==len(ids),'invalid skill IDs')
  for sid in ids:studio.require(sid in authority,'unknown skill '+sid)
  tracks=definition['tracks'];names=set()
  studio.require(set(t['phase'] for t in tracks)>={'cast','contact'},'missing mandatory phase '+family)
  for t in tracks:
   studio.require(t['id'] not in names,'duplicate track '+t['id']);names.add(t['id'])
   studio.require(t['phase'] in PHASES and t['anchor'] in ANCHORS and t['mode'] in MODES and t['scale_by'] in SCALES,'invalid track '+t['id'])
   studio.require(t['clip'] in clips,'unknown clip '+t['clip'])
   asset=clips[t['clip']]
   studio.require(asset.get('kind')!='authored-master' or asset.get('runtime_allowed') is True,'unapproved authored master '+t['clip'])
   a,b=t['frames'];n=clips[t['clip']]['frames']
   studio.require(0<=a<=b<n,'frame range '+t['id'])
   x,y=t['window'];studio.require(0<=x<y and (y<=1 if t['phase']=='cast' else y<=2.0),'window '+t['id'])
   studio.require(0<t['scale']<=3 and 0<=t['alpha']<=1 and t['rotation'] in ('none','direction'),'scale/rotation '+t['id'])
   studio.require(0<=t.get('fade_in',0)<=1 and 0<=t.get('fade_out',0)<=1,'fade range')
   for k in ('offset_y','offset_y_from','offset_y_to'):
    studio.require(-512<=t.get(k,0)<=512,'anchor offset '+t['id'])
   studio.require(not(t['phase']=='cast' and t['clip'] in ('kirin-channel',) and b>=clips[t['clip']]['contact']),'early ground impact')
  result[family]={'skill_ids':ids,'tracks':tracks,'pose_requirements':definition['pose_requirements'],'holds':definition.get('holds',[]),'authority':{sid:{'cast_s':authority[sid].get('cast_s'),'target':authority[sid].get('target'),'range_m':authority[sid].get('range_m')} for sid in ids}}
 return result

def audit_atlas(path,meta):
 cell=meta['cell'];cols=meta['columns'];n=meta['frames'];ax,ay=meta['anchor']
 metrics=[];prev=None;hashes=set();jumps=[];ink_peak=0;low_contrast=0
 with Image.open(path) as sheet:
  sheet=sheet.convert('RGBA')
  for i in range(n):
   x=i%cols*cell;y=i//cols*cell
   im=sheet.crop((x,y,x+cell,y+cell))
   hashes.add(hashlib.sha256(im.tobytes()).hexdigest())
   alpha=im.getchannel('A')
   mask=alpha.point(lambda a:255 if a>=96 else 0)
   box=mask.getbbox();count=mask.histogram()[255]
   bright=sum(1 for r,g,b,a in im.getdata() if a>=96 and max(r,g,b)>=210 and min(r,g,b)>=130)
   metrics.append({'frame':i,'ink_px':count,'bright_px':bright,'bounds':None if not box else [box[0]-ax,box[1]-ay,box[2]-ax,box[3]-ay]})
   ink_peak=max(ink_peak,count)
   if prev is not None:
    union=ImageChops.lighter(prev,mask).histogram()[255]
    diff=ImageChops.difference(prev,mask).histogram()[255]
    if union>=64:jumps.append(round(diff/union,3))
   prev=mask
 peak=max(metrics,key=lambda x:x['ink_px'])
 warnings=[]
 if ink_peak<24:warnings.append('small solid silhouette')
 if peak['bright_px']<8:warnings.append('weak bright core at peak coverage')
 if any(m['bounds'] and (m['bounds'][0]==-ax or m['bounds'][1]==-ay or m['bounds'][2]==cell-ax or m['bounds'][3]==cell-ay) for m in metrics):warnings.append('solid ink touches atlas edge')
 if max(jumps,default=0)>0.9:warnings.append('large silhouette jump; inspect timing, lightning may be intentional')
 return {'frames':n,'distinct':len(hashes),'peak_ink':peak,'max_change':max(jumps,default=0),'warnings':warnings,'per_frame':metrics,'art_approval':False}
