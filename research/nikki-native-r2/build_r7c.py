#!/usr/bin/env python3
import argparse,base64,hashlib,io,json,pathlib,re,subprocess,sys,zipfile
from PIL import Image
import UnityPy,xlrd
p=argparse.ArgumentParser();p.add_argument("--repo",type=pathlib.Path,required=True);p.add_argument("--out",type=pathlib.Path,required=True);a=p.parse_args()
here=pathlib.Path(__file__).resolve().parent
subprocess.run([sys.executable,str(here/"build_r6c.py"),"--repo",str(a.repo),"--out",str(a.out)],check=True)
old=a.out/"Nikki_R6C_PRIVATE.html";s=old.read_text();start=s.index("const D=")+8;end=s.index(";if(!D)",start);data=json.loads(s[start:end]);template=s[:start]+"/*PRIVATE_DATA*/null"+s[end:]
def png(im):
    b=io.BytesIO();im.save(b,format="PNG");return "data:image/png;base64,"+base64.b64encode(b.getvalue()).decode()
tr=a.repo/"trunk"; atlas=tr/"Assets/Resources/Art/UI/Atlas"; receipts=[]
for name in ["DressPanelAtlas","DressTypeBarAtlas","AreaMapIconAtlas","LevelDialogAtlas","SideBarIconAtlas"]:
    im=Image.open(atlas/(name+".png")).convert("RGBA")
    raw=(atlas/(name+".prefab")).read_text(encoding="utf-8-sig")
    for row in re.split(r"(?m)^  - name: ",raw)[1:]:
        n=row.splitlines()[0].strip()
        f={k:int(v) for k,v in re.findall(r"(?m)^    (\w+): (-?\d+)\s*$",row)}
        x,y,w,h=(f[k] for k in ("x","y","width","height"));assert 0<=x and 0<=y and x+w<=im.width and y+h<=im.height
        cut=im.crop((x,y,x+w,y+h));l,t,r,b=(max(0,f.get("padding"+k,0)) for k in ("Left","Top","Right","Bottom"))
        if any((l,t,r,b)):
            canvas=Image.new("RGBA",(w+l+r,h+t+b));canvas.paste(cut,(l,t));cut=canvas
        data["assets"]["atlas_"+name+"_"+n]=png(cut);receipts.append({"atlas":name,"sprite":n,"rect":[x,y,w,h],"padding":[l,t,r,b]})
vi=json.loads((here/"r7_vi.json").read_text())
for kind in ("items","levels","maps"):
    for item in data[kind]:item["name_vi"]=vi[kind][str(item["id"])]
for k,d in data["dialogs"].items():
    assert len(d["lines"])==len(vi["dialog"][k])
    for j,line in enumerate(d["lines"]):
        line["text_vi"]=vi["dialog"][k][j]
        for n in line["npcs"]:n["name_vi"]=vi["npcs"].get(n["name"],n["name"])
# Inspect extra texture names, never invent missing native gameplay metadata.
known={i["id"] for i in data["items"]};candidate=[];icons_only=0;unknown=0;errors=[]
for bundle in sorted((tr/"StreamingAssets/Dress").glob("*.assetbundle")):
    bid=int(bundle.stem)
    if bid in known:continue
    try:
        named={}
        for o in UnityPy.load(str(bundle)).objects:
            if o.type.name!="Texture2D":continue
            obj=o.read();m=re.search(r"(?:^|[/\\])0_(\d+)_(\d+)(?:\.png)?$",obj.m_Name,re.I)
            if m and int(m[1])==bid:named[int(m[2])]=obj
        layers=sorted(k for k in named if k in (1,2,9))
        if not layers:
            if 0 in named:icons_only+=1
            else:unknown+=1
            continue
        images=[]
        for k in layers:
            im=named[k].image.convert("RGBA");size=list(im.size);im.thumbnail((170,220))
            images.append({"suffix":k,"size":size,"preview":png(im)})
        candidate.append({"id":bid,"layers":images})
    except Exception as e:errors.append({"id":bid,"error":str(e)[:120]})
