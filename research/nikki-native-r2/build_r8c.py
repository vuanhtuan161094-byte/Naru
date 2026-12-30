#!/usr/bin/env python3
import argparse,base64,hashlib,io,json,pathlib,re,subprocess,sys,zipfile,xml.etree.ElementTree as ET
from PIL import Image
p=argparse.ArgumentParser();p.add_argument("--repo",type=pathlib.Path,required=True);p.add_argument("--out",type=pathlib.Path,required=True);a=p.parse_args()
here=pathlib.Path(__file__).resolve().parent
subprocess.run([sys.executable,str(here/"build_r7c.py"),"--repo",str(a.repo),"--out",str(a.out)],check=True)
old=a.out/"Nikki_R7C_PRIVATE.html";raw=old.read_text();start=raw.index("const D=")+8;end=raw.index(";if(!D)",start);data=json.loads(raw[start:end]);t=raw[:start]+"/*PRIVATE_DATA*/null"+raw[end:]
tr=a.repo/"trunk";art=tr/"Assets/Resources/Art"
cat=a.out/"Nikki_R7C_Archive_Catalogue.html"
candidates=set(map(int,re.findall(r'<article data-id="(\d+)"',cat.read_text())))
assert len(candidates)==566
archive=[];matches=set();complete=set()
for f in a.repo.rglob("*.zip"):
    if "数据表" not in f.name:continue
    with zipfile.ZipFile(f) as z:
        for n in z.namelist():
            if not n.endswith("gameItemData.xml"):continue
            b=z.read(n)
            encoding=re.search(br'encoding\s*=\s*["\']([^"\']+)["\']',b[:200],re.I)
            enc=encoding[1].decode("ascii") if encoding else "utf-8-sig"
            decoded=b.decode(enc).lstrip("\ufeff")
            decoded=re.sub(r"^\s*<\?xml[^?]*\?>","",decoded,count=1)
            rows=ET.fromstring(decoded).findall(".//GameItemDataBaseBean")
            ids=set()
            for x in rows:
                try:id=int(x.get("ItemId",""))
                except ValueError:continue
                ids.add(id)
                if id not in candidates:continue
                matches.add(id)
                try:
                    pos=[float(v) for v in x.get("ShowPoition","").strip("()").split(",")]
                    valid=(len(pos)==2 and 0<=int(x.get("DressType","-1"))<16 and bool(x.get("ItemName")) and int(x.get("Score","-1"))>=0 and len(x.findall("StyleList/ratio"))==26 and x.get("Rareness") is not None)
                except ValueError:valid=False
                if valid:complete.add(id)
            archive.append({"archive":f.name,"entry":"gameItemData.xml","records":len(rows),"ids":len(ids),"sha256":hashlib.sha256(b).hexdigest()})
meta={"candidate_ids":len(candidates),"archive_xml":archive,"candidate_matches":len(matches),"complete_draft_ids":sorted(complete),"new_equippable":0,"reason":"No unverified planning records promoted to production metadata."}
audio={}
for n in ["tongyongyin","daanniu","Ftishi","tanpai","fanye","S","ABC","F"]:
    b=(art/"Sound/UI"/(n+".mp3")).read_bytes()
    audio[n]="data:audio/mpeg;base64,"+base64.b64encode(b).decode()
data["audio"]=audio
motion={}
for n in ["NikkiBeginDress","DressTypeBarEntrance"]:
    f=art/"UI/Animation"/(n+".anim");s=f.read_text(encoding="utf-8-sig")
    part=s.split("m_PositionCurves:",1)[1].split("m_ScaleCurves:",1)[0]
    keys=[{"time":float(tm),"x":float(x),"y":float(y)} for tm,x,y in re.findall(r"- time: ([\d.\-]+)\s+value: \{x: ([\d.\-]+), y: ([\d.\-]+), z: [\d.\-]+\}",part)]
    assert len(keys)==2
    motion[n]={"keys":keys,"duration":keys[-1]["time"],"sha256":hashlib.sha256(f.read_bytes()).hexdigest()}
data["motion"]=motion
for name in ["faxing","shangyi","waitao","lianyiqun","xiazhuang","wazi","xiezi","shipin"]:
    im=Image.open(io.BytesIO(base64.b64decode(data["assets"]["atlas_DressPanelAtlas_"+name].split(",",1)[1]))).convert("RGBA")
    w,h=im.size;im=im.crop((0,0,round(w*.35),h));b=io.BytesIO();im.save(b,format="PNG")
    data["assets"]["r8icon_"+name]="data:image/png;base64,"+base64.b64encode(b.getvalue()).decode()
def rep(old,new):
    global t
    if old not in t:raise ValueError("missing target "+old[:80])
    t=t.replace(old,new,1)
