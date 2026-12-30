import pathlib as P,json,hashlib,sys
from playwright.sync_api import sync_playwright
out=P.Path(sys.argv[1]);f=out/'Nikki_R18A01_PRIVATE.html';src=f.read_text();a=src.index('const D=')+8;b=src.index(';if(!D)',a);d=json.loads(src[a:b]);items=d['r9']['items'];keep={i['icon'] for i in items};keep.update(k for i in items if not i['id'].startswith('W') for k in i['layers']);keep.update(k for k in d['assets'] if k.startswith(('atlas_','r8icon_','ui_','dialog_')));keep.update(['changeclothes','defaultclothes','nikki_1','nikki_2','0_11026_1','0_11026_2','wardrobe_bg','map_3_1_1','map_air_korea']);d['assets']={k:v for k,v in d['assets'].items() if k in keep};src=src[:a]+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+src[b:];src=src.replace('<script>','<script>Object.defineProperty(window,"localStorage",{value:{m:{},getItem(k){return this.m[k]??null},setItem(k,v){this.m[k]=String(v)}},configurable:true});</script><script>',1)
errors=[];network=[]
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--disable-dev-shm-usage']);c=browser.new_context(viewport={'width':1280,'height':720},timezone_id='UTC',offline=True);pg=c.new_page();pg.on('pageerror',lambda e:(errors.append(str(e)),print('JS',str(e),flush=True)));pg.on('request',lambda r:network.append(r.url) if r.url.startswith(('http:','https:')) else None)
 print('fixture bytes',len(src),flush=True);pg.set_content(src,wait_until='load',timeout=45000);pg.wait_for_function('!!window.NikkiR9',timeout=8000);pg.wait_for_timeout(650)
 initial=pg.evaluate('NikkiR9.snapshot().state');assert len(initial['owned'])==14
 def shot(name):
  pg.evaluate('Promise.all([...document.querySelectorAll("#r9app img")].map(x=>x.decode().catch(()=>null)))');pg.wait_for_timeout(100);pg.screenshot(path=str(out/name),timeout=12000)
  return pg.evaluate('''()=>{let a=document.querySelector('#r9app'),p=a.querySelector('.r9panel');return {view:a.dataset.r17view,viewport:[innerWidth,innerHeight],broken:[...a.querySelectorAll('img')].filter(i=>!i.complete||i.naturalWidth===0).map(i=>i.className||i.alt),panel:[p.clientHeight,p.scrollHeight],visible_tiles:[...a.querySelectorAll('.r18tile')].map(el=>({name:el.innerText,bottom:Math.round(el.getBoundingClientRect().bottom)}))}}''')
 info=shot('home.png');print(info,flush=True);assert not info['broken'];assert all(x['bottom']<690 for x in info['visible_tiles']);assert info['panel'][0]==info['panel'][1]
 routes=[]
 for v in ['wardrobe','activities','shop','studio','collection']:
  pg.locator('.r18tile[data-id="'+v+'"]').click(timeout=5000);assert pg.evaluate('NikkiR9.snapshot().view')==v;routes.append(v);pg.locator('.r9nav [data-id="home"]').click(timeout=5000);assert pg.evaluate('NikkiR9.snapshot().view')=='home'
 assert pg.evaluate('NikkiR9.snapshot().state')==initial
 # Additional QA save fixture: fully owned catalogue, long numbers, gala benchmark outfit.
 gala={'0':'C10337','3':'N10168','6':'C10087','8':'N10507'}
 fixture=json.loads(json.dumps(initial));fixture.update({'gold':1287654,'cloth':3842,'dye':1278,'owned':{i['id']:1 for i in items},'equip':gala,'clears':12});fixture['r10']={'best':{str(i):8000 for i in range(1,13)},'cleared':{str(i):True for i in range(1,13)}}
 assert pg.evaluate('v=>NikkiR9.valid(v)',fixture)
 pg.locator('.r9nav [data-id="save"]').click();pg.locator('#r9file').set_input_files({'name':'R18A01_QA_save.json','mimeType':'application/json','buffer':json.dumps(fixture).encode()});pg.wait_for_function('NikkiR9.snapshot().state.gold===1287654',timeout=5000);pg.locator('.r9nav [data-id="home"]').click();pg.wait_for_timeout(550);gala_info=shot('home_gala.png');assert not gala_info['broken'] and gala_info['panel'][0]==gala_info['panel'][1]
 assert not errors and not network
 receipt={'mode':'offline Chromium DOM fixture, full 455-item registry, selected actual art and in-memory storage; direct file and localhost navigation blocked','html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'screenshot':info,'home_shortcut_routes':routes,'state_unchanged_during_navigation':True,'gala_QA_fixture':gala_info,'fixture_owned':455,'fixture_save_import':True,'js_errors':errors,'external_requests':network};(out/'runtime-receipt.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2));print('PASS',receipt,flush=True);browser.close()
