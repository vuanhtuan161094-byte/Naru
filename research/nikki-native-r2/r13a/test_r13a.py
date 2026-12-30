import json,sys,pathlib,hashlib,base64,math,subprocess,tempfile
from playwright.sync_api import sync_playwright
out=pathlib.Path(sys.argv[1]);f=out/'Nikki_R13A_PRIVATE.html';src=f.read_text();bench=json.loads((out/'benchmark.json').read_text());errors=[];network=[];shots=[];runs=[]
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--allow-file-access-from-files']);c=b.new_context(viewport={'width':1280,'height':720},offline=True,accept_downloads=True);pg=c.new_page();pg.on('pageerror',lambda e:errors.append(str(e)));pg.on('request',lambda r:network.append(r.url) if r.url.startswith(('http:','https:')) else None)
 # Prefer actual file origin. Fall back only on platform navigation blocker.
 try:
  pg.goto(f.resolve().as_uri(),wait_until='load',timeout=12000);pg.wait_for_function('!!window.NikkiR9',timeout=5000);mode='file:// offline';persistent=True
 except Exception as e:
  print('File-origin blocked:',str(e)[:300],flush=True);errors.clear();network.clear();src=src.replace('<script>','<script>Object.defineProperty(window,"localStorage",{value:{m:{},getItem(k){return this.m[k]??null},setItem(k,v){this.m[k]=String(v)}},configurable:true});</script><script>',1);start=src.index('const D=')+8;end=src.index(';if(!D)',start);d=json.loads(src[start:end]);ks={k for i in d['r9']['items'] for k in i['layers']+[i['icon']]};ks.update(['changeclothes','defaultclothes','nikki_1','nikki_2','0_11026_1','0_11026_2','wardrobe_bg','ui_coins_icon','ui_diamond','map_3_1_1','map_air_korea']);ks.update(k for k in d['assets'] if k.startswith(('atlas_','r8icon_','ui_')));ks.update(x['background'] for x in json.loads((pathlib.Path(__file__).parent/'opponents.json').read_text()));d['assets']={k:v for k,v in d['assets'].items() if k in ks};src=src[:start]+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+src[end:];pg=c.new_page();pg.on("pageerror",lambda e:(errors.append(str(e)),print("JS",str(e),flush=True)));pg.on("request",lambda r:network.append(r.url) if r.url.startswith(("http:","https:")) else None);pg.set_content(src,wait_until='load',timeout=25000);pg.wait_for_function('!!window.NikkiR9',timeout=7000);mode='Chromium set_content, reduced image payload preserving all Atelier assets';persistent=False
 pg.wait_for_function('!!window.NikkiR13A');pg.wait_for_function('NikkiR13A.nativeTest().atlasReady',timeout=10000)
 alignment=pg.evaluate('NikkiR13A.alignmentAudit()');assert len(alignment)==128 and all(x['ok'] and x['layers']>0 for x in alignment),[x for x in alignment if not x['ok']]
 nativeproof=pg.evaluate('NikkiR13A.nativeTest()');assert nativeproof['idleChanged'] and nativeproof['walkChanged'] and nativeproof['eyeOpen'] and nativeproof['eyeClosed'] and min(nativeproof['walkDrawn'])>=12,nativeproof
 print('128 anchor cases and native clip proof',nativeproof,flush=True)
 frames=[];capture_dir=pathlib.Path(tempfile.mkdtemp(prefix='nikki_r13a_frames_'));cdp=c.new_cdp_session(pg)
 def on_frame(ev):
  try:
   f=capture_dir/('%06d.jpg'%len(frames));f.write_bytes(base64.b64decode(ev['data']));frames.append((f,ev['metadata'].get('timestamp',0)));cdp.send('Page.screencastFrameAck',{'sessionId':ev['sessionId']})
  except Exception:pass
 cdp.on('Page.screencastFrame',on_frame)
 def act(a,id=None):
  loc=pg.locator('#r9app [data-act="'+a+'"]'+('' if id is None else '[data-id="'+str(id)+'"]'));loc.first.evaluate('(el)=>{if(el.disabled)throw Error("Disabled");el.click()}')
 def state():return pg.evaluate('NikkiR9.snapshot().state')
 def shot(name):
  pg.evaluate('Promise.all(Array.from(document.querySelectorAll("#r9app img")).map(i=>i.decode().catch(()=>null)))');assert pg.evaluate('Array.from(document.querySelectorAll("#r9app img")).filter(i=>!i.naturalWidth).length')==0
  ff=out/(name+'.png');pg.screenshot(path=str(ff));shots.append({'name':name,'sha256':hashlib.sha256(ff.read_bytes()).hexdigest()})
 # test old R9 save import preserves rewards and clears, then restore clean R10.
 initial=state();old=json.loads(json.dumps(initial));old.pop('r10');old['levels']={'1':2000,'2':1800};old['clears']=2;old['gold']=777;act('nav','save');pg.locator('#r9file').set_input_files({'name':'R9.json','mimeType':'application/json','buffer':json.dumps(old).encode()});pg.wait_for_function('NikkiR9.snapshot().state.gold===777');assert state()['r10']['cleared']=={'1':True,'2':True};assert state()['levels']==old['levels'];pg.locator('#r9file').set_input_files({'name':'fresh.json','mimeType':'application/json','buffer':json.dumps(initial).encode()});pg.wait_for_function('NikkiR9.snapshot().state.gold===1250');act('nav','story');
 for st in bench['stages']:
  for id in st['purchases']:
   act('nav','shop');slot=pg.evaluate('(id)=>NikkiR9.items().find(x=>x.id===id).slot',id);act('cat',slot);name=pg.evaluate('(id)=>NikkiR9.items().find(x=>x.id===id).name',id);pg.locator('#r9app .r9search').evaluate('(el,v)=>{el.value=v;el.dispatchEvent(new Event("change"))}',name);act('buy',id);assert state()['owned'][id];act('nav','story')
  act('mission',st['id']);act('auto');assert pg.evaluate('NikkiR9.score()')==st['score'],(st['id'],pg.evaluate('NikkiR9.score()'),st['score']);
  if st['id'] in (1,13):shot('wardrobe_'+str(st['id']))
  if st['id']==13:
   pg.evaluate("()=>{window.r11AudioProof=[];document.addEventListener('playing',e=>{if(e.target instanceof HTMLAudioElement)window.r11AudioProof.push(e.target.currentSrc.startsWith('data:audio/mpeg'))},true);const oldPlay=HTMLMediaElement.prototype.play;HTMLMediaElement.prototype.play=function(){let p=oldPlay.call(this);p.then(()=>{if(this instanceof HTMLAudioElement)window.r11AudioProof.push(this.currentSrc.startsWith('data:audio/mpeg'))}).catch(()=>{});return p}}")
   pg.locator('#r9app [data-act="sound"]').click()
  if st['id']==1:cdp.send('Page.startScreencast',{'format':'jpeg','quality':83,'maxWidth':1280,'maxHeight':720,'everyNthFrame':1})
  gold_before=state()['gold'];act('finish');assert pg.evaluate('NikkiR9.last().passed')
  r=pg.evaluate('NikkiR9.last()');assert r['opponent']['total']==pg.evaluate('(r)=>NikkiR9.evaluate(r.opponent.equip,r.mission.id).total',r)
  assert r['opponent']['total']==r['opponent']['score'];assert r['total']==sum(r['parts']);assert r['opponent']['total']==sum(r['opponent']['parts']);assert state()['gold']==gold_before+r['mission']['gold'];assert pg.locator('.r11figure').count()==2;assert pg.locator('.r11figure').evaluate_all('(es)=>es.every(e=>e.clientHeight>250&&e.clientWidth>250)');assert pg.locator('.r11portrait').evaluate_all('(es)=>es.every(e=>e.clientHeight>400&&e.clientWidth>300)')
  if st['id']==13:
   pg.wait_for_timeout(400);shot('entrance_13')
   pg.wait_for_timeout(1400);shot('battle_13_mid')
  if st['id'] in (1,13):
   pg.wait_for_function('document.querySelector("#r10feedback")&&!document.querySelector("#r10feedback").hidden',timeout=12000);pg.wait_for_timeout(800);shot('result_'+str(st['id']))
  else:act('skipscore');pg.wait_for_timeout(20)
  if st['id']==1:
   pg.wait_for_timeout(300);shot('result_1');saved=state();act('motionlab');pg.wait_for_timeout(700);shot('native_idle');pg.locator('.r13lab [data-mode=walk]').click();pg.wait_for_timeout(850);shot('native_walk');pg.wait_for_timeout(1000);pg.locator('.r13lab [data-close]').click();assert state()==saved;cdp.send('Page.stopScreencast');print('compositor frames',len(frames),flush=True)
  pg.wait_for_timeout(120)
  pg.locator('.r11-npc').screenshot(path=str(out/('npc_%02d.png'%st['id'])))
  assert pg.locator('.r12show').get_attribute('data-phase')=='final';assert pg.locator('.r11figure .r9canvas').evaluate_all('(es)=>es.every(e=>e.getAnimations().length===0)')
  assert pg.locator('#r11total_you').inner_text().replace('.','')==str(r['total']);assert pg.locator('#r11total_npc').inner_text().replace('.','')==str(r['opponent']['total']);assert pg.locator('#r11clear').inner_text()=='VƯỢT ẢI'
  if st['id']==13:
   assert pg.evaluate('window.r11AudioProof.includes(true)');saved=state();act('replaybattle');act('skipscore');assert state()==saved;shot('battle_13_replay')
  runs.append({'stage':st['id'],'score':r['total'],'npc_score':r['opponent']['total'],'rank':r['rank'],'npc_rank':r['opponent']['rank'],'duel_win':r['total']>r['opponent']['total']});act('continue');print('stage',st['id'],'pass',flush=True)
 assert state()['clears']==18 and len(state()['r10']['cleared'])==18
 act('mission',1);act('auto');old=state();act('finish');act('skipscore');assert state()['gold']==old['gold']+35 and state()['clears']==18;act('continue')
 act('mission',18);act('clear');old=state();act('finish');act('skipscore');assert not pg.evaluate('NikkiR9.last().passed');assert state()['gold']==old['gold'];assert pg.locator('#r11clear').inner_text()=='CHƯA ĐẠT';shot('battle_failed');act('continue')
 shot('story_complete');act('nav','save');before=state();with_export=False
 with pg.expect_download() as dl:act('export')
 exported=json.loads(pathlib.Path(dl.value.path()).read_text());assert exported==before
 pg.locator('#r9file').set_input_files({'name':'r10.json','mimeType':'application/json','buffer':json.dumps(exported).encode()});pg.wait_for_function('NikkiR9.snapshot().message.includes("Đã nhập Save")');assert state()==before
 if persistent:pg.reload(wait_until='load');pg.wait_for_function('!!window.NikkiR9');assert state()==before
 act('legacy');assert pg.locator('[data-level="101"]').is_visible();scores=pg.evaluate('''()=>{let n=NikkiR6C,items=n.getItems(),s=n.getSnapshot().state;return n.getLevels().map(l=>{let g={};for(let i of items.filter(i=>s.bag[i.id])){let v=n.score(l.id,[i.id]);if(!g[i.slot]||v>g[i.slot][1]||v===g[i.slot][1]&&i.id<g[i.slot][0])g[i.slot]=[i.id,v]}if(g[3]){if(g[3][1]>=(g[1]?.[1]||0)+(g[4]?.[1]||0)){delete g[1];delete g[4]}else delete g[3]}return n.score(l.id,Object.entries(g).sort((a,b)=>+a[0]-+b[0]).map(x=>x[1][0]))})}''');expected=[3297.5,9760.60024371743,7188.550033412874,9562.750240769235,5276.0000786185265,6199.300092376768,4418.650114979595,7914.00011792779,1912.5500481538472,1319.0000196546316];assert all(abs(a-b)<1e-6 for a,b in zip(scores,expected));pg.locator('#r9mode').click();assert state()==before
 assert not errors and not network,(errors,network);(out/'runtime-receipt.json').write_text(json.dumps({'mode':mode,'persistent_file_reload':persistent,'stages':runs,'legacy_score_parity':10,'r9_migration':True,'json_export_import':True,'js_errors':errors,'external_requests':network,'screenshots':shots,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'events':'real DOM button click events, scripted sequence','replay_no_duplicate_rewards':True,'failed_stage_no_rewards':True,'npc_score_parity':18,'two_figures':True,'native_audio_playback_observed':True,'visual_bounds_verified':18,'npc_runtime_captures':18,'unified_stage':True,'alignment_audit':{'cases':len(alignment),'passed':sum(x['ok'] for x in alignment)},'native_motion_preview':nativeproof,'native_lab_save_unchanged':True,'motion_frames':len(frames)},indent=2));b.close()

if len(frames)>10:
 concat=capture_dir/'timeline.txt'
 with concat.open('w') as f:
  for i,(img,t) in enumerate(frames):
   f.write("file '%s'\n"%img)
   if i<len(frames)-1:f.write('duration %.6f\n'%max(.008,min(.3,frames[i+1][1]-t)))
  f.write("file '%s'\n"%frames[-1][0])
 subprocess.run(['ffmpeg','-y','-loglevel','error','-f','concat','-safe','0','-i',str(concat),'-vf','scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2','-r','30','-c:v','libx264','-pix_fmt','yuv420p','-movflags','+faststart',str(out/'R13A_runtime_motion.mp4')],check=True)
 (out/'motion-receipt.json').write_text(json.dumps({'frames':len(frames),'source':'Chromium compositor screencast','timestamp_span_seconds':frames[-1][1]-frames[0][1],'audio_track':False,'sha256':hashlib.sha256((out/'R13A_runtime_motion.mp4').read_bytes()).hexdigest()},indent=2))