rep("</style>",(here/"r8_skin.css").read_text()+"</style>")
rep('<button id="reset">Reset</button>','<button id="sound" aria-pressed="false">Âm thanh: tắt</button><button id="reset">Xóa Save</button>')
rep('background-image:linear-gradient(#fff6fa60,#fff6fa70),url(','background-image:linear-gradient(#fff6fa10,#fff6fa10),url(')
rep('<strong>\'+l.id+\' · \'+esc(l.name_vi||l.name)+\'</strong><br><small>','<span class="nodeEmblem">\'+(l.id%100)+\'</span><strong>\'+esc(l.name_vi||l.name)+\'</strong><small>')
rep('<div class="stageHelp">Chọn trang phục theo chủ đề</div>','<div class="stageHelp"><b>Chủ đề</b><div class="themeList">\'+theme(active)+\'</div></div>')
rep('function showDress(){','const styleVI=["Thanh lịch","Mộng mơ","Quyến rũ","Sang trọng","Thanh tân","Thời thượng","Cá tính","Đáng yêu","Đa dụng","Sân khấu","Ở nhà","Công sở","Hoài cổ","Cung đình","Tiên phong","Punk Gothic","Đồng quê","Đồng phục","Thường ngày","Trang trọng","Trưởng thành","Trẻ trung","Tiên tiến","Thể thao","Năng động","Đơn giản"];function theme(l){return l.styles.map(([id,w])=>\'<span class="\'+(w<0?"avoid":"prefer")+\'">\'+(w<0?"Tránh ":"")+(styleVI[id]||id)+\'</span>\').join("")}function showDress(){')
rep('<button id="finish"><img src="\'+asset("atlas_DressPanelAtlas_hz_ok")+\'">Chấm điểm</button>','<button id="finish">Chấm điểm</button>')
rep('style="--tabbg:url(\'+asset("atlas_DressPanelAtlas_"+tag)+\');--tabon:url(\'+asset("atlas_DressPanelAtlas_"+tag+"_effect")+\')"><span>','><img alt="" src="\'+asset("r8icon_"+tag)+\'"><span>')
rep('renderItems();compose();if(active.time>0)','renderItems();compose();nativeMotion("NikkiBeginDress",$("canvas"));nativeMotion("DressTypeBarEntrance",$("tabs"));if(active.time>0)')
rep('function finish(){if(screen!=="dress")return;stop();','function finish(){if(screen!=="dress")return;stop();playSound("Ftishi");')
rep('function showResult(){screen="result";','function showResult(){screen="result";playSound(lastResult.rank>=4?"S":lastResult.rank===0?"F":"ABC");')
rep('$("return").onclick=showMap;compose()','$("return").onclick=()=>{playSound("tanpai");showMap()};compose()')
rep('Nikki_Save_R7C.json','Nikki_Save_R8C.json')
rep('if(!s.bag||!s.records||![s.gold,s.energy,s.diamond,s.curr].every(Number.isFinite)||Object.keys(s.bag).some(id=>!I.has(+id)||!Number.isInteger(s.bag[id])||s.bag[id]<0))throw Error("Save không hợp lệ");','if(!validSave(s))throw Error("Save không hợp lệ");')
rep('const skins={','function validSave(s){if(!s||typeof s!=="object"||!s.bag||!s.records||Array.isArray(s.bag)||Array.isArray(s.records)||![s.gold,s.energy,s.diamond].every(v=>Number.isFinite(v)&&v>=0)||!L.has(s.curr))return false;if(Object.entries(s.bag).some(([id,q])=>!I.has(+id)||!Number.isInteger(q)||q<0))return false;return Object.entries(s.records).every(([id,r])=>L.has(+id)&&r&&[0,1,2,3].includes(r.state)&&Number.isFinite(r.best)&&Number.isInteger(r.rank)&&r.rank>=0&&r.rank<=6&&["bestDress","latestDress"].every(k=>r[k]===undefined||(Array.isArray(r[k])&&r[k].every(v=>I.has(v)))))}let audioEnabled=false,playing=[],audioEvents=[];function playSound(k){if(!audioEnabled||!D.audio[k])return;let a=new Audio(D.audio[k]);playing.push(a);a.volume=.55;a.onended=()=>{playing=playing.filter(x=>x!==a)};a.play().then(()=>audioEvents.push(k)).catch(()=>{});}function nativeMotion(k,el){if(!el||matchMedia("(prefers-reduced-motion: reduce)").matches)return;let m=D.motion[k],a=m.keys[0],b=m.keys[1],scale=Math.min(innerHeight/1136,1);el.animate([{translate:((a.x-b.x)*scale)+"px "+(-(a.y-b.y)*scale)+"px"},{translate:"0px 0px"}],{duration:m.duration*1000,easing:"linear"});}document.addEventListener("click",e=>{let b=e.target.closest("button");if(b&&!b.disabled&&b.id!=="sound"&&b.id!=="finish"&&b.id!=="return")playSound("tongyongyin")},true);$("sound").onclick=()=>{audioEnabled=!audioEnabled;$("sound").textContent="Âm thanh: "+(audioEnabled?"bật":"tắt");$("sound").setAttribute("aria-pressed",String(audioEnabled));if(audioEnabled)playSound("daanniu");else{playing.forEach(x=>x.pause());playing=[]}};const skins={')
rep('getLevels:()=>clone(D.levels)','getLevels:()=>clone(D.levels),getAudioEvents:()=>audioEvents.slice(),getMotion:()=>clone(D.motion),validateSave:validSave')
out=a.out/"Nikki_R8C_PRIVATE.html";out.write_text(t.replace("/*PRIVATE_DATA*/null",json.dumps(data,ensure_ascii=False,separators=(",",":")).replace("</","<\\/")),encoding="utf-8")
old.unlink();cat.rename(a.out/"Nikki_R8C_Archive_Catalogue.html")
report={"source":"247db1578231331165f0f665706197790efb86e3","baseline":"4a59cbe4cc7cc903bb5529f5743c7ca652262be4","metadata":meta,"audio_clips":list(audio),"native_motion":motion,"ui":"NGUI artwork, localized labels, browser-adapted map nodes","save_schema":"unchanged R6C key; stricter import","bytes":out.stat().st_size,"sha256":hashlib.sha256(out.read_bytes()).hexdigest()}
(a.out/"r8-build-receipt.json").write_text(json.dumps(report,ensure_ascii=False,indent=2))
print("R8C_BUILD "+json.dumps(report,ensure_ascii=False))
