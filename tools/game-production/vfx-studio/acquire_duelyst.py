"""Acquired original Duelyst PNG + plist -> Studio V5 review only.
No pixels are redrawn, recolored or enlarged in exported runtime candidates.
"""
import argparse, hashlib, plistlib, re, pathlib, shutil
import studio
import authored_intake
HERE=pathlib.Path(__file__).resolve().parent
SRC=HERE/'masters'/'acquired'/'duelyst'
def git_sha(path):
    b=path.read_bytes()
    return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def nums(s):return list(map(int,re.findall(r'-?\d+',s)))
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--out',required=True,type=pathlib.Path);a=p.parse_args()
    out=a.out.resolve();out.mkdir(parents=True,exist_ok=True)
    cfg=studio.load(SRC/'source-index.json')
    stage=out/'intake';stage.mkdir(exist_ok=True)
    report={'schema':1,'source':cfg,'runtime_allowed':False,'candidates':{},'failed':{}}
    rows=[]
    for item in cfg['sources']:
        try:
            n=item['stem'];png=SRC/(n+'.png');plist=SRC/(n+'.plist')
            studio.require(git_sha(png)==item['png_git_sha'] and git_sha(plist)==item['plist_git_sha'],'source blob mismatch')
            f=plistlib.loads(plist.read_bytes())['frames'];frames=[]
            for name,row in sorted(f.items()):
                x,y,w,h=nums(row['frame']);ox,oy,cw,ch=nums(row['sourceColorRect']);sw,sh=nums(row['sourceSize'])
                studio.require(not row['rotated'] and (cw,ch)==(w,h),'unsupported source atlas layout')
                frames.append({'filename':name,'frame':dict(x=x,y=y,w=w,h=h),'rotated':False,'trimmed':(sw,sh)!=(w,h),'spriteSourceSize':dict(x=ox,y=oy,w=w,h=h),'sourceSize':dict(w=sw,h=sh),'duration':item['duration_ms']})
            studio.require(len(frames)==item['frames'],'frame count mismatch')
            name=item['id'];image=name+'.png';meta=name+'.json'
            shutil.copyfile(png,stage/image);studio.dump(stage/meta,{'frames':frames})
            row={'id':name,'method':'licensed-authored-sprite','artist_or_source':cfg['repository']+'@'+cfg['commit']+':'+n,'license_or_permission':cfg['license'],'image':image,'metadata':meta,'image_sha256':studio.digest(stage/image),'metadata_sha256':studio.digest(stage/meta),'pivots':[item['pivot'] for _ in frames],'contact_frame':item['contact_frame']}
            dest,m=authored_intake.review(stage,row,out/'review')
            m['runtime_allowed']=False;m['notes']=item['note']
            m['approval']='NOT_APPROVED'
            report['candidates'][name]=m
            rows.append(row)
            print('NARU_ACQUIRED_REVIEW',name,m['frames'],m['review_hash'],flush=True)
        except Exception as exc:
            report['failed'][item['id']]=str(exc)
            print('NARU_ACQUIRED_REJECTED',item['id'],str(exc),flush=True)
    studio.dump(stage/'authored-imports.json',{'schema':1,'animations':rows})
    studio.dump(out/'acquisition-report.json',report)
    studio.require(not report['failed'],'one or more source imports failed')
    studio.require(len(rows)==len(cfg['sources']),'incomplete review')
if __name__=='__main__':main()
