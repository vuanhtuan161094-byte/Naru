#!/usr/bin/env python3
"""Encrypt explicitly selected private runtime outputs before artifact transport.
Only the recipient public key is committed. Never upload raw assets or plaintext ZIP.
"""
import argparse, hashlib, io, json, os, pathlib, zipfile
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
p=argparse.ArgumentParser()
p.add_argument("--out",type=pathlib.Path,required=True)
p.add_argument("--encrypted",type=pathlib.Path,required=True)
p.add_argument("--public",type=pathlib.Path,required=True)
a=p.parse_args()
receipt=json.loads((a.out/"runtime-receipt.json").read_text())
assert receipt["stages_finished"]==10 and receipt["score_parity"]==10
assert receipt["save_reload"] and not receipt["js_errors"] and not receipt["external_requests"]
names=["Nikki_R7C_PRIVATE.html","Nikki_R7C_Archive_Catalogue.html","r7-build-receipt.json","r7-atlas-receipt.json","runtime-receipt.json","map.png","dialog.png","wardrobe.png","result.png"]
buff=io.BytesIO()
with zipfile.ZipFile(buff,"w",zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for name in names:
        file=a.out/name
        assert file.is_file(), name
        z.write(file,name)
plain=buff.getvalue()
key=AESGCM.generate_key(bit_length=256); nonce=os.urandom(12)
pub=serialization.load_pem_public_key(a.public.read_bytes())
wrapped=pub.encrypt(key,padding.OAEP(mgf=padding.MGF1(hashes.SHA256()),algorithm=hashes.SHA256(),label=None))
assert len(wrapped)==256
cipher=AESGCM(key).encrypt(nonce,plain,b"NK6C")
assert AESGCM(key).decrypt(nonce,cipher,b"NK6C")==plain
packet=b"NK6C"+wrapped+nonce+cipher
a.encrypted.parent.mkdir(parents=True,exist_ok=True);a.encrypted.write_bytes(packet)
print("R6C_ENCRYPTED_RECEIPT "+json.dumps({"files":len(names),"bytes":len(packet),"sha256":hashlib.sha256(packet).hexdigest(),"algorithm":"RSA-OAEP-SHA256 + AES-256-GCM","plaintext_uploaded":False,"roundtrip_verified":True}))
