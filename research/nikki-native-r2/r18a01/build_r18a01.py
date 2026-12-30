import pathlib as P,hashlib,json,base64,argparse,io
from PIL import Image
p=argparse.ArgumentParser();p.add_argument('--base',type=P.Path,required=True);p.add_argument('--out',type=P.Path,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
raw=a.base.read_bytes();sha=lambda b:hashlib.sha256(b).hexdigest();assert sha(raw)=='5ea5380dbf3897936f62805bb66037ea829361babbb5c761d72a409d3aa7f118';s=raw.decode();x=s.index('const D=')+8;y=s.index(';if(!D)',x);d=json.loads(s[x:y]);assert len(d['r9']['items'])==455
here=P.Path(__file__).parent;i=s.index('function r17Home(){');j=s.index('function r17Header(){',i);new=s[:i]+(here/'home.js').read_text()+s[j:]
# Only home-specific stage inline decoration, sourced from the existing original atlas.
old="'<section class=\"r9stage '+(home?'r17homeStage':'r17dressStage')+'\">'"; # actual string includes next div; use exact substring
old="'<section class=\"r9stage '+(home?'r17homeStage':'r17dressStage')+'\"><div class=\"r17stageframe\">"
rep="'<section class=\"r9stage '+(home?'r17homeStage':'r17dressStage')+'\"'+(home?' style=\"--r18stageframe:url('+img('atlas_DressPanelAtlas_hz_wbbj')+')\"':'')+'><div class=\"r17stageframe\">"
assert new.count(old)==1;new=new.replace(old,rep,1)
i=new.rfind('</style>');new=new[:i]+(here/'home.css').read_text()+new[i:];out=a.out/'Nikki_R18A01_PRIVATE.html';out.write_text(new)
assert new[new.index('const D=')+8:new.index(';if(!D)')]==s[x:y]
# Inverse edits recover exact baseline, proving scope of changes.
rev=new.replace((here/'home.css').read_text(),'',1).replace(rep,old,1).replace((here/'home.js').read_text(),s[s.index('function r17Home(){'):s.index('function r17Header(){')],1);assert rev==s
keys=['atlas_DressPanelAtlas_hz_wbbj','atlas_DressPanelAtlas_hz_dw','atlas_AreaMapIconAtlas_zjm_dress','atlas_SideBarIconAtlas_X_lihe_xiao-hd','atlas_AreaMapIconAtlas_shops','atlas_SideBarIconAtlas_D_huanzhuang-hd','atlas_SideBarIconAtlas_M_shuoming-hd','map_3_1_1','wardrobe_bg']
assets=[]
for k in keys:
 b=base64.b64decode(d['assets'][k].split(',')[1]);im=Image.open(io.BytesIO(b));assets.append({'key':k,'size':im.size,'sha256':sha(b),'source':'R17A embedded original art / recovered atlas sprite'})
receipt={'baseline_sha256':sha(raw),'html_sha256':sha(out.read_bytes()),'bytes':out.stat().st_size,'items':455,'data_byte_identical':True,'inverse_patch_exact_baseline':True,'scope':'home markup, home-only stage decoration and scoped CSS','art_receipts':assets};(a.out/'build-receipt.json').write_text(json.dumps(receipt,indent=2));print(receipt)
