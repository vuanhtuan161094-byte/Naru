import argparse, pathlib, subprocess, re, json, hashlib, io, os, zipfile, xml.etree.ElementTree as ET
import UnityPy
from cryptography.hazmat.primitives import hashes,serialization
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
p=argparse.ArgumentParser();p.add_argument("--repo",type=pathlib.Path,required=True);p.add_argument("--packet",type=pathlib.Path,required=True);p.add_argument("--public",type=pathlib.Path,required=True);a=p.parse_args()
ref="247db1578231331165f0f665706197790efb86e3"
subprocess.run(["git","init",str(a.repo)],check=True);subprocess.run(["git","-C",str(a.repo),"fetch","--depth=1","https://github.com/spawn66336/NikkiUp2U_U3DDemo.git",ref],check=True);subprocess.run(["git","-C",str(a.repo),"checkout","--detach","FETCH_HEAD"],check=True)
assert subprocess.check_output(["git","-C",str(a.repo),"rev-parse","HEAD"],text=True).strip()==ref
tr=a.repo/"trunk"; known={int(x.get("ItemId")) for x in ET.parse(tr/"StreamingAssets/Config/Server/gameItemData.xml").getroot().findall("GameItemDataBaseBean")}
pilot={10331,10334,10337,10135,10138,10280,10315,10431,10432,10427,10087,10134,10133,10218,10219,10401,10287,10039,10296}
rows=[];out=io.BytesIO()
with zipfile.ZipFile(out,"w",zipfile.ZIP_DEFLATED,compresslevel=4) as z:
 for f in sorted((tr/"StreamingAssets/Dress").glob("*.assetbundle")):
  id=int(f.stem)
  if id in known or id in pilot:continue
  named={}
  for o in UnityPy.load(str(f)).objects:
   if o.type.name!="Texture2D":continue
   t=o.read();m=re.search(r"(?:^|[/\\])0_(\d+)_(\d+)(?:\.png)?$",t.m_Name,re.I)
   if m and int(m[1])==id:named[int(m[2])]=t
  layers=sorted(k for k in named if k in (1,2,9))
  if not layers:continue
  row={"id":id,"bundle_sha256":hashlib.sha256(f.read_bytes()).hexdigest(),"layers":[]}
  for k in layers+([0] if 0 in named else []):
   im=named[k].image.convert("RGBA");buf=io.BytesIO();im.save(buf,format="PNG");raw=buf.getvalue();path=f"{id}/{k}.png";z.writestr(path,raw)
   row["layers"].append({"suffix":k,"name":named[k].m_Name,"size":list(im.size),"path":path,"sha256":hashlib.sha256(raw).hexdigest()})
  rows.append(row)
 assert len(rows)==547,len(rows)
 receipt={"source":ref,"candidate_count":len(rows),"layer_count":sum(sum(x["suffix"]!=0 for x in row["layers"]) for row in rows),"icons":sum(sum(x["suffix"]==0 for x in row["layers"]) for row in rows),"items":rows}
 z.writestr("manifest.json",json.dumps(receipt,separators=(",",":")))
plain=out.getvalue();key=AESGCM.generate_key(bit_length=256);nonce=os.urandom(12);pub=serialization.load_pem_public_key(a.public.read_bytes());wrapped=pub.encrypt(key,padding.OAEP(mgf=padding.MGF1(hashes.SHA256()),algorithm=hashes.SHA256(),label=None));cipher=AESGCM(key).encrypt(nonce,plain,b"NK6C");assert AESGCM(key).decrypt(nonce,cipher,b"NK6C")==plain
a.packet.parent.mkdir(parents=True,exist_ok=True);a.packet.write_bytes(b"NK6C"+wrapped+nonce+cipher)
print("R14B_RECOVERY "+json.dumps({k:v for k,v in receipt.items() if k!="items"}|{"zip_bytes":len(plain),"cipher_sha256":hashlib.sha256(a.packet.read_bytes()).hexdigest(),"plaintext_uploaded":False}))