planning=[]
def sheets(book):return [{"name":sh.name,"rows":sh.nrows,"columns":sh.ncols,"header":[str(v)[:100] for v in sh.row_values(0)] if sh.nrows else []} for sh in book.sheets()]
for f in a.repo.rglob("*.xls"):
    if "NGUI" in str(f):continue
    try:planning.append({"file":f.name,"sheets":sheets(xlrd.open_workbook(str(f)))})
    except Exception as e:planning.append({"file":f.name,"error":str(e)[:100]})
for f in a.repo.rglob("*.zip"):
    if "数据表" not in f.name:continue
    with zipfile.ZipFile(f) as z:
        entry={"file":f.name,"entries":[]}
        for n in z.namelist():
            row={"name":n}
            if n.lower().endswith(".xls"):
                try:row["sheets"]=sheets(xlrd.open_workbook(file_contents=z.read(n)))
                except Exception as e:row["error"]=str(e)[:100]
            entry["entries"].append(row)
        planning.append(entry)
tiles=[]
for c in candidate:
    imgs="".join('<div><img loading="lazy" src="'+l["preview"]+'"><small>_'+str(l["suffix"])+' · '+str(l["size"][0])+'×'+str(l["size"][1])+'</small></div>' for l in c["layers"])
    tiles.append('<article data-id="'+str(c["id"])+'"><h3>'+str(c["id"])+'</h3><section>'+imgs+'</section></article>')
catalog='<!doctype html><html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Nikki · Kho lớp gốc</title><style>body{font:15px system-ui;background:#f9e6ed;color:#644355;margin:24px}main{display:grid;grid-template-columns:repeat(auto-fill,minmax(185px,1fr));gap:12px}article{background:white;border:1px solid #dfb5c5;border-radius:12px;padding:10px}article section{display:flex;gap:5px;flex-wrap:wrap}img{max-width:150px;height:160px;object-fit:contain;background:#eae2e9}small{display:block}input{padding:8px;margin:10px 0}</style><h1>Kho lớp trang phục gốc — nghiên cứu</h1><p>'+str(len(candidate))+' ID có lớp ảnh gốc ngoài 93 vật phẩm gameplay. Chưa đủ ánh xạ tọa độ hoặc chỉ số để mặc/chấm điểm. Không tự suy diễn metadata.</p><input id="q" placeholder="Tìm ID" oninput="document.querySelectorAll(\'article\').forEach(x=>x.hidden=!x.dataset.id.includes(this.value))"><main>'+''.join(tiles)+'</main></html>'
(a.out/"Nikki_R7C_Archive_Catalogue.html").write_text(catalog,encoding="utf-8")
def replace(old,new):
    global template
    if old not in template:raise ValueError("Patch target missing: "+old[:100])
    template=template.replace(old,new)
