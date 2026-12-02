"""Naru adapter for the exact TND V2 Studio. No new pixel renderer."""
import argparse, hashlib, json, pathlib, shutil, subprocess, sys
import studio
import visual_timeline
import master_authoring
import authored_intake
from PIL import Image, ImageDraw
HERE=pathlib.Path(__file__).resolve().parent
ROOT=HERE.parents[2]
OUT=ROOT/'assets'/'production'/'pixel_vfx'
EVIDENCE=ROOT/'art'/'vfx'/'pixel_source_evidence'
BATCH=HERE/'batches'/'lightning-production.json'
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--source',required=True,type=pathlib.Path)
 p.add_argument('--cache',required=True,type=pathlib.Path)
 a=p.parse_args()
 OUT.mkdir(parents=True,exist_ok=True);EVIDENCE.mkdir(parents=True,exist_ok=True)
 stage=EVIDENCE/'studio-batch'
 stage.mkdir(exist_ok=True)
 command=[sys.executable,str(HERE/'batch.py'),'bake','--batch',str(BATCH),'--source',str(a.source.resolve()),'--out',str(stage),'--cache',str(a.cache.resolve())]
 subprocess.run(command,check=True)
 cold=studio.load(stage/'studio-batch-report.json')
 studio.dump(EVIDENCE/'cold-report.json',cold)
 subprocess.run(command,check=True)
 warm=studio.load(stage/'studio-batch-report.json')
 studio.require(warm['baked']==0 and warm['hits']==warm['effects'],'warm replay failed')
 studio.dump(EVIDENCE/'warm-report.json',warm)
 manifest={'schema':1,'studio':'TND-V2@a360a775c34cee6c90fbb73d7187bd0b66767b3e','profile':'naru-studio-v5-art-gate','source_pin':studio.PIN,'clips':{},'art_approval':False,'holds':['master-art-approval','unmarked-actor-frames','release-art-coverage']}
 for job in studio.load(BATCH)['jobs']:
  c=studio.validate(studio.load(HERE/'presets'/(job['preset']+'.json')))
  dst=stage/job['output']
  studio.verify(c,dst)
  for name,v in studio.load(dst/c['manifest']).items():
   source=dst/(name+'.png')
   studio.require(studio.digest(source)==v['sha256'],'atlas hash')
   if name in manifest['clips']:
    studio.require(manifest['clips'][name]['atlas_sha256']==v['sha256'],'shared effect inconsistent')
    continue
   studio.require(v['cell'][0]==v['cell'][1],'square Naru cel')
   cell=v['cell'][0];cols=v['columns'];peak=v['peak_frame'];n=v['frames']
   recipe=next(e for e in c['effects'] if e['name']==name)
   contact=int(recipe['visual_contact_frame']);studio.require(0<=contact<n,'contact out of range '+name)
   shutil.copyfile(source,OUT/(name+'.png'))
   manifest['clips'][name]={'cell':cell,'columns':cols,'anchor':v['anchor'],'frames':n,'fps':c['fps'],'peak':peak,'contact':contact,'source':v['source'],'atlas_sha256':v['sha256'],'edge_frames':v['edge_frames'],'nonblank':v['nonblank']}
   with Image.open(source) as im:
    im=im.convert('RGBA');indices=list(dict.fromkeys([0,max(0,peak-2),peak,min(n-1,peak+3),n//2,n-1]))
    for bg,label in [('#111928','dark'),('#6b655a','mid')]:
     sheet=Image.new('RGB',(cell*len(indices),cell+20),bg);d=ImageDraw.Draw(sheet)
     for k,i in enumerate(indices):
      x=(i%cols)*cell;y=(i//cols)*cell;cel=im.crop((x,y,x+cell,y+cell));sheet.paste(cel,(k*cell,20),cel);d.text((k*cell+4,3),f'{name} {i}',fill='white')
     sheet.save(EVIDENCE/(name+'-'+label+'.png'))
    frames=[]
    for i in range(n):
     x=(i%cols)*cell;y=(i//cols)*cell;cel=im.crop((x,y,x+cell,y+cell));bg=Image.new('RGBA',(cell,cell),'#56504b');bg.alpha_composite(cel);frames.append(bg.convert('RGB'))
    frames[0].save(EVIDENCE/(name+'.gif'),save_all=True,append_images=frames[1:],duration=round(1000/c['fps']),loop=0,disposal=2)
 manifest['masters']=master_authoring.compile_masters(HERE,studio.load(HERE/'masters'/'master-spec.json'),manifest['clips'],OUT,EVIDENCE)
 manifest['authored_masters']=authored_intake.compile_imports(HERE/'masters',studio.load(HERE/'masters'/'authored-imports.json'),studio.load(HERE/'masters'/'approval-ledger.json'),manifest['clips'],OUT,EVIDENCE)
 manifest['actor_anchors'],anchor_report=master_authoring.compile_anchors(ROOT,studio.load(HERE/'anchors'/'lightning.json'),EVIDENCE)
 print('NARU_V5_ANCHORS',anchor_report['marked_frames'],anchor_report['requested_frames'],flush=True)
 authority={}
 for path in ('data/skills.json','data/additional_skills.json'):
  for item in studio.load(ROOT/path):authority[item['id']]=item
 manifest['choreography']=visual_timeline.compile_tracks(studio.load(HERE/'choreography'/'lightning.json'),manifest['clips'],authority)
 audits={name:visual_timeline.audit_atlas(OUT/(name+'.png'),v) for name,v in manifest['clips'].items()}
 studio.dump(EVIDENCE/'visual-audit.json',{'art_approval':False,'clips':audits,'note':'Numeric diagnostics, not art approval. Inspect all warnings and video.'})
 for name in ('LICENSE','LICENSE.md','NOTICE.md','NOTICE'):
  src=a.source/name
  if src.is_file():shutil.copyfile(src,EVIDENCE/('upstream-'+name))
 studio.dump(OUT/'manifest.json',manifest)
 print('NARU_STUDIO_V2_READY',len(manifest['clips']),sum(v['frames'] for v in manifest['clips'].values()),'cache_warm',warm['hits'],flush=True)
if __name__=='__main__':main()
