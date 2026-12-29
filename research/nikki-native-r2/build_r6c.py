#!/usr/bin/env python3
"""Build a private offline browser port from a pinned upstream checkout. Never publish output."""
import argparse, base64, io, json, pathlib, re, subprocess, xml.etree.ElementTree as ET, hashlib
import UnityPy
REF="247db1578231331165f0f665706197790efb86e3"
URL="https://github.com/spawn66336/NikkiUp2U_U3DDemo.git"
p=argparse.ArgumentParser()
p.add_argument("--repo",type=pathlib.Path,required=True)
p.add_argument("--out",type=pathlib.Path,required=True)
a=p.parse_args()
repo=a.repo.resolve(); out=a.out.resolve()
if out==repo or repo in out.parents: raise SystemExit("Output must be outside original checkout")
if not repo.exists():
    repo.parent.mkdir(parents=True,exist_ok=True)
    subprocess.run(["git","init",str(repo)],check=True)
    subprocess.run(["git","-C",str(repo),"fetch","--depth=1",URL,REF],check=True)
    subprocess.run(["git","-C",str(repo),"checkout","--detach","FETCH_HEAD"],check=True)
if subprocess.check_output(["git","-C",str(repo),"rev-parse","HEAD"],text=True).strip()!=REF: raise SystemExit("Wrong source checkpoint")
if subprocess.check_output(["git","-C",str(repo),"status","--porcelain","--untracked-files=no"]).strip(): raise SystemExit("Use clean source")
tr=repo/"trunk"; conf=tr/"StreamingAssets/Config/Server"; art=tr/"Assets/Resources/Art"; orig=tr/"OriginDressAssets/Dress"
def xml(n):return ET.parse(conf/n).getroot()
def png(b):return "data:image/png;base64,"+base64.b64encode(b).decode()
def filepng(p):return png(p.read_bytes())
def dec(o):
    t=o.read(); im=t.image.convert("RGBA"); buf=io.BytesIO();im.save(buf,format="PNG");return t.m_Name,png(buf.getvalue()),im.size
assets={}; items=[]; unresolved=[]; mapping=[]
for x in xml("gameItemData.xml").findall("GameItemDataBaseBean"):
    d=x.attrib; id=int(d["ItemId"]); slot=int(d["DressType"])
    row={"id":id,"slot":slot,"name":d["ItemName"],"rarity":int(d["Rareness"]),"score":int(d["Score"]),"pos":[float(i) for i in d["ShowPoition"].strip("()").split(",")],"styles":[float(v.text) for v in x.findall("StyleList/ratio")],"attrs":[[int(v.get("Type")),int(v.get("Id"))] for v in x.findall("AttributeList/Attribute")],"layers":[]}
    env=UnityPy.load(str(tr/"StreamingAssets/Dress"/(str(id)+".assetbundle")))
    named={}
    for o in env.objects:
        if o.type.name!="Texture2D":continue
        name,data,size=dec(o)
        m=re.search(r"(?:^|[/\\])0_"+str(id)+r"_(\d+)(?:\.png)?$",name,re.I)
        if not m:
            m=re.fullmatch(r"0_"+str(id)+r"_(\d+)(?:\.png)?",name,re.I)
        if m:
            suffix=int(m[1])
            if suffix in named: raise ValueError("Duplicate named layer "+str(id))
            named[suffix]=(data,name,size,"bundle")
    # Prefer native named objects; use exact matching PNG from original source if absent.
    for f in orig.glob("0_"+str(id)+"_*.png"):
        suffix=int(f.stem.rsplit("_",1)[1])
        if suffix not in named: named[suffix]=(filepng(f),f.name,None,"original PNG")
    for suffix in sorted(named):
        data,name,size,origin=named[suffix]
        key=str(id)+"_"+str(suffix); assets[key]=data
        mapping.append({"id":id,"suffix":suffix,"name":name,"source":origin})
        if suffix==0: row["icon"]=key
        elif suffix in (1,2): row["layers"].append(key)
        elif suffix==9 and not any(k in named for k in (1,2)): row["layers"].append(key)
    if not row["layers"] or "icon" not in row: unresolved.append({"id":id,"names":list(named)})
    items.append(row)
if unresolved: raise SystemExit("Unresolved native asset roles: "+json.dumps(unresolved))
for n in ["changeclothes","defaultclothes","nikki_1","nikki_2","0_11026_1","0_11026_2"]:
    assets[n]=filepng(art/"Dress"/(n+".png"))
