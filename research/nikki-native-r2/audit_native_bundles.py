#!/usr/bin/env python3
"""Read/decode original UnityRaw assets; report counts only. Never export images."""
import argparse, collections, hashlib, importlib.metadata, json, pathlib, time
import UnityPy
def main():
    p=argparse.ArgumentParser()
    p.add_argument("--repo",type=pathlib.Path,required=True)
    p.add_argument("--report",type=pathlib.Path,required=True)
    a=p.parse_args()
    bundles=sorted((a.repo/"trunk/StreamingAssets/Dress").glob("*.assetbundle"))
    counts=collections.Counter()
    types=collections.Counter()
    formats=collections.Counter()
    errors=collections.Counter()
    missing=[]
    empty=[]
    samples=[]
    started=time.monotonic()
    for b in bundles:
        counts["bundles_seen"]+=1
        try:
            env=UnityPy.load(str(b))
            objs=list(env.objects)
            counts["bundles_opened"]+=1
            ts=[o for o in objs if o.type.name=="Texture2D"]
            for o in objs: types[o.type.name]+=1
            if not ts: empty.append(b.stem)
            bundle_ok=True
            for o in ts:
                counts["texture_objects"]+=1
                try:
                    obj=o.read()
                    formats[str(obj.m_TextureFormat)]+=1
                    image=obj.image
                    image.load()
                    if not image.width or not image.height: raise ValueError("empty image")
                    counts["textures_decoded"]+=1
                    if len(samples)<8: samples.append({"bundle":b.stem,"width":image.width,"height":image.height,"mode":image.mode})
                except Exception as e:
                    bundle_ok=False
                    counts["texture_errors"]+=1
                    errors["texture:"+type(e).__name__]+=1
            if ts and bundle_ok: counts["bundles_all_textures_decoded"]+=1
        except Exception as e:
            counts["bundle_errors"]+=1
            missing.append(b.stem)
            errors["bundle:"+type(e).__name__]+=1
        if counts["bundles_seen"]%250==0: print("Processed",counts["bundles_seen"],flush=True)
    r={"unitypy_version":importlib.metadata.version("UnityPy"),"counts":dict(counts),"object_types":dict(types),"texture_formats":dict(formats),"errors":dict(errors),"unopened_bundle_ids":missing,"bundles_without_textures":empty,"sample_dimensions_only":samples,"elapsed_seconds":round(time.monotonic()-started,2),"unity_runtime":"NOT_RUN","artifacts_published":False}
    a.report.write_text(json.dumps(r,indent=2),encoding="utf-8")
    print(json.dumps(r,indent=2))
    if len(bundles)!=1741 or counts["bundles_opened"]!=1741 or counts["texture_errors"] or counts["bundles_all_textures_decoded"]!=1741: raise SystemExit("Bundle decode parity not complete; see receipt")
if __name__=="__main__":main()