replace("</style>",(here/"r7_skin.css").read_text()+"</style>")
replace("暖暖 · Nikki","Nikki · Ngôi sao thời trang")
for oldname,newname in [("esc(m.name)","esc(m.name_vi||m.name)"),("esc(l.name)","esc(l.name_vi||l.name)"),("esc(active.name)","esc(active.name_vi||active.name)"),("esc(line.npcs[0]?.name)","esc(line.npcs[0]?.name_vi||line.npcs[0]?.name)"),("esc(line.text)","esc(line.text_vi||line.text)"),("esc(i.name)","esc(i.name_vi||i.name)"),("esc(I.get(id)?.name)","esc(I.get(id)?.name_vi||I.get(id)?.name)")]:replace(oldname,newname)
replace('<section class="panel"><h2>\'+active.id','<section class="panel dialogPanel"><h2>\'+active.id')
replace('<div id="canvas" class="canvas"></div></section>','<div id="canvas" class="canvas"></div><div class="stageLabel">Phòng thay đồ</div><div class="stageHelp">Chọn trang phục theo chủ đề</div></section>')
replace('<button id="finish">Chấm điểm</button><button id="clear">Đặt lại</button>','<button id="finish"><img src="\'+asset("atlas_DressPanelAtlas_hz_ok")+\'">Chấm điểm</button><button id="clear"><img src="\'+asset("atlas_SideBarIconAtlas_M_restore-hd")+\'">Đặt lại</button>')
replace('names.map((n,k)=>\'<button data-cat="\'+k+\'" class="\'+(k===category?"on":"")+\'">\'+n+\'</button>\')','names.map((n,k)=>{let tag=catArt(k);return \'<button data-cat="\'+k+\'" class="\'+(k===category?"on":"")+\'" style="--tabbg:url(\'+asset("atlas_DressPanelAtlas_"+tag)+\');--tabon:url(\'+asset("atlas_DressPanelAtlas_"+tag+"_effect")+\')"><span>\'+n+\'</span></button>\'})')
replace("function renderItems(){",'function catArt(k){return ["faxing","shangyi","waitao","lianyiqun","xiazhuang","wazi","xiezi","shipin","shipin","shipin","shipin","shipin","shipin","shipin","shipin","shipin"][k]}function renderItems(){')
replace('<section class="panel result"><h2>','<section class="panel result"><div class="avatarPreview" id="stage"><div class="canvas" id="canvas"></div></div><div class="summary"><h2>')
replace('<h1 id="score">\'+r.total+\'</h1>','<div class="scoreStrip"><h1 id="score">\'+r.total+\'</h1></div>')
replace('<button id="return">Về bản đồ</button></section>\';$("return").onclick=showMap','<button id="return">Về bản đồ</button></div></section>\';$("return").onclick=showMap;compose()')
replace('<button id="reset">Reset</button>','<button id="backup">Lưu</button><button id="restore">Nạp</button><button id="reset">Reset</button><input type="file" id="savefile" accept=".json" hidden>')
replace('$("home").onclick=showMap;', '''const skins={top:"atlas_DressPanelAtlas_ding",mission:"atlas_DressPanelAtlas_mission_name",rail:"atlas_DressPanelAtlas_hz_sk",missionnode:"atlas_AreaMapIconAtlas_mission_normal",speech:"atlas_LevelDialogAtlas_d_dh",confirm:"atlas_DressPanelAtlas_k_l",scorebar:"atlas_DressPanelAtlas_fs_gan",wardbg:"wardrobe_bg"};for(let [k,v] of Object.entries(skins))document.documentElement.style.setProperty("--"+k,"url("+asset(v)+")");$("backup").onclick=()=>{let u=URL.createObjectURL(new Blob([JSON.stringify(state)],{type:"application/json"}));let a=document.createElement("a");a.href=u;a.download="Nikki_Save_R7C.json";a.click();setTimeout(()=>URL.revokeObjectURL(u),1000)};$("restore").onclick=()=>$("savefile").click();$("savefile").onchange=async e=>{try{let s=JSON.parse(await e.target.files[0].text());if(!s.bag||!s.records||![s.gold,s.energy,s.diamond,s.curr].every(Number.isFinite)||Object.keys(s.bag).some(id=>!I.has(+id)||!Number.isInteger(s.bag[id])||s.bag[id]<0))throw Error("Save không hợp lệ");state=s;save();showMap()}catch(e){alert("Không nạp được dữ liệu: "+e.message)}e.target.value=""};$("home").onclick=showMap;''')
payload=json.dumps(data,ensure_ascii=False,separators=(",",":")).replace("</","<\\/")
file=a.out/"Nikki_R7C_PRIVATE.html";file.write_text(template.replace("/*PRIVATE_DATA*/null",payload),encoding="utf-8");old.unlink()
report={"source":"247db1578231331165f0f665706197790efb86e3","atlas_sprites":len(receipts),"atlas_count":5,"items_localized":len(data["items"]),"stages_localized":len(data["levels"]),"dialog_lines_localized":sum(len(d["lines"]) for d in data["dialogs"].values()),"active_items":len(data["items"]),"additional_layer_candidate_ids":len(candidate),"additional_layer_images":sum(len(c["layers"]) for c in candidate),"icons_only":icons_only,"unclassified":unknown,"archive_errors":errors,"new_equippable":0,"planning_schemas":planning,"bytes":file.stat().st_size,"sha256":hashlib.sha256(file.read_bytes()).hexdigest(),"ui_layout":"NGUI-derived art and vertical category bar, browser adaptation; not pixel parity","original_chinese_preserved":True}
(a.out/"r7-build-receipt.json").write_text(json.dumps(report,ensure_ascii=False,indent=2))
(a.out/"r7-atlas-receipt.json").write_text(json.dumps(receipts,indent=2))
print("R7C_BUILD "+json.dumps(report,ensure_ascii=False))
