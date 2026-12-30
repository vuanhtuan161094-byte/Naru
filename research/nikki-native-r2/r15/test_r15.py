import pathlib as P,json,sys,hashlib,copy
from playwright.sync_api import sync_playwright
out=P.Path(sys.argv[1]);f=out/'Nikki_R15_PRIVATE.html';src=f.read_text();a=src.index('const D=')+8;b=src.index(';if(!D)',a);d=json.loads(src[a:b]);bench=json.loads(P.Path(sys.argv[2]).read_text());items={i['id']:i for i in d['r9']['items']};eco=d['r9']['economy15'];errors=[];network=[];stages=[]
keep={i['icon'] for i in items.values()};keep.update(k for i in items.values() if not i['id'].startswith('W') for k in i['layers']);keep.update(k for k in d['assets'] if k.startswith(('atlas_','r8icon_','ui_','dialog_')));keep.update(['changeclothes','defaultclothes','nikki_1','nikki_2','0_11026_1','0_11026_2','wardrobe_bg','map_3_1_1','map_air_korea']);d['assets']={k:v for k,v in d['assets'].items() if k in keep};src=src[:a]+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+src[b:];src=src.replace('<script>','<script>Object.defineProperty(window,"localStorage",{value:{m:{},getItem(k){return this.m[k]??null},setItem(k,v){this.m[k]=String(v)}},configurable:true});</script><script>',1)
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox']);c=browser.new_context(viewport={'width':1280,'height':720},offline=True,accept_downloads=True);pg=c.new_page();pg.on('pageerror',lambda e:(errors.append(str(e)),print('JS',str(e),flush=True)));pg.on('request',lambda r:network.append(r.url) if r.url.startswith(('http:','https:')) else None)
 print('fixture bytes',len(src),flush=True);pg.set_content(src,wait_until='load',timeout=90000);pg.wait_for_function('!!window.NikkiR15',timeout=15000)
 def act(a,id=None):
  pg.locator('#r9app [data-act="'+a+'"]'+('' if id is None else '[data-id="'+str(id)+'"]')).first.evaluate('(el)=>{if(el.disabled)throw Error("Disabled "+el.dataset.act+" "+el.dataset.id);el.click()}')
 def state():return pg.evaluate('NikkiR9.snapshot().state')
 def search(name):pg.locator('#r9app .r9search').first.evaluate('(el,v)=>{el.value=v;el.dispatchEvent(new Event("change"))}',name)
 def shot(n):pg.evaluate('Promise.all([...document.querySelectorAll("#r9app img")].map(x=>x.decode().catch(()=>null)))');pg.screenshot(path=str(out/n))
 initial=state();assert len(initial['owned'])==14
 pg.evaluate("""()=>{window.qaAct=(a,id)=>{let el=document.querySelector('#r9app [data-act="'+a+'"]'+(id===undefined?'':'[data-id="'+id+'"]'));if(!el||el.disabled)throw Error('Missing/disabled '+a+' '+id);el.click()};window.qaSearch=name=>{let el=document.querySelector('#r9app .r9search');el.value=name;el.dispatchEvent(new Event('change'))}}""")
 for st in bench['stages']:
  result=pg.evaluate("""st=>{let N=NikkiR9,by=Object.fromEntries(N.items().map(i=>[i.id,i])),act=qaAct,search=qaSearch; if(N.evaluate(st.equip,st.id).total!==st.score)throw Error('benchmark mismatch');for(let id of st.purchases){if(!N.snapshot().state.owned[id]){act('nav','shop');act('cat',by[id].slot);search(by[id].name);act('buy',id)}}act('nav','story');act('mission',st.id);act('clear');for(let [slot,id] of Object.entries(st.equip)){act('cat',slot);search(by[id].name);act('equip',id)}act('finish');let r=N.last();if(!r.passed||!r.first||r.total!==st.score)throw Error('stage failed '+st.id+' '+r.total);act('skipscore');return {id:st.id,score:r.total,gold:N.snapshot().state.gold,loot:r.loot15.id}}""",st)
  assert result['loot'] in eco['stagePools'][str(st['id'])];stages.append(result);print('stage',st['id'],result['score'],flush=True)
  if st['id']==18:shot('battle.png')
  act('continue')
 assert len(state()['r10']['cleared'])==18
 act('mission',18);drops=[];before=state()
 for n in range(len(eco['stagePools']['18'])+1):
  act('finish');r=pg.evaluate('NikkiR9.last()');assert r['passed'] and not r['first'];drops.append(r['loot15']);act('skipscore');act('retry')
 assert sum(x['id'] is not None for x in drops)==len(eco['stagePools']['18'])-1;assert state()['gold']==before['gold']+280*len(drops);assert state()['clears']==18
 act('nav','shop');shot('shop.png');act('nav','studio');act('studio15','craft');candidate=None
 for page in range(8):
  ids=pg.locator('#r9app button[data-act="craft"]:not([disabled])').evaluate_all('(els)=>els.map(e=>e.dataset.id)');candidate=next((id for id in ids if id.startswith('W')),None)
  if candidate:break
  act('studioPage15',1)
 assert candidate;shot('craft.png');before=state();act('craft',candidate);after=state();i=items[candidate];assert after['owned'][candidate] and after['owned'][i['base']]==before['owned'][i['base']] and before['gold']-after['gold']==i['price']
 act('studio15','dye');id=pg.locator('#r9app button[data-act="dye"]:not([disabled])').first.get_attribute('data-id');before=state();act('dye',id);assert state()['owned'][id] and before['dye']-state()['dye']==1
 act('studio15','evolve');pg.locator('#r9upgrade').select_option('N10001');act('evolve','N10001');assert state()['up']['N10001']==1;shot('evolve.png')
 act('nav','collection');cid=pg.locator('#r9app button[data-act="claim15"]:not([disabled])').first.get_attribute('data-id');shot('collections.png');act('claim15',cid);assert state()['r15']['claims'][cid]==1;act('collection15',cid);shot('collection_detail.png')
 act('nav','save');final=state()
 with pg.expect_download() as dl:act('export')
 exported=json.loads(P.Path(dl.value.path()).read_text());assert exported==final
 old=copy.deepcopy(final);old.pop('r15');pg.locator('#r9file').set_input_files({'name':'r14.json','mimeType':'application/json','buffer':json.dumps(old).encode()});pg.wait_for_function('NikkiR9.snapshot().state.r15.repeatClears===0');assert {k:v for k,v in state().items() if k!='r15'}==old
 pg.locator('#r9file').set_input_files({'name':'r15.json','mimeType':'application/json','buffer':json.dumps(final).encode()});pg.wait_for_function('(n)=>NikkiR9.snapshot().state.r15.repeatClears===n',arg=final['r15']['repeatClears']);assert state()==final
 act('legacy');assert pg.locator('[data-level="101"]').is_visible();scores=pg.evaluate('''()=>{let n=NikkiR6C,items=n.getItems(),s=n.getSnapshot().state;return n.getLevels().map(l=>{let g={};for(let i of items.filter(i=>s.bag[i.id])){let v=n.score(l.id,[i.id]);if(!g[i.slot]||v>g[i.slot][1]||v===g[i.slot][1]&&i.id<g[i.slot][0])g[i.slot]=[i.id,v]}if(g[3]){if(g[3][1]>=(g[1]?.[1]||0)+(g[4]?.[1]||0)){delete g[1];delete g[4]}else delete g[3]}return n.score(l.id,Object.entries(g).sort((a,b)=>+a[0]-+b[0]).map(x=>x[1][0]))})}''');expected=[3297.5,9760.60024371743,7188.550033412874,9562.750240769235,5276.0000786185265,6199.300092376768,4418.650114979595,7914.00011792779,1912.5500481538472,1319.0000196546316];assert all(abs(a-b)<1e-6 for a,b in zip(scores,expected));pg.locator('#r9mode').click();assert state()==final
 assert not errors and not network,(errors,network)
 receipt={'mode':'Chromium offline DOM fixture, full registry/all icons, selected actual outfit layers; memory storage','persistent_file_reload':False,'stages':stages,'atelier_pass':len(stages),'legacy_score_parity':10,'first_clear_count':final['clears'],'repeat_test':drops,'craft':candidate,'dye':id,'evolve':'N10001 +1','claimed_collection':cid,'old_save_migrated':True,'new_save_roundtrip':True,'owned_at_end':len(final['owned']),'gold_at_end':final['gold'],'network':network,'js_errors':errors,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest()};(out/'runtime-receipt.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2));print('PASS',receipt,flush=True);browser.close()
