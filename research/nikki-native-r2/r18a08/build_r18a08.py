import pathlib as P,hashlib,json,base64,io,argparse,re
from PIL import Image
p=argparse.ArgumentParser();p.add_argument('--base',type=P.Path,required=True);p.add_argument('--out',type=P.Path,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
h=lambda b:hashlib.sha256(b).hexdigest();raw=a.base.read_bytes();assert h(raw)=='bd8fa1e758c55d48f7ecde5c6abc10ec273c2d0fdbef1954a4fa1cc3ac26872a';s=raw.decode();x=s.index('const D=')+8;y=s.index(';if(!D)',x);d=json.loads(s[x:y]);assert len(d['r9']['items'])==455
here=P.Path(__file__).parent;js=(here/'studio.js').read_text();css=(here/'studio.css').read_text();old='function panel9(){';new=js+old+"if(view==='studio')return s18Studio();";assert s.count(old)==1;z=s.replace(old,new,1);pos=z.rfind('</style>');z=z[:pos]+css+z[pos:];assert z.replace(css,'',1).replace(new,old,1)==s;assert z[z.index('const D=')+8:z.index(';if(!D)')]==s[x:y];out=a.out/'Nikki_R18A08_PRIVATE.html';out.write_text(z)
art=[]
for k in sorted(set(re.findall(r"'(atlas_[^']+|dialog_4_[^']+|ui_coins_icon|ui_dress)'",js))):
 b=base64.b64decode(d['assets'][k].split(',')[1]);art.append({'source':k,'sha256':h(b),'size':list(Image.open(io.BytesIO(b)).size)})
r={'baseline_sha256':h(raw),'html_sha256':h(out.read_bytes()),'bytes':out.stat().st_size,'items':455,'inverse_patch_exact_baseline':True,'data_byte_identical':True,'scope':'studio panel dispatch, read-only renderer, scoped style; all original transaction handlers unchanged','native_art':art};(a.out/'build-receipt.json').write_text(json.dumps(r,indent=2));print(r['html_sha256'],r['bytes'])
