"""Master intake and hash-bound actor-frame anchor compilation (Pillow only).
Candidate art is never automatically approved.
"""
import base64, hashlib, io
from PIL import Image, ImageDraw
import studio

def compile_anchors(root, spec, evidence):
    pack=__import__('json').loads(b''.join(p.read_bytes() for p in sorted((root/'assets/public').glob('naru-art.part.*'))))
    assets=dict(pack['assets'])
    overlay=studio.load(root/'assets/production/r13/NIN-002.json')
    assets.update(overlay['assets'])
    output={}; report={'schema':1,'status':'manual-candidate','clips':{},'holds':[]}
    out=evidence/'anchors';out.mkdir(parents=True,exist_ok=True)
    for path, row in spec['clips'].items():
        entry=assets.get(path)
        if not entry or entry.get('sha256')!=row['sha256']:
            report['holds'].append({'clip':path,'reason':'source missing or changed'})
            continue
        data=base64.b64decode(entry['png'],validate=True)
        studio.require(hashlib.sha256(data).hexdigest()==row['sha256'],'actor source hash '+path)
        with Image.open(io.BytesIO(data)) as src:
            src=src.convert('RGBA')
            w,h=spec['cell'];n=src.width//w
            studio.require(src.size==(w*len(row['points']),h),'anchor frame count '+path)
            points=[]
            review=Image.new('RGB',(w*n*3,(h+14)*3),'#263043')
            draw=ImageDraw.Draw(review)
            for i, pt in enumerate(row['points']):
                x,y=map(int,pt)
                studio.require(0<=x<w and 0<=y<h,'anchor outside cel '+path)
                cel=src.crop((i*w,0,(i+1)*w,h))
                # This is a geometric proximity test only, not semantic hand recognition.
                visible=cel.getchannel('A').crop((max(0,x-4),max(0,y-4),min(w,x+5),min(h,y+5))).getextrema()[1]>48
                points.append([x,y] if visible else None)
                if not visible:report['holds'].append({'clip':path,'frame':i,'reason':'manual hand marker has no nearby visible pixels'})
                big=cel.resize((w*3,h*3),Image.Resampling.NEAREST)
                review.paste(big,(i*w*3,42),big)
                px=i*w*3+x*3;py=42+y*3
                color='#f9d46a' if visible else '#ff526a'
                draw.ellipse((px-5,py-5,px+5,py+5),outline=color,width=2)
                draw.text((i*w*3+5,8),f'frame {i}: {x},{y}',fill=color)
            output[path]={'sha256':row['sha256'],'points':points,'cell':spec['cell'],'foot':spec['foot'],'status':'manual-candidate'}
            report['clips'][path]={'frames':n,'marked':sum(p is not None for p in points),'sha256':row['sha256']}
            review.save(out/(path.replace('/','_').replace('.png','')+'.png'))
    report['marked_frames']=sum(v['marked'] for v in report['clips'].values())
    report['requested_frames']=sum(len(r['points']) for r in spec['clips'].values())
    report['holds'].append({'reason':'unannotated actor/action/direction uses explicitly logged estimate; no fabricated mirrored pose'})
    studio.dump(evidence/'anchor-report.json',report)
    return output, report

def compile_masters(here, spec, clips, output, evidence):
    index={}; review=evidence/'masters';review.mkdir(parents=True,exist_ok=True)
    for row in spec['masters']:
        name=row['id'];studio.require(studio.safe_name(name) and name not in clips,'master ID '+name)
        if row['kind']=='atlas-keypose':
            m=clips[row['clip']];cell=m['cell'];cols=m['columns']
            frame=m['peak'] if row['frame']=='peak' else int(row['frame'])
            studio.require(0<=frame<m['frames'],'master keypose frame '+name)
            with Image.open(output/(row['clip']+'.png')) as atlas:
                x=(frame%cols)*cell;y=(frame//cols)*cell
                im=atlas.convert('RGBA').crop((x,y,x+cell,y+cell))
            anchor=m['anchor'];source={'clip':row['clip'],'frame':frame,'sha256':m['atlas_sha256']}
        elif row['kind']=='transparent-png':
            path=here/row['path'];studio.require(path.resolve().is_relative_to(here.resolve()),'master outside studio')
            studio.require(studio.digest(path)==row['sha256'],'master source hash '+name)
            with Image.open(path) as src:im=src.convert('RGBA')
            cell=int(row['cell']);anchor=row['anchor'];source={'path':row['path'],'sha256':row['sha256']}
        else:raise ValueError('invalid master kind')
        studio.require(im.size==(cell,cell),'master size '+name)
        studio.require(0<=anchor[0]<cell and 0<=anchor[1]<cell,'master anchor '+name)
        alpha=im.getchannel('A');studio.require(alpha.getextrema()[0]==0 and alpha.getbbox() is not None,'master needs actual transparency '+name)
        dest=output/(name+'.png');im.save(dest,optimize=True)
        clips[name]={'cell':cell,'columns':1,'anchor':anchor,'frames':1,'fps':30,'peak':0,'contact':0,'source':source,'atlas_sha256':studio.digest(dest),'edge_frames':0,'nonblank':1,'kind':'master','status':row['status']}
        index[name]={'source':source,'status':row['status'],'atlas_sha256':studio.digest(dest),'notes':row['notes'],'art_approval':False}
        for bg,label in [('#182333','dark'),('#746b58','mid')]:
            canvas=Image.new('RGBA',im.size,bg);canvas.alpha_composite(im)
            canvas.resize((cell*3,cell*3),Image.Resampling.NEAREST).convert('RGB').save(review/(name+'-'+label+'.png'))
    studio.dump(evidence/'master-index.json',index)
    return index
