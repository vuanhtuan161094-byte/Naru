"""Source-authored pixel VFX. Port of TND 8c33bb5 preparation and palette."""
import hashlib,json,math,pathlib,re,sys,time,urllib.request
from io import BytesIO
from PIL import Image,ImageDraw,ImageFilter,ImageChops
ROOT=pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'art'/'external'))
from convert_reuse import BASE,rects,get
OUT=ROOT/'assets'/'production'/'pixel_vfx'
EVIDENCE=ROOT/'art'/'vfx'/'pixel_source_evidence'
SOURCES={'charge':'lightning/charge-up','zap':'lightning/zap-hit','shock':'lightning/thunderclap','travel':'lightning/ball-lightning','hit':'impacts/hit-spark','thrust':'melee/thrust','storm':'lightning/storm-cloud','strike':'lightning/lightning-strike'}
PALETTE=[(24,28,92),(58,45,158),(52,80,232),(19,156,246),(63,229,255),(230,251,255)]
def sha(b):return hashlib.sha256(b).hexdigest()
def fetch(path):
    for attempt in range(3):
        try:return get(path)
        except Exception:
            if attempt==2:raise
            time.sleep(attempt+1)
def build(name,stem):
    raw=fetch(stem+'.asset');data=raw.decode()
    body=data.split('  frames:',1)[1].split('\n  frameRate:',1)[0]
    order=re.findall(r'(?m)^  - \{fileID: (-?\d+), guid: ([a-f0-9]+), type: 3\}',body)
    assert len(order)>5,stem
    fps=int(re.search(r'(?m)^  frameRate: (\d+)',data).group(1))
    preview=int(re.search(r'(?m)^  previewFrame: (\d+)',data).group(1))
    hits=[float(x) for x in re.findall(r'(?m)^  - time: ([\d.]+)',data)]
    wanted={g for _,g in order};pages={};hashes={stem+'.asset':sha(raw)}
    for i in range(1,33):
        if wanted.issubset(pages):break
        p=stem if i==1 else stem+'.'+str(i)
        meta=fetch(p+'.png.meta');png=fetch(p+'.png')
        guid=re.search(r'(?m)^guid: ([a-f0-9]+)',meta.decode()).group(1)
        pages[guid]=(Image.open(BytesIO(png)).convert('RGBA'),rects(meta.decode()))
        hashes[p+'.png.meta']=sha(meta);hashes[p+'.png']=sha(png)
    frames=[];energy=[]
    for fid,g in order:
        im,lookup=pages[g];x,y,w,h,px,py=lookup[fid];top=im.height-y-h
        assert min(x,top)>=0 and x+w<=im.width and top+h<=im.height
        cel=im.crop((x,top,x+w,top+h));values=[]
        for r,gg,b,a in cel.getdata():
            v=max(r,gg,b)
            if v<54 or a<10:values.append((0,0,0,0));continue
            signal=.55*v+.45*(r*54+gg*183+b*19)/256
            q=sum(signal>=cut for cut in (86,120,161,201,247))
            values.append((*PALETTE[q],min(a,255 if v>120 else 190)))
        cel.putdata(values);energy.append(sum(a*(.15+.85*gg/255) for r,gg,b,a in values))
        frames.append((cel,round(px*w),round((1-py)*h)))
    # Full native source pixels, one common source pivot, no per-frame centering.
    l=min(0,min(-x for _,x,y in frames));t=min(0,min(-y for _,x,y in frames))
    r=max(0,max(im.width-x for im,x,y in frames));b=max(0,max(im.height-y for im,x,y in frames))
    cell=max(128,math.ceil((max(r-l,b-t)+8)/32)*32)
    assert cell<=512,(stem,cell)
    anchor=(4-l+(cell-8-(r-l))//2,4-t+(cell-8-(b-t))//2)
    cols=min(8,4096//cell);rows=math.ceil(len(frames)/cols);assert rows*cell<=4096
    atlas=Image.new('RGBA',(cols*cell,rows*cell));cels=[];distinct=set();nonblank=0
    for i,(im,x,y) in enumerate(frames):
        dx=anchor[0]-x;dy=anchor[1]-y
        assert min(dx,dy)>=0 and dx+im.width<=cell and dy+im.height<=cell,(stem,i,'clip')
        cel=Image.new('RGBA',(cell,cell));cel.paste(im,(dx,dy))
        if name in ('charge','zap','hit','thrust','strike'):
            # Discrete 1-2 source-pixel outline derived only from original alpha.
            # Retain the original authored pixels; no interpolation or new geometry.
            a=cel.getchannel('A')
            strong=a.point(lambda v: 255 if v>=118 else 0)
            outer=strong.filter(ImageFilter.MaxFilter(5)).point(lambda v: round(v*.64))
            inner=strong.filter(ImageFilter.MaxFilter(3)).point(lambda v: round(v*.84))
            rim=Image.new('RGBA',cel.size,(22,28,67,0));rim.putalpha(outer)
            blue=Image.new('RGBA',cel.size,(39,75,218,0));blue.putalpha(inner)
            rim.alpha_composite(blue);rim.alpha_composite(cel);cel=rim
        if cel.getbbox():nonblank+=1
        distinct.add(sha(cel.tobytes()));atlas.paste(cel,((i%cols)*cell,(i//cols)*cell));cels.append(cel)
    assert nonblank>5 and len(distinct)>5,(stem,nonblank,len(distinct))
    path=OUT/(name+'.png');atlas.save(path,optimize=True)
    contact=min(len(frames)-1,max(0,round(hits[0]*fps))) if hits else 0
    peak=max(range(len(energy)),key=energy.__getitem__)
    idx=list(dict.fromkeys([0,min(preview,len(cels)-1),peak,contact,len(cels)//2,len(cels)-1]))
    for bg,label in [('#131c20','dark'),('#69645b','mid')]:
        sheet=Image.new('RGB',(cell*len(idx),cell+20),bg);draw=ImageDraw.Draw(sheet)
        for j,k in enumerate(idx):
            sheet.paste(cels[k],(j*cell,20),cels[k]);draw.text((j*cell+4,3),f'{name} {k}',fill='white')
        sheet.save(EVIDENCE/(name+'-'+label+'.png'))
    gif=[]
    for cel in cels:
        bg=Image.new('RGBA',(cell,cell),'#45433c');bg.alpha_composite(cel);gif.append(bg.convert('RGB'))
    gif[0].save(EVIDENCE/(name+'.gif'),save_all=True,append_images=gif[1:],duration=round(1000/fps),loop=0,disposal=2)
    return {'source':stem,'source_sha256':hashes,'atlas_sha256':sha(path.read_bytes()),'frames':len(cels),'distinct':len(distinct),'nonblank':nonblank,'fps':fps,'cell':cell,'columns':cols,'anchor':list(anchor),'peak':peak,'preview':preview,'contact':contact,'source_hit_times':hits}
def main():
    OUT.mkdir(parents=True,exist_ok=True);EVIDENCE.mkdir(parents=True,exist_ok=True)
    manifest={'schema':1,'pin':'6fff781bb7ba26eefe31232938d8160fbd9a06ed','reference':'TND@8c33bb5','palette':PALETTE,'clips':{}}
    for name,stem in SOURCES.items():
        manifest['clips'][name]=build(name,stem);print('NARU_PIXEL_SOURCE_READY',name,manifest['clips'][name]['frames'],flush=True)
    root=BASE.split('/Packages/')[0]+'/'
    for name in ('LICENSE','NOTICE.md'):
        with urllib.request.urlopen(root+name,timeout=45) as res:(OUT/name).write_bytes(res.read())
    (OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print('NARU_PIXEL_PACK_READY',len(manifest['clips']),sum(c['frames'] for c in manifest['clips'].values()),flush=True)
if __name__=='__main__':main()
