"""Deterministic acquisition model; starts at the tested stage-18 progression, no evolution budget."""
import json, pathlib as P, sys, math, collections
out=P.Path(sys.argv[1]);s=(out/'Nikki_R15_PRIVATE.html').read_text();d=json.loads(s[s.index('const D=')+8:s.index(';if(!D)')]);items={i['id']:i for i in d['r9']['items']};e=d['r9']['economy15'];bench=json.loads(P.Path(sys.argv[2]).read_text());runtime=json.loads((out/'runtime-receipt.json').read_text());owned={'N'+str(n) for n in [10001,10003,10021,10027,10017,10018,10067,10075,10131,10083,10085,10048,10044,10037]};owned.update(i for st in bench['stages'] for i in st['purchases']);owned.update(st['loot'] for st in runtime['stages']);gold=runtime['stages'][-1]['gold'];cloth=7+sum(2+(i-1)%3//2 for i in range(1,19));dye=3+6;replays=0;claims=set();spending=collections.Counter();income=collections.Counter();start_owned=len(owned)
# Verify first-clear cloth values against source, not a fabricated drop probability.
import re
assert 'cloth:2+(i%3===2?1:0)' in s and 'dye:i%3===2?1:0' in s
assert cloth==49 and dye==9

def claim():
 global gold,cloth,dye
 for c in e['sets']:
  for j,m in enumerate(c['milestones']):
   key=(c['id'],j)
   if key not in claims and len(owned.intersection(c['items']))>=m['count']:
    claims.add(key);gold+=m['gold'];cloth+=m['cloth'];dye+=m['dye'];income['collection_gold']+=m['gold']
def replay(id):
 global gold,cloth,dye,replays
 replays+=1;g=100+id*10;gold+=g;income['replay_gold']+=g;cloth+=1;dye+=int(replays%3==0);drop=next((v for v in e['stagePools'][str(id)] if v not in owned),None)
 if drop:owned.add(drop)
 claim()
# Secure all finite stage rewards. Stage 18 is then the highest-repeat-gold source.
for stage,pool in e['stagePools'].items():
 while any(i not in owned for i in pool):replay(int(stage))
finite_replays=replays
# Shop items precede recipes; every prerequisite is a non-consumable shop pattern.
for method in ['shop','craft','dye']:
 for i in sorted(items.values(),key=lambda x:(x['price'],x['id'])):
  if i['method']!=method or i['id'] in owned:continue
  if method in ('craft','dye'):assert i['base'] in owned
  cost=i['price'];need=i.get('cloth',0) if method=='craft' else 0;dy=int(method=='dye')
  while gold<cost or cloth<need or dye<dy:replay(18)
  gold-=cost;cloth-=need;dye-=dy;owned.add(i['id']);spending[method]+=cost;claim()
  assert gold>=0 and cloth>=0 and dye>=0 and replays<5000
assert len(owned)==455 and len(claims)==sum(len(x['milestones']) for x in e['sets'])
receipt={'mode':'deterministic modeled acquisition after verified 18-stage run; not full UI playthrough','owned_after_first_clears':start_owned,'all_items':len(owned),'all_sets':len(e['sets']),'all_milestones':len(claims),'replays_for_remaining_stage_rewards':finite_replays,'extra_replays_for_funding':replays-finite_replays,'total_replays':replays,'spending_after_stage18':dict(spending),'income_after_stage18':dict(income),'remaining_gold':gold,'remaining_cloth':cloth,'remaining_dye':dye,'assumptions':'Every replay succeeds with verified R10 benchmark outfit; always claim eligible milestones; shop before craft and dye; no evolution spending. No external assets.'};(out/'progression-simulation.json').write_text(json.dumps(receipt,indent=2));print(receipt)
