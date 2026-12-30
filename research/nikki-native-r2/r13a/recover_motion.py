#!/usr/bin/env python3
"""Targeted upstream native motion source transport. Ciphertext only."""
import argparse,hashlib,io,json,os,pathlib,subprocess,zipfile
from cryptography.hazmat.primitives import hashes,serialization
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
p=argparse.ArgumentParser();p.add_argument("--repo",type=pathlib.Path,required=True);p.add_argument("--packet",type=pathlib.Path,required=True);p.add_argument("--public",type=pathlib.Path,required=True);a=p.parse_args()
ref="247db1578231331165f0f665706197790efb86e3"
if not a.repo.exists():
    subprocess.run(["git","init",str(a.repo)],check=True)
    subprocess.run(["git","-C",str(a.repo),"fetch","--depth=1","https://github.com/spawn66336/NikkiUp2U_U3DDemo.git",ref],check=True)
    subprocess.run(["git","-C",str(a.repo),"checkout","--detach","FETCH_HEAD"],check=True)
assert subprocess.check_output(["git","-C",str(a.repo),"rev-parse","HEAD"],text=True).strip()==ref
root=a.repo/"trunk/Assets/Resources/Art/SpecialEffect"
files={"renwu.png":root/"renwu.png","renwu.prefab":root/"renwu.prefab"}
for k in ["idle","walk"]:
    name="eff_renwu_"+k
    for ext in [".prefab",".anim",".controller"]:
        files[name+ext]=root/"Prefab"/name/(name+ext)
b=io.BytesIO();receipt={}
with zipfile.ZipFile(b,"w",zipfile.ZIP_DEFLATED) as z:
    for name,path in files.items():
        raw=path.read_bytes()
        sha=hashlib.sha1(("blob "+str(len(raw))+"\0").encode()+raw).hexdigest()
        expected=subprocess.check_output(["git","-C",str(a.repo),"rev-parse",ref+":"+str(path.relative_to(a.repo))],text=True).strip()
        assert sha==expected
        receipt[name]={"bytes":len(raw),"git_blob":sha,"sha256":hashlib.sha256(raw).hexdigest()}
        z.writestr(name,raw)
    z.writestr("source-receipt.json",json.dumps({"source":ref,"files":receipt},indent=2))
plain=b.getvalue();key=AESGCM.generate_key(bit_length=256);nonce=os.urandom(12)
pub=serialization.load_pem_public_key(a.public.read_bytes())
wrapped=pub.encrypt(key,padding.OAEP(mgf=padding.MGF1(hashes.SHA256()),algorithm=hashes.SHA256(),label=None))
assert len(wrapped)==256
cipher=AESGCM(key).encrypt(nonce,plain,b"NK6C")
assert AESGCM(key).decrypt(nonce,cipher,b"NK6C")==plain
a.packet.parent.mkdir(parents=True,exist_ok=True);a.packet.write_bytes(b"NK6C"+wrapped+nonce+cipher)
print("R13A_SOURCE "+json.dumps({"source":ref,"files":receipt,"cipher_sha256":hashlib.sha256(a.packet.read_bytes()).hexdigest(),"plaintext_uploaded":False}))
