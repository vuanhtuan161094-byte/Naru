import pathlib as P,json,hashlib,sys
from playwright.sync_api import sync_playwright
out=P.Path(sys.argv[1]);f=out/'Nikki_R18A04_PRIVATE.html';src=f.read_text();a=src.index('const D=')+8;b=src.index(';if(!D)',a);d=json.loads(src[a:b]);items=d['r9']['items'];sets=d['r9']['economy15']['sets'];by={i['id']:i for i in items};plans=json.loads((P.Path(__file__).parent/'looks.json').read_text());keep={i['icon'] for i in items};keep.update(k for i in items if not i['id'].startswith('W') for k in i['layers']);keep.update(k for q in plans.values() for id in q['look'].values() for k in by[id]['layers']);keep.update(k for k in d['assets'] if k.startswith(('atlas_','r8icon_','ui_','dialog_')));keep.update(['changeclothes','defaultclothes','nikki_1','nikki_2','0_11026_1','0_11026_2','wardrobe_bg','map_3_1_1','map_air_korea']);d['assets']={k:v for k,v in d['assets'].items() if k in keep};src=src[:a]+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+src[b:];src=src.replace('<script>','<script>Object.defineProperty(window,"localStorage",{value:{m:{},getItem(k){return this.m[k]??null},setItem(k,v){this.m[k]=String(v)}},configurable:true});</script><script>',1)
errors=[];network=[];shots={};tests={}
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--disable-dev-shm-usage']);c=browser.new_context(viewport={'width':1280,'height':720},timezone_id='UTC',offline=True);pg=c.new_page();pg.on('pageerror',lambda e:(errors.append(str(e)),print('JS',str(e),flush=True)));pg.on('request',lambda r:network.append(r.url) if r.url.startswith(('http:','https:')) else None)
 print('fixture bytes',len(src),flush=True);pg.set_content(src,wait_until='load',timeout=45000);pg.wait_for_function('!!window.NikkiR9',timeout=8000)
 def shot(name):
  pg.evaluate('Promise.all([...document.querySelectorAll("#r9app img")].map(x=>x.decode().catch(()=>null)))');pg.wait_for_timeout(100);pg.screenshot(path=str(out/name),timeout=12000)
  info=pg.evaluate('''()=>{let a=document.querySelector('#r9app'),p=a.querySelector('.r9panel'),g=a.querySelector('.c18albumscroll,.c18itemscroll'),b=g?.getBoundingClientRect();return {view:a.dataset.r17view,viewport:[innerWidth,innerHeight],broken:[...a.querySelectorAll('img')].filter(i=>!i.complete||i.naturalWidth===0).map(i=>i.className||i.alt),panel:[p.clientWidth,p.scrollWidth,p.clientHeight,p.scrollHeight],scroll:g?[g.clientHeight,g.scrollHeight]:null,albums:a.querySelectorAll('.c18album').length,items:a.querySelectorAll('.c18item').length,layers:a.querySelectorAll('.c18canvas img').length,visibleButtons:g?[...g.querySelectorAll('button')].filter(x=>x.getBoundingClientRect().bottom<=b.bottom&&x.getBoundingClientRect().top>=b.top).length:0}}''');shots[name]=info;print(name,info,flush=True);assert not info['broken'];assert info['panel'][0]==info['panel'][1];return info
 def snap():return pg.evaluate('NikkiR9.snapshot().state')
 def nav(v):pg.locator('.r9nav [data-id="'+v+'"]').click()
 def open_set(id):pg.locator('.c18actions [data-act="collection15"][data-id="'+id+'"]').click()
 def back():pg.locator('.c18detailtitle [data-act="collection15"]').click()
 initial=snap();nav('collection');checks=[]
 for cs in sets:
  # Invoke actual existing delegated handler using its rendered button, avoiding scroll automation overhead.
  pg.locator('.c18actions [data-act="collection15"][data-id="'+cs['id']+'"]').evaluate('(b)=>b.click()')
  pg.evaluate('Promise.all([...document.querySelectorAll(".c18folio img")].map(x=>x.decode().catch(()=>null)))')
  info=pg.evaluate('''()=>{let a=document.querySelector('.c18folio'),c=a.querySelector('.c18canvas');return {layers:c?.querySelectorAll('img').length||0,broken:[...a.querySelectorAll('img')].filter(i=>!i.complete||!i.naturalWidth).length,items:document.querySelectorAll('.c18item').length,model:!!c}}''')
  assert not info['broken'] and info['items']==len(cs['items']) and info['model']==bool(plans[cs['id']]['look'])
  if info['model']:assert info['layers']>=3
  checks.append({'id':cs['id'],**info});print(cs['id'],info,flush=True)
  pg.locator('.c18detailtitle [data-act="collection15"]').evaluate('(b)=>b.click()')
 assert snap()==initial and not errors and not network
 (out/'lookbook-receipt.json').write_text(json.dumps({'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'checks':checks,'save_unchanged':True,'js_errors':errors,'external_requests':network},indent=2));print('PASS all 29 previews',flush=True);browser.close()
