import pathlib as P,json,hashlib,sys,copy,base64,subprocess,tempfile
from playwright.sync_api import sync_playwright
out=P.Path(sys.argv[1]);f=out/'Nikki_R18A06_PRIVATE.html';src=f.read_text();a=src.index('const D=')+8;b=src.index(';if(!D)',a);d=json.loads(src[a:b]);items=d['r9']['items'];errors=[];net=[];shots={};tests={};frames=[];tmp=P.Path(tempfile.mkdtemp(prefix='r18a06_'))
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--disable-dev-shm-usage','--allow-file-access-from-files']);c=browser.new_context(viewport={'width':1280,'height':720},timezone_id='UTC',accept_downloads=True);pg=c.new_page();pg.on('pageerror',lambda e:errors.append(str(e)));pg.on('request',lambda r:net.append(r.url) if r.url.startswith(('https:','http:')) and r.url!='https://nikki.invalid/game.html' else None)
 # Platform Chromium policy blocks both file and synthetic origins. Render the exact production code with a scoped asset fixture.
 keep={k for i in items for k in i['layers']+[i['icon']]};keep.update(k for k in d['assets'] if k.startswith(('atlas_','r8icon_','ui_','dialog_')));keep.update(['changeclothes','defaultclothes','nikki_1','nikki_2','0_11026_1','0_11026_2','wardrobe_bg','map_3_1_1','map_air_korea']);d['assets']={k:v for k,v in d['assets'].items() if k in keep};src=src[:a]+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+src[b:];src=src.replace('<script>','<script>Object.defineProperty(window,"localStorage",{value:{m:{},getItem(k){return this.m[k]??null},setItem(k,v){this.m[k]=String(v)}},configurable:true});const RealDate18=Date;window.Date=class extends RealDate18{constructor(...a){super(...(a.length?a:[RealDate18.UTC(2026,11,30,12)]))}static now(){return RealDate18.UTC(2026,11,30,12)}};</script><script>',1)
 print('fixture bytes',len(src),flush=True);pg.set_content(src,wait_until='domcontentloaded',timeout=60000);pg.wait_for_function('!!window.NikkiR9',timeout=10000);mode='Chromium offline DOM fixture, full 455-item registry and garment layers, actual native artwork, in-memory storage'
 print('loaded',mode,flush=True)
 def act(a,id=None):
  loc=pg.locator('#r9app [data-act="'+a+'"]'+('' if id is None else '[data-id="'+str(id)+'"]')).first
  loc.evaluate('(el)=>{if(el.disabled)throw Error("Disabled "+el.dataset.act);el.click()}')
 def snap():return pg.evaluate('NikkiR9.snapshot().state')
 def last():return pg.evaluate('NikkiR9.last()')
 def shot(name):
  pg.evaluate('Promise.all([...document.querySelectorAll("#r9app img")].map(x=>x.decode().catch(()=>null)))');pg.screenshot(path=str(out/(name+'.png')),timeout=15000);info=pg.evaluate('''()=>{let j=document.querySelector('.r11judges'),r=document.querySelector('.r11reward'),show=document.querySelector('.r12show');return {phase:show.dataset.phase,winner:show.dataset.winner??null,viewport:[innerWidth,innerHeight],broken:[...document.querySelectorAll('#r9app img')].filter(i=>!i.complete||!i.naturalWidth).map(i=>i.dataset.asset??i.className),judges:[j.clientHeight,j.scrollHeight],rewardVisible:!document.querySelector('#r10feedback').hidden&&r.getBoundingClientRect().bottom<=j.getBoundingClientRect().bottom,figures:[...document.querySelectorAll('.r11figure')].map(x=>[x.clientWidth,x.clientHeight]),total:[document.querySelector('#r11total_you').textContent,document.querySelector('#r11total_npc').textContent]}}''');assert not info['broken'],info;assert min(x[1] for x in info['figures'])>300;shots[name]=info;print(name,info,flush=True);return info
 def import_save(v):
  assert pg.evaluate('v=>NikkiR9.valid(v)',v);act('nav','save');pg.locator('#r9file').set_input_files({'name':'QA.json','mimeType':'application/json','buffer':json.dumps(v).encode()});pg.wait_for_function('(v)=>NikkiR9.snapshot().state.gold===v',arg=v['gold'],timeout=7000)
 def check_final(r):
  assert pg.locator('.r12show').get_attribute('data-phase')=='final';assert pg.locator('#r11total_you').inner_text().replace('.','').replace(',','')==str(r['total']);assert pg.locator('#r11total_npc').inner_text().replace('.','').replace(',','')==str(r['opponent']['total']);assert pg.locator('.r11figure .r9canvas').evaluate_all('(es)=>es.every(e=>e.getAnimations().length===0)');assert r['total']==sum(r['parts']);assert r['opponent']['total']==sum(r['opponent']['parts']);assert pg.locator('.r12show').get_attribute('data-winner')==('you' if r['total']>r['opponent']['total'] else 'npc' if r['total']<r['opponent']['total'] else 'tie')
 def final_wait():pg.wait_for_function('document.querySelector(".r12show")?.dataset.phase==="final"',timeout=15000);pg.wait_for_timeout(700)
 def screen_record():
  cdp=c.new_cdp_session(pg)
  def on_frame(ev):
   try:
    path=tmp/('%06d.jpg'%len(frames));path.write_bytes(base64.b64decode(ev['data']));frames.append((path,ev['metadata'].get('timestamp',0)));cdp.send('Page.screencastFrameAck',{'sessionId':ev['sessionId']})
   except Exception:pass
  cdp.on('Page.screencastFrame',on_frame);cdp.send('Page.startScreencast',{'format':'jpeg','quality':85,'maxWidth':1280,'maxHeight':720,'everyNthFrame':1});return cdp
 initial=snap();assert len(initial['owned'])==14
 advanced=copy.deepcopy(initial);advanced.update({'gold':1287654,'cloth':3842,'dye':1278,'owned':{i['id']:1 for i in items},'clears':18});advanced['r10']={'best':{str(i):8000 for i in range(1,19)},'cleared':{str(i):True for i in range(1,19)}};import_save(advanced);act('nav','story');act('mission',18);act('auto');before=snap();cdp=screen_record();act('finish');r=last();assert r['passed'];pg.wait_for_timeout(400);shot('entrance_advanced');pg.wait_for_timeout(1800);shot('judging_advanced');final_wait();check_final(r);assert shot('victory_advanced')['rewardVisible'];pg.wait_for_timeout(900);cdp.send('Page.stopScreencast');cdp.detach();assert len(frames)>10;assert snap()['gold']==before['gold']+280 and r['loot15']['gold']==280;act('continue');tests['advanced_story_repeat_reward']=True
 act('mission',18);act('clear');before=snap();act('finish');r=last();assert not r['passed'] and r['total']<r['opponent']['total'];act('skipscore');pg.wait_for_timeout(550);check_final(r);assert shot('defeat_advanced')['rewardVisible'];assert snap()['gold']==before['gold'] and snap()['r10']==before['r10'];act('continue');tests['defeat_no_reward']=True
 act('nav','activities');act('tab16','daily');act('mission16',0);act('auto');before=snap();act('finish');r=last();assert r['passed'];act('skipscore');pg.wait_for_timeout(550);check_final(r);assert shot('contract_advanced')['rewardVisible'];assert snap()['gold']==before['gold']+500 and snap()['r10']==before['r10'];saved=snap();act('motionlab');pg.wait_for_timeout(500);assert pg.evaluate('NikkiR13A.nativeTest().atlasReady && NikkiR13A.nativeTest().walkChanged');pg.screenshot(path=str(out/'native_motion.png'));pg.locator('.r13lab [data-close]').click();assert snap()==saved;act('continue');tests['advanced_contract_native_motion_no_save_change']=True
 act('nav','save');saved=snap()
 with pg.expect_download() as dl:act('export')
 assert json.loads(P.Path(dl.value.path()).read_text())==saved;import_save(saved);assert snap()==saved;tests['save_export_import']=True
 assert not errors and not net,(errors,net);receipt={'mode':mode,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'tests':tests,'screenshots':shots,'fresh_fixture_items':14,'advanced_items':455,'js_errors':errors,'external_requests':net,'recorded_frames':len(frames)};(out/'final-targeted-receipt.json').write_text(json.dumps(receipt,indent=2,ensure_ascii=False));print('PASS',tests,'frames',len(frames),flush=True);browser.close()
if len(frames)>10:
 concat=tmp/'timeline.txt'
 with concat.open('w') as f2:
  for i,(path,t) in enumerate(frames):
   f2.write("file '%s'\n"%path)
   if i<len(frames)-1:f2.write('duration %.6f\n'%max(.008,min(1.0,frames[i+1][1]-t)))
  f2.write("file '%s'\n"%frames[-1][0])
 v=out/'R18A06_runtime_motion.mp4';subprocess.run(['ffmpeg','-y','-loglevel','error','-f','concat','-safe','0','-i',str(concat),'-vf','scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2','-r','30','-c:v','libx264','-pix_fmt','yuv420p','-movflags','+faststart',str(v)],check=True);(out/'motion-receipt.json').write_text(json.dumps({'frames':len(frames),'source':'actual Chromium compositor screencast','timestamp_span':frames[-1][1]-frames[0][1],'audio_track':False,'sha256':hashlib.sha256(v.read_bytes()).hexdigest()},indent=2));print('video created',v,flush=True)
