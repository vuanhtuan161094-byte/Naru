#!/usr/bin/env python3
import pathlib,sys,json,hashlib
P=pathlib.Path;root=P(__file__).parent;src=P(sys.argv[1]);out=P(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
expected='1cce1b5e1532a34d56cb62d966348069accc6f7b9f37a3392e7671d5b912fbd4'
assert hashlib.sha256(src.read_bytes()).hexdigest()==expected
old=src.read_text();s=old
# Replace presentation functions only. Preserve actual scoring, reward/save behavior and fixed opponent registry.
def rep(a,b):
 global s
 assert s.count(a)==1,(a[:90],s.count(a));s=s.replace(a,b,1)
rep('FASHION JOURNEY / R11','FASHION JOURNEY / R12')
rep("function avatarPanel11(side,name,eq,bg){return '","function avatarPanel11(side,name,eq,bg){return '")
# The scene is now shared; original glows are reused, never composited into clothes.
a=s.index('function avatarPanel11(');b=s.index('function resultHTML(',a)
s=s[:a]+(root/'stage.js').read_text()+'\n'+s[b:]
rep("<div class=\"r11battle\">'+avatarPanel11", "<div class=\"r11battle r12show\" data-phase=\"intro\" style=\"--showbg:url('+img(showBackground12(r))+');--pool:url('+img('atlas_AreaMapIconAtlas_favorability_leverup_light')+');--ring:url('+img('atlas_AreaMapIconAtlas_pink button_shinelight')+')\"><div class=\"r12backdrop\"></div><div class=\"r12source\"></div><div class=\"r12atmosphere\"></div><div class=\"r12proscenium\"></div>'+avatarPanel11")
rep('HỘI ĐỒNG CHẤM ĐIỂM','HỘI ĐỒNG THỜI TRANG')
rep('So tài NPC không thay điều kiện vượt ải','Điều kiện vượt ải độc lập với so tài')
rep('Cùng công thức R10 · Trang phục NPC cố định · Không điều chỉnh theo điểm người chơi','ATELIER SHOW · Chấm điểm công bằng theo chủ đề')
rep("document.querySelector('.r11battle').dataset.revealed='true';", "document.querySelector('.r11battle').dataset.revealed='true';settleShow12();showPhase12('final');document.querySelector('.r11battle').dataset.winner=diff>0?'you':diff<0?'npc':'tie';")
rep("document.querySelector('.r11battle').dataset.revealed='false';", "document.querySelector('.r11battle').dataset.revealed='false';delete document.querySelector('.r11battle').dataset.winner;showPhase12('intro');enterShow12();")
rep('const start=performance.now(),intro=650,duration=820;', 'const start=performance.now(),intro=1200,duration=1050;')
rep("let t=now-start-intro,round=Math.floor(t/duration);", "let t=now-start-intro,round=Math.floor(t/duration);if(round>=0&&round<5)showPhase12('judge');")
rep("battleCue=round;cue11('fanye')", "battleCue=round;judgeFlash12(round);cue11('fanye')")
rep('Nikki_Atelier_R11_Save.json','Nikki_Atelier_R12_Save.json')
rep('</style>',(root/'show.css').read_text()+'</style>')
# Check exact baseline model and engine; fixed NPC registry remains identical.
def data(x):return x[x.index('const D=')+8:x.index(';if(!D)')]
def engine(x):return x[x.index('const Styling10='):x.index(';(()=>{\'use strict\';\nconst R=D.r9')]
def npc(x):return x[x.index('const opponents11='):x.index('const fmt11=')]
assert data(s)==data(old) and engine(s)==engine(old) and npc(s)==npc(old)
f=out/'Nikki_R12_PRIVATE.html';f.write_text(s);receipt={'baseline_sha256':expected,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'bytes':f.stat().st_size,'data_exact':True,'engine_exact':True,'fixed_npcs_exact':True,'items':128,'native_effect_atlas':['favorability_leverup_light','pink button_shinelight'],'intro_ms':1200,'judging_ms':5250,'save_schema_unchanged':True};(out/'build-receipt.json').write_text(json.dumps(receipt,indent=2));print(receipt)
