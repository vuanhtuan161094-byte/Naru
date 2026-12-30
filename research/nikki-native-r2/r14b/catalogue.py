#!/usr/bin/env python3
"""Generate private full-resolution research catalogue; output not for public distribution."""
import sys,pathlib,json,base64,html,io
from PIL import Image,ImageDraw
P=pathlib.Path;out=P(sys.argv[1]);native=P(sys.argv[2]);r=json.loads((out/'build-receipt.json').read_text());profiles={x['id']:x for x in r['authored_profiles']};tiles=[]
def uri(path):
 raw=path.read_bytes();return 'data:image/png;base64,'+base64.b64encode(raw).decode()
for c in r['candidate_status']:
 id=c['id'];p=profiles.get(id);status='integrated' if p else 'hold';imgs=[]
 for l in c['layers']:
  if l['suffix']==0:continue
  imgs.append('<figure><img loading="lazy" src="'+uri(native/l['path'])+'"><figcaption>_'+str(l['suffix'])+' · '+str(l['size'][0])+'×'+str(l['size'][1])+'</figcaption></figure>')
 proposed=c['proposals'][0] if c['proposals'] else None
 desc=('Neo Atelier '+str(p['pos'])+' · đối chứng '+p['reference'] if p else ('Đề xuất đối chứng '+proposed['ref']+' · alpha '+str(round(proposed['sim']*100,1))+'% (chưa duyệt)' if proposed else 'Chưa có mẫu đối chứng đủ gần'))
 preview=''
 if p:
  f=out/'runtime_tiles'/('W'+str(id)+'.png');im=Image.open(f).convert('RGB');im=im.crop((0,120,im.width,570));b=io.BytesIO();im.save(b,format='PNG');preview='<img class="avatar" loading="lazy" src="data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()+'" alt="Ảnh ghép từ runtime">'
 tiles.append('<article data-id="'+str(id)+'" data-status="'+status+'"><header><b>'+str(id)+'</b><span>'+('Đã tích hợp' if p else 'HOLD')+'</span></header><div class="art">'+preview+''.join(imgs)+'</div><small>'+html.escape(desc)+'</small></article>')
page='''<!doctype html><html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Atelier R14B · Wardrobe Factory</title><style>*{box-sizing:border-box}body{margin:0;background:#f8eef2;color:#644050;font:15px Arial,sans-serif}h1{margin:0;font-family:Georgia,serif;font-size:28px}main{padding:18px;display:grid;grid-template-columns:repeat(auto-fill,minmax(230px,1fr));gap:12px}.head{position:sticky;top:0;z-index:3;background:#fff9f5;padding:18px 24px;border-bottom:1px solid #e1bdcb}.head p{line-height:1.4;margin:8px 0}.tools{display:flex;gap:10px;align-items:center;flex-wrap:wrap}input,select{padding:10px;border:1px solid #d8aabc;border-radius:7px;background:#fff;color:#644050}article{background:#fff9fb;border:1px solid #e2c8d2;border-radius:10px;padding:10px;overflow:hidden}article[hidden]{display:none}article header{display:flex;justify-content:space-between;gap:10px;align-items:center}article header span{font-size:11px;padding:4px 6px;background:#eee4e8;border-radius:4px}article[data-status=integrated] header span{background:#e8f1df;color:#496644}.art{min-height:175px;display:flex;flex-wrap:wrap;align-items:center;justify-content:center;gap:4px}figure{margin:3px;text-align:center}figure img{max-width:135px;height:145px;object-fit:contain;cursor:zoom-in}figcaption,small{font-size:11px;color:#795d6b}.avatar{width:95px;height:155px;object-fit:contain;border:1px solid #edd4df;cursor:zoom-in}dialog{border:0;border-radius:12px;background:#fff9fb;max-width:95vw;max-height:95vh}dialog img{max-width:85vw;max-height:80vh;object-fit:contain}dialog button{display:block;margin:8px auto;padding:8px 14px}</style><div class="head"><h1>Atelier R14B · Kho nguồn trang phục</h1><p>547 ID · 37 đã tích hợp · 510 HOLD. Ảnh lớp giữ nguyên độ phân giải. Ảnh nhân vật là screenshot runtime, không phải ảnh dựng thay thế. Neo và hồ sơ mới do Atelier thiết kế; không phải metadata Nikki gốc.</p><div class="tools"><input id="q" placeholder="Tìm ID"><select id="status"><option value="all">Tất cả</option><option value="integrated">Đã tích hợp</option><option value="hold">HOLD</option></select><span id="count"></span></div></div><main>'''+''.join(tiles)+'''</main><dialog id="zoom"><img><button>Đóng</button></dialog><script>const cards=[...document.querySelectorAll('article')],q=document.querySelector('#q'),s=document.querySelector('#status'),z=document.querySelector('#zoom');function filter(){let n=0;for(let c of cards){c.hidden=!(c.dataset.id.includes(q.value.trim())&&(s.value==='all'||c.dataset.status===s.value));if(!c.hidden)n++}document.querySelector('#count').textContent=n+' mẫu'}q.oninput=s.onchange=filter;document.querySelector('main').onclick=e=>{if(e.target.tagName==='IMG'){z.querySelector('img').src=e.target.src;z.showModal()}};z.querySelector('button').onclick=()=>z.close();filter()</script></html>'''
(out/'Nikki_R14B_Wardrobe_Catalogue.html').write_text(page,encoding='utf-8')
files=sorted((out/'runtime_tiles').glob('*.png'))
for st in range(0,len(files),20):
 fs=files[st:st+20];o=Image.new('RGB',(1200,((len(fs)+4)//5)*390),'#f2e6eb');dr=ImageDraw.Draw(o)
 for j,k in enumerate(fs):
  im=Image.open(k).convert('RGB');w,h=im.size;im=im.crop((0,130,w,570));im.thumbnail((230,360));x=j%5*240;y=j//5*390;o.paste(im,(x+(240-im.width)//2,y+22));dr.text((x+5,y+4),k.stem,fill='#552f42')
 o.save(out/('wardrobe_review_'+str(st//20+1)+'.jpg'),quality=94)
print('catalogue',len(tiles))
