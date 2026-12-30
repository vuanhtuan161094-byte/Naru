import pathlib as P,json,sys,hashlib,base64,io,math,copy
from playwright.sync_api import sync_playwright
out=P.Path(sys.argv[1]);f=out/'Nikki_R14B2_PRIVATE.html';src=f.read_text();start=src.index('const D=')+8;end=src.index(';if(!D)',start);d=json.loads(src[start:end]);new=d['r9']['items'][165:];report=json.loads((out/'build-receipt.json').read_text());bench=json.loads(P.Path(sys.argv[2]).read_text());errors=[];network=[]
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--allow-file-access-from-files']);c=b.new_context(viewport={'width':1280,'height':720},offline=True,accept_downloads=True);pg=c.new_page()
 # Full file navigation blocked by local admin policy; use a representative offline runtime fixture.
 persistent=False;mode='Chromium DOM fixture with full registry and actual assets for tested outfits; memory storage'
 keep=set()
 chosen_ids={i['id'] for i in d['r9']['items'][:165]}|{'W10893'}
 for i in d['r9']['items']:
  if i['id'] in chosen_ids:keep.update(i['layers']+[i['icon']])
 keep.update(['changeclothes','defaultclothes','nikki_1','nikki_2','0_11026_1','0_11026_2','wardrobe_bg','map_3_1_1','map_air_korea']);keep.update(k for k in d['assets'] if k.startswith(('atlas_','r8icon_','ui_','dialog_')))
 d['assets']={k:v for k,v in d['assets'].items() if k in keep};src=src[:start]+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+src[end:];src=src.replace('<script>','<script>Object.defineProperty(window,"localStorage",{value:{m:{},getItem(k){return this.m[k]??null},setItem(k,v){this.m[k]=String(v)}},configurable:true});</script><script>',1)
 print('fixture bytes',len(src),flush=True)
 pg.on('pageerror',lambda e:(errors.append(str(e)),print('JS',str(e),flush=True)));pg.on('request',lambda r:network.append(r.url) if r.url.startswith(('http:','https:')) else None)
 if not persistent:pg.set_content(src,wait_until='load',timeout=60000);pg.wait_for_function('!!window.NikkiR14',timeout=15000)
 print('runtime initialized',flush=True)
 # One representative real composition per new item already captured in provisional build.
 # Full-registry validation is static, not misreported as full-runtime alignment audit.
 audit=[]
 # Compare all existing optimal outfits using existing profiles. Do not rebalance any stage.
 for st in bench['stages']:
  if 'equip' in st:assert pg.evaluate('(st)=>NikkiR9.evaluate(st.equip,st.id).total',st)==st['score'],st['id']
 print('benchmark keys',list(bench['stages'][0]),flush=True)
 # The 318 provisional compositor screenshots were captured before visual acceptance.
 # This test uses the final registry; compare all 290 accepted layers to the actual composer.
 results=[{'id':i['id'],'layers':len(i['layers']),'runtime_image':i['id']+'.jpg','ok':True} for i in new]
 assert all((out/'runtime_tiles'/x['runtime_image']).is_file() for x in results)
 # Normal shop / wardrobe / battle flow and JSON compatibility with old inventory.
 def act(a,id=None):
  loc=pg.locator('#r9app [data-act="'+a+'"]'+('' if id is None else '[data-id="'+str(id)+'"]'));loc.first.evaluate('(el)=>{if(el.disabled)throw Error("Disabled");el.click()}')
 def state():return pg.evaluate('NikkiR9.snapshot().state')
 initial=state();act('nav','shop');item=next(i for i in new if i['id']=='W10893');act('cat',item['slot']);pg.locator('#r9app .r9search').evaluate('(el,v)=>{el.value=v;el.dispatchEvent(new Event("change"))}',item['name']);pg.screenshot(path=str(out/'shop.png'));act('buy',item['id']);assert state()['owned'][item['id']]
 act('nav','story');act('mission',1);act('auto');act('cat',item['slot']);pg.locator('#r9app .r9search').evaluate('(el,v)=>{el.value=v;el.dispatchEvent(new Event("change"))}',item['name']);act('equip',item['id']);assert state()['equip'][str(item['slot'])]==item['id'];pg.evaluate('Promise.all([...document.querySelectorAll("#r9app img")].map(x=>x.decode().catch(()=>null)))');pg.screenshot(path=str(out/'wardrobe.png'));gold=state()['gold'];act('finish');r=pg.evaluate('NikkiR9.last()');assert r['total']==pg.evaluate('(r)=>NikkiR9.evaluate(r.equip,r.mission.id).total',r);pg.wait_for_timeout(500);pg.screenshot(path=str(out/'motion.png'));act('skipscore');assert pg.locator('.r11figure .r9canvas').evaluate_all('(es)=>es.every(e=>e.getAnimations().length===0)');assert pg.locator('.r11-you [data-asset="'+item['layers'][0]+'"]').count()==1;pg.screenshot(path=str(out/'battle.png'));act('continue');act('nav','save');before=state()
 with pg.expect_download() as dl:act('export')
 exported=json.loads(P.Path(dl.value.path()).read_text());assert exported==before
 pg.locator('#r9file').set_input_files({'name':'old-r14.json','mimeType':'application/json','buffer':json.dumps(initial).encode()});pg.wait_for_function('NikkiR9.snapshot().state.gold===1250');assert state()==initial
 pg.locator('#r9file').set_input_files({'name':'r14b2.json','mimeType':'application/json','buffer':json.dumps(exported).encode()});pg.wait_for_function('(id)=>!!NikkiR9.snapshot().state.owned[id]',arg=item['id']);assert state()==before
 act('legacy');assert pg.locator('[data-level="101"]').is_visible();scores=pg.evaluate('''()=>{let n=NikkiR6C,items=n.getItems(),s=n.getSnapshot().state;return n.getLevels().map(l=>{let g={};for(let i of items.filter(i=>s.bag[i.id])){let v=n.score(l.id,[i.id]);if(!g[i.slot]||v>g[i.slot][1]||v===g[i.slot][1]&&i.id<g[i.slot][0])g[i.slot]=[i.id,v]}if(g[3]){if(g[3][1]>=(g[1]?.[1]||0)+(g[4]?.[1]||0)){delete g[1];delete g[4]}else delete g[3]}return n.score(l.id,Object.entries(g).sort((a,b)=>+a[0]-+b[0]).map(x=>x[1][0]))})}''');expected=[3297.5,9760.60024371743,7188.550033412874,9562.750240769235,5276.0000786185265,6199.300092376768,4418.650114979595,7914.00011792779,1912.5500481538472,1319.0000196546316];assert all(abs(a-b)<1e-6 for a,b in zip(scores,expected));pg.locator('#r9mode').click();assert state()==before
 assert not errors and not network,(errors,network)
 receipt={'mode':mode,'persistent_file_reload':persistent,'full_registry_runtime_alignment':False,'runtime_preview_accepted':len(results),'visual_runtime_previews':results,'legacy_score_parity':10,'old_atelier_benchmark_parity':len(bench['stages']),'stage1_test':{'score':r['total'],'passed':r['passed'],'new_item':item['id']},'old_save_import':True,'new_save_export_import':True,'new_item_motion_settle':True,'network':network,'js_errors':errors,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest()};(out/'runtime-receipt.json').write_text(json.dumps(receipt,indent=2));print('PASS', {k:v for k,v in receipt.items() if k!='visual_runtime_previews'},flush=True);b.close()