assets["wardrobe_bg"]=filepng(art/"UI/Texture/DressBackground/4_100_1_i5.png")
for folder,prefix in [("LevelDialogBackground","dialog_"),("NPC","npc_"),("AreaMap","map_")]:
    for f in (art/"UI/Texture"/folder).glob("*.png"):assets[prefix+f.stem]=filepng(f)
for n in ["F_0","C_0","B_0","A_0","S_0","SS_0","SSS_0","coins_icon","diamond","gamestart","faxing","dress","back"]:
    f=art/"UI/Texture/common-1"/(n+".png")
    if f.exists():assets["ui_"+n]=filepng(f)
# attribute.xml intentionally contains several root elements; mirror original section parser.
raw=(conf/"attribute.xml").read_text(encoding="utf-8-sig")
def section(n):return ET.fromstring(re.search(r"<"+n+r">.*?</"+n+r">",raw,re.S).group())
matrix={t.get("id"):{r.get("id"):[float(v) for v in r.text.split()] for r in t} for t in section("AttributeList")}
body=[float(x.get("ratio")) for x in section("BodyPartList")]
rarity=[float(x.get("ratio")) for x in section("RarenessList")]
maps=[];levels=[]
def cond(x,tag):return [[int(t.get("Type")),t.get("Value")] for t in x.findall(tag)]
for m in xml("areamap.xml").findall("Map"):
    mid=int(m.get("Id"));maps.append({"id":mid,"name":m.get("Name"),"conditions":cond(m,"MapUnlockCondition")})
    for l in m.findall("Level"):
        levels.append({"id":int(l.get("Id")),"map":mid,"name":l.get("Name"),"finish":int(l.get("FinishGrade")),"time":int(l.get("LimiteTime")),"reward":int(l.get("RewardId")),"dialog":int(l.get("DialogId")),"conditions":cond(l,"UnLockCondition"),"styles":[[int(x.get("Id")),float(x.get("Ratio"))] for x in l.findall("RatingFactor/Style")],"attrs":[[int(x.get("Type")),int(x.get("Id")),float(x.get("Ratio"))] for x in l.findall("RatingFactor/Attribute")],"grades":[[int(x.get("Grade")),int(x.get("MaxScore")),int(x.get("UsePower"))] for x in l.findall("RatingRule/GradeInfo")]})
dialogs={}
for d in xml("leveldialog.xml"):
    dialogs[d.get("Id")]={"bg":"dialog_"+d.get("BackgroundImageId"),"lines":[{"text":c.findtext("Value"),"key":c.findtext("Key")=="True","npcs":[{"name":n.get("Name"),"img":"npc_"+n.get("ImageId"),"pos":int(n.get("Position"))} for n in c.findall("NPCS/NPC")]} for c in d.findall("Content")]}
rewards={r.get("Id"):{"num":int(r.get("Num")),"items":[[int(x.get("Id")),float(x.get("Ratio"))] for x in r.findall("Item")]} for r in xml("rewards.xml")}
player=xml("playerInfo.xml")
initial={"gold":int(player.get("Gold")),"energy":int(player.get("Energy")),"diamond":int(player.get("Diamond")),"curr":int(player.get("CurrLevelId")),"bag":{x.get("ItemId"):int(x.get("ItemCount")) for x in xml("bagItem.xml")},"records":{x.get("LevelId"):{"state":int(x.get("State")),"best":int(x.get("HighestScore")),"rank":int(x.get("HighestRank"))} for x in player.findall("LevelRecordList/LevelRecordInfo")}}
assert len(items)==93 and len(levels)==10 and len(maps)==2
data={"items":items,"assets":assets,"matrix":matrix,"body":body,"rarity":rarity,"maps":maps,"levels":levels,"dialogs":dialogs,"rewards":rewards,"initial":initial}
template=pathlib.Path(__file__).with_name("R6C_runtime.html").read_text()
payload=json.dumps(data,ensure_ascii=False,separators=(",",":")).replace("</","<\\/")
out.mkdir(parents=True,exist_ok=True)
file=out/"Nikki_R6C_PRIVATE.html";file.write_text(template.replace("/*PRIVATE_DATA*/null",payload),encoding="utf-8")
report={"source":REF,"items":len(items),"layers":sum(len(x["layers"]) for x in items),"embedded_images":len(assets),"levels":len(levels),"bytes":file.stat().st_size,"sha256":hashlib.sha256(file.read_bytes()).hexdigest(),"unresolved":unresolved,"role_mapping":"named suffix; legacy LoadAll order not Unity verified"}
(out/"build-receipt.json").write_text(json.dumps(report,indent=2))
(out/"private-role-map.json").write_text(json.dumps(mapping,indent=2))
print("R6C_BUILD "+json.dumps(report))
