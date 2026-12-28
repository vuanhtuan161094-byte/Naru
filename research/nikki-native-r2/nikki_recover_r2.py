#!/usr/bin/env python3
"""Private research only. Run in a network-enabled environment. Never publishes."""
import argparse,base64,hashlib,json,subprocess,sys,pathlib,collections
P=pathlib.Path
REF='247db1578231331165f0f665706197790efb86e3'
URL='https://github.com/spawn66336/NikkiUp2U_U3DDemo.git'
p=argparse.ArgumentParser();p.add_argument('--repo',type=P,default=P('NikkiUp2U_U3DDemo'));p.add_argument('--viewer',type=P,default=P(__file__).with_name('Nikki_Native_R2.html'));p.add_argument('--out',type=P,default=P('Nikki_R2_Research'));p.add_argument('--extract-bundles',action='store_true');a=p.parse_args()
a.out.mkdir(parents=True,exist_ok=True)
if not a.repo.exists():
    subprocess.run(['git','init',str(a.repo)],check=True)
    subprocess.run(['git','-C',str(a.repo),'fetch','--depth','1',URL,REF],check=True)
    subprocess.run(['git','-C',str(a.repo),'checkout','--detach','FETCH_HEAD'],check=True)
actual=subprocess.check_output(['git','-C',str(a.repo),'rev-parse','HEAD'],text=True).strip()
if actual!=REF: raise SystemExit(f'Checkpoint differs: {actual}. Expected {REF}. No silent substitution.')
files=subprocess.check_output(['git','-C',str(a.repo),'ls-files','-z']).decode().strip('\x00').split('\x00'); records=[]; unique={}; groups=collections.Counter();embedded={}; missing=[]
orig='trunk/OriginDressAssets/Dress/';art='trunk/Assets/Resources/Art/Dress/';config='trunk/StreamingAssets/Config/Server/gameItemData.xml';bg='trunk/Assets/Resources/Art/UI/Texture/DressBackground/4_100_1_i5.png'
for name in files:
    f=a.repo/name
    if not f.is_file(): missing.append(name);continue
    data=f.read_bytes(); sha=hashlib.sha256(data).hexdigest(); groups[f.suffix.lower()]+=1
    records.append({'path':name,'bytes':len(data),'sha256':sha,'duplicate_of':unique.get(sha)})
    unique.setdefault(sha,name)
    if (name.startswith(orig) or name.startswith(art) or name==bg) and name.endswith('.png'):
        embedded[name]='data:image/png;base64,'+base64.b64encode(data).decode()
    elif name==config: embedded[name]=data.decode('utf-8-sig')
manifest={'source':URL,'commit':actual,'status':'private research; no redistribution rights asserted','tracked_files':len(files),'read_files':len(records),'missing':missing,'unique_sha256':len(unique),'total_bytes':sum(r['bytes'] for r in records),'extensions':dict(groups),'files':records}
(a.out/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
html=a.viewer.read_text(encoding='utf-8')
if '/* EMBED_START */{}/* EMBED_END */' not in html: raise SystemExit('Viewer embedding marker absent')
html=html.replace('/* EMBED_START */{}/* EMBED_END */','/* EMBED_START */'+json.dumps(embedded,ensure_ascii=False).replace('</','<\\/')+'/* EMBED_END */');(a.out/'Nikki_Native_R2_Offline.html').write_text(html,encoding='utf-8');print('Recovered:',len(records),'files,',len(unique),'unique,',manifest['total_bytes'],'bytes. Embedded:',len(embedded))
if a.extract_bundles:
    try: import UnityPy
    except ImportError: raise SystemExit('Install UnityPy in an authorized network-enabled environment; extraction not performed.')
    dest=a.out/'extracted';dest.mkdir(exist_ok=True); report=[]
    for name in files:
        if not name.endswith('.assetbundle'):continue
        bundle=a.repo/name; row={'bundle':name,'textures':[],'errors':[]}
        try:
            env=UnityPy.load(str(bundle)); folder=dest/bundle.stem;folder.mkdir(exist_ok=True)
            for obj in env.objects:
                if obj.type.name!='Texture2D': continue
                try:
                    tex=obj.read(); image=tex.image; safe=''.join(c if c.isalnum() or c in '_-' else '_' for c in tex.m_Name); output=folder/f'{obj.path_id}_{safe}.png';image.save(output);row['textures'].append({'name':tex.m_Name,'path':str(output.relative_to(a.out)),'width':image.width,'height':image.height,'path_id':obj.path_id})
                except Exception as e: row['errors'].append(str(e))
        except Exception as e:row['errors'].append(str(e))
        report.append(row)
    (a.out/'bundle_extraction_report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8');print('Bundles inspected:',len(report),'Textures:',sum(len(r['textures']) for r in report),'Bundles with errors:',sum(bool(r['errors']) for r in report))
