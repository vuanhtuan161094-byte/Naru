"""Native pixel art intake. No generated geometry, resampling or automatic approval.

Aseprite JSON array export (unrotated, trimmed or full-size) + PNG + explicit
per-frame pivots in untrimmed source coordinates. Other editors can export
the same documented JSON contract. Approval applies to exact bytes.
"""
import argparse, hashlib, json, pathlib, re
from PIL import Image, ImageDraw
import studio

def inside(root, rel):
    p=(root/rel).resolve()
    studio.require(p.is_relative_to(root.resolve()) and p.is_file(),'invalid source path '+str(rel))
    return p

def parse_frames(root, row):
    image=inside(root,row['image']); metadata=inside(root,row['metadata'])
    studio.require(studio.digest(image)==row['image_sha256'] and studio.digest(metadata)==row['metadata_sha256'],'source hash changed')
    doc=studio.load(metadata);frames=doc['frames']
    studio.require(isinstance(frames,list) and 2<=len(frames)<=120,'JSON array animation required')
    pivots=row['pivots']
    studio.require(len(pivots)==len(frames),'one authored pivot per frame required')
    cels=[];durations=[]
    with Image.open(image) as sheet:
        sheet=sheet.convert('RGBA')
        for i,(f,p) in enumerate(zip(frames,pivots)):
            studio.require(not f.get('rotated',False),'rotated atlas unsupported')
            r=f['frame'];x,y,w,h=[int(r[k]) for k in ('x','y','w','h')]
            src=f['sourceSize'];sw,sh=int(src['w']),int(src['h'])
            off=f['spriteSourceSize'];ox,oy=int(off['x']),int(off['y'])
            px,py=map(int,p)
            studio.require(0<w<=512 and 0<h<=512 and 0<sw<=512 and 0<sh<=512,'source dimensions')
            studio.require(0<=x and 0<=y and x+w<=sheet.width and y+h<=sheet.height,'frame rect')
            studio.require(0<=ox and 0<=oy and ox+w<=sw and oy+h<=sh and int(off['w'])==w and int(off['h'])==h,'trim rect')
            studio.require(0<=px<sw and 0<=py<sh,'pivot outside source')
            duration=int(f['duration']);studio.require(16<=duration<=2000,'invalid duration')
            cel=sheet.crop((x,y,x+w,y+h))
            cels.append((cel,ox-px,oy-py));durations.append(duration)
    l=min(0,min(x for _,x,y in cels));t=min(0,min(y for _,x,y in cels))
    r=max(1,max(x+im.width for im,x,y in cels));b=max(1,max(y+im.height for im,x,y in cels))
    cell=max(r-l,b-t)+8;studio.require(cell<=512,'pivot-normalized cel too big')
    anchor=[4-l,4-t];cols=min(8,4096//cell);rows=(len(cels)+cols-1)//cols
    studio.require(rows*cell<=8192,'atlas too large')
    atlas=Image.new('RGBA',(cols*cell,rows*cell));native=[]
    for i,(im,x,y) in enumerate(cels):
        cel=Image.new('RGBA',(cell,cell));cel.paste(im,(anchor[0]+x,anchor[1]+y))
        native.append(cel);atlas.paste(cel,((i%cols)*cell,(i//cols)*cell))
    masks=[im.getchannel('A') for im in native]
    visible=sum(m.getbbox() is not None for m in masks)
    distinct=len({hashlib.sha256(im.tobytes()).hexdigest() for im in native if im.getbbox()})
    studio.require(visible>=2 and distinct>=2,'not an animated source')
    studio.require(all(m.getextrema()[0]==0 for m in masks),'opaque background or no alpha padding')
    # Reject opaque original source frames; padding must not disguise a poster.
    studio.require(any(im.getchannel('A').getextrema()[0]==0 for im,_,_ in cels),'source needs real transparent pixels')
    return atlas,native,{'cell':cell,'anchor':anchor,'columns':cols,'frames':len(native),'duration_ms':durations,'fps':30,'peak':max(range(len(native)),key=lambda i:masks[i].histogram()[255]),'contact':int(row['contact_frame']),'nonblank':visible,'edge_frames':0,'kind':'authored-master','distinct':distinct}

def review(root,row,out):
    studio.require(studio.safe_name(row['id']),'invalid asset ID')
    studio.require(row['method'] in ('hand-drawn-pixel','licensed-authored-sprite'),'source method must be authored art')
    studio.require(bool(row.get('artist_or_source')) and bool(row.get('license_or_permission')),'source provenance required')
    atlas,cels,m=parse_frames(root,row)
    studio.require(0<=m['contact']<m['frames'],'contact frame')
    out.mkdir(parents=True,exist_ok=True)
    dest=out/(row['id']+'.png');atlas.save(dest,optimize=True);m['atlas_sha256']=studio.digest(dest)
    m['source']={'image_sha256':row['image_sha256'],'metadata_sha256':row['metadata_sha256'],'artist_or_source':row['artist_or_source'],'license_or_permission':row['license_or_permission']}
    # Include pivots/contact in the immutable review fingerprint.
    m['review_hash']=hashlib.sha256(json.dumps({'source':m['source'],'pivots':row['pivots'],'contact':m['contact'],'atlas':m['atlas_sha256'],'duration':m['duration_ms']},sort_keys=True).encode()).hexdigest()
    for bg,label in [('#182333','dark'),('#746b58','mid'),('#dedbd3','light')]:
        preview=[]
        for cel in cels:
            canvas=Image.new('RGBA',cel.size,bg);canvas.alpha_composite(cel)
            preview.append(canvas.resize((m['cell']*2,m['cell']*2),Image.Resampling.NEAREST).convert('RGB'))
        preview[0].save(out/(row['id']+'-'+label+'.gif'),save_all=True,append_images=preview[1:],duration=m['duration_ms'],loop=0,disposal=2)
    m['status']='candidate';studio.dump(out/(row['id']+'.review.json'),m)
    return dest,m

def approved(row,meta,ledger):
    entry=ledger.get('approvals',{}).get(row['id'],{})
    return entry.get('status')=='owner-approved' and entry.get('review_hash')==meta['review_hash'] and bool(entry.get('evidence')) and bool(entry.get('decision_reference'))

def compile_imports(root,spec,ledger,clips,output,evidence):
    result={}
    for row in spec.get('animations',[]):
        name=row['id'];studio.require(name not in result and name not in clips,'duplicate master '+name)
        dest,m=review(root,row,evidence/'authored-intake')
        allowed=approved(row,m,ledger)
        m['runtime_allowed']=allowed
        result[name]=m
        if allowed:
            import shutil
            shutil.copyfile(dest,output/(name+'.png'))
            clips[name]=dict(m,status='owner-approved')
    studio.dump(evidence/'authored-intake-index.json',result)
    return result

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--spec',required=True,type=pathlib.Path)
    p.add_argument('--out',required=True,type=pathlib.Path)
    a=p.parse_args()
    spec=studio.load(a.spec)
    for row in spec['animations']:
        _,m=review(a.spec.parent,row,a.out)
        print(row['id'],m['review_hash'],m['frames'],'CANDIDATE ONLY')
if __name__=='__main__':main()
