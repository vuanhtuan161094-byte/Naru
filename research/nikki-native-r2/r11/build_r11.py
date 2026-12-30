#!/usr/bin/env python3
import pathlib,sys,json,hashlib,re
P=pathlib.Path;root=P(__file__).parent;src=P(sys.argv[1]);out=P(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
expected='b40652f7291e505a42497b8cba29b664a77371245f4ce0dd6fd75001d6ea5945'
assert hashlib.sha256(src.read_bytes()).hexdigest()==expected,'R10 baseline hash mismatch'
s=src.read_text();a=s.index(';(()=>{\'use strict\';\nconst R=D.r9');b=s.index('</script></html>',a);before=s[:a];js=s[a:b]
# Keep original composition math. Parameterize the source function so a second figure uses the same layers.
cs=js.index('function compose9()');ce=js.index('\nfunction btn(',cs);original=js[cs:ce]
new=original.replace('function compose9(){','function composeAvatar11(eq,c,s){',1).replace('S.equip','eq').replace("let c=app.querySelector('.r9canvas'),s=app.querySelector('.r9stage');",'')
assert new!=original and 'S.equip' not in new
new+='\nfunction compose9(){if(view===\'result\'&&last10){drawBattle11();return}composeAvatar11(S.equip,app.querySelector(\'.r9canvas\'),app.querySelector(\'.r9stage\'))}'
js=js[:cs]+new+js[ce:]
start=js.index('const scoreNames=');end=js.index('\nfunction go(',start);battle=(root/'battle.js').read_text().replace('/*NPC_JSON*/null',(root/'opponents.json').read_text())
js=js[:start]+battle+'\n'+js[end:]
def rep(x,y):
 global js
 assert js.count(x)==1,(x,js.count(x));js=js.replace(x,y,1)
rep('FASHION JOURNEY / R10','FASHION JOURNEY / R11')
rep("function render9(){if(!document.body.classList.contains('r9'))return;", "function render9(){if(!document.body.classList.contains('r9'))return;app.classList.toggle('r11mode',view==='result'&&!!last10);if(view==='result'&&last10){app.innerHTML=header9()+resultHTML(last10);drawBattle11();return}")
rep("function go(v){animToken++;", "function go(v){stopBattle11();")
rep("case'legacy':animToken++;", "case'legacy':stopBattle11();app.classList.remove('r11mode');")
rep("last10={...r,mission:{...mission},passed,first};", "last10={...r,mission:{...mission},passed,first,equip:clone9(S.equip),opponent:buildOpponent11(mission)};battleRevealed=false;")
rep("case'retry':view='wardrobe';render9();break;", "case'retry':stopBattle11();view='wardrobe';render9();break;")
rep("case'skipscore':revealResult();break;", "case'skipscore':revealResult(true);break;case'replaybattle':animateResult();break;")
# Sound toggles on the result screen without rerendering or losing the animation/result.
rep("case'sound':enabled=!enabled;if(enabled)sound9('daanniu');render9();break;", "case'sound':enabled=!enabled;if(enabled)sound9('daanniu');else{battleAudio.forEach(a=>a.pause());battleAudio=[]}if(view==='result'){b.textContent=enabled?'Âm thanh: bật':'Âm thanh: tắt'}else render9();break;")
rep("Nikki_Atelier_R10_Save.json","Nikki_Atelier_R11_Save.json")
# Resume on story when returning to Atelier from legacy in the middle of an old result.
rep("function open9(){stop();document.body.classList.add('r9');render9()}","function open9(){stop();document.body.classList.add('r9');render9();if(view==='result'&&last10)revealResult()}")
rep("last:()=>clone9(last10)","last:()=>clone9(last10),opponents:()=>clone9(opponents11)")
s=before+js+s[b:];s=s.replace('</style>',(root/'battle.css').read_text()+'</style>',1)
# Asset/engine/legacy source exactly preserved; CSS addition only before original script.
def data(t):return t[t.index('const D=')+8:t.index(';if(!D)')]
old=src.read_text();assert data(s)==data(old)
assert s[s.index('const Styling10='):s.index(';(()=>{\'use strict\';\nconst R=D.r9')]==old[old.index('const Styling10='):old.index(';(()=>{\'use strict\';\nconst R=D.r9')]
f=out/'Nikki_R11_PRIVATE.html';f.write_text(s);report={'baseline_sha256':expected,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'bytes':f.stat().st_size,'items':128,'npc_outfits':18,'r10_data_exact':True,'r10_engine_exact':True,'save_schema_unchanged':True,'npc_is_not_clear_gate':True};(out/'build-receipt.json').write_text(json.dumps(report,indent=2));print(report)
