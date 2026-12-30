#!/usr/bin/env python3
import json, pathlib, hashlib, sys, re
P=pathlib.Path; root=P(__file__).parent
src=P(sys.argv[1]);out=P(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
s=src.read_text();p=s.index('const D=')+8;q=s.index(';if(!D)',p);d=json.loads(s[p:q]);old={k:v for k,v in d.items() if k!='r9'};old_hash=hashlib.sha256(json.dumps(old,sort_keys=True).encode()).hexdigest()
profiles={}
for l in (root/'profiles.txt').read_text().splitlines():
 if l.startswith('#') or not l:continue
 id,axis,tags,color=l.split('|');profiles[id]={'axes':list(map(int,axis.split(','))),'tags':tags.split(','),'color':color,'provenance':'R10 authored from artwork inspection'}
colors=['pink','blue','purple']
for n,i in enumerate(x for x in d['r9']['items'] if x['id'].startswith('V')):
 profiles[i['id']]={**profiles[i['base']], 'color':colors[n%3],'provenance':'R10 inherits garment style, updates color for R9 recolor'}
assert len(profiles)==128 and set(profiles)=={i['id'] for i in d['r9']['items']}
for i in d['r9']['items']:
 i['style10']=profiles[i['id']];i['style10']['coverage']={0:'hair',1:'upper',2:'outer',3:'upper+lower',4:'lower',5:'hosiery',6:'footwear'}.get(i['slot'],'accessory')
assert old_hash==hashlib.sha256(json.dumps({k:v for k,v in d.items() if k!='r9'},sort_keys=True).encode()).hexdigest()
# only replace R9 app, leaving legacy script and data byte-equivalent apart from R10 fields.
t=s[:p]+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+s[q:];a=t.index(';(()=>{\'use strict\';\nconst R=D.r9');b=t.index('</script></html>',a)
t=t[:a]+(root/'engine.js').read_text()+'\n'+(root/'r10.js').read_text()+t[b:];t=t.replace('</style>',(root/'r10.css').read_text()+'</style>',1)
f=out/'Nikki_R10_PRIVATE.html';f.write_text(t);(out/'build-receipt.json').write_text(json.dumps({'baseline_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'bytes':f.stat().st_size,'items':len(profiles),'legacy_data_unchanged':True,'legacy_data_sha256':old_hash},indent=2));(out/'profiles-review.json').write_text(json.dumps(profiles,ensure_ascii=False,indent=2));(out/'test-items.json').write_text(json.dumps(d['r9']['items'],ensure_ascii=False));print('R10 built',f.stat().st_size)
