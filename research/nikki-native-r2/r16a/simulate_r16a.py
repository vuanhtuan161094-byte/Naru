"""Acquisition model on R15 exact data, with R16A bounded calendar rewards.
No claims of 28/56/84-day actual play; all assumptions reported."""
import pathlib as P,json,sys,collections,subprocess
out=P.Path(sys.argv[1]);baseline=P.Path(sys.argv[2]);bench=json.loads(P.Path(sys.argv[3]).read_text());s=(baseline/'Nikki_R15_PRIVATE.html').read_text();d=json.loads(s[s.index('const D=')+8:s.index(';if(!D)')]);items={i['id']:i for i in d['r9']['items']};e=d['r9']['economy15'];runtime=json.loads((baseline/'runtime-receipt.json').read_text());ruleline=next(l for l in (P.Path(__file__).parent/'activities.js').read_text().splitlines() if l.startswith('const ACT16='));rules=json.loads(subprocess.check_output(['node','-e',ruleline+'console.log(JSON.stringify(ACT16))'],text=True));
def run(days):
 owned={'N'+str(n) for n in [10001,10003,10021,10027,10017,10018,10067,10075,10131,10083,10085,10048,10044,10037]};owned.update(i for st in bench['stages'] for i in st['purchases']);owned.update(st['loot'] for st in runtime['stages']);gold=runtime['stages'][-1]['gold'];cloth=49;dye=9;replays=0;claims=set();spending=collections.Counter();income=collections.Counter();tickets=0;redeemed=0;activity_gold=0
 def grant(m,source):
  nonlocal gold,cloth,dye,tickets,activity_gold
  g=m.get('gold',0);gold+=g;cloth+=m.get('cloth',0);dye+=m.get('dye',0);tickets+=m.get('tickets',0);income[source]+=g
  if source=='activity':activity_gold+=g
 def claim():
  for c in e['sets']:
   for j,m in enumerate(c['milestones']):
    k=c['id'],j
    if k not in claims and len(owned.intersection(c['items']))>=m['count']:claims.add(k);grant(m,'collection')
 def replay(id):
  nonlocal replays
  replays+=1;grant({'gold':100+id*10,'cloth':1,'dye':int(replays%3==0)},'replay');drop=next((v for v in e['stagePools'][str(id)] if v not in owned),None)
  if drop:owned.add(drop)
  claim()
 # Conservative: no rotating collection quest reward. Two cleared contracts per calendar day, gold supply, weekly and event milestones. Begins at cycle boundary.
 for day in range(days):
  for m in rules['daily']:grant(m,'activity')
  grant(rules['supply'][0],'activity')
  if day%7==4:grant(rules['weekly'],'activity')
  for m in rules['event']:
   if 2*(day%28)<m['points']<=2*(day%28+1):grant(m,'activity')
 # All 18 story stages are cleared. Exchange earned tickets for missing stage loot before repeat clears.
 for stage,pool in e['stagePools'].items():
  while tickets and any(x not in owned for x in pool):owned.add(next(x for x in pool if x not in owned));tickets-=1;redeemed+=1;claim()
 for stage,pool in e['stagePools'].items():
  while any(x not in owned for x in pool):replay(int(stage))
 finite=replays
 for method in ['shop','craft','dye']:
  for i in sorted(items.values(),key=lambda x:(x['price'],x['id'])):
   if i['method']!=method or i['id'] in owned:continue
   if method in ('craft','dye'):assert i['base'] in owned
   cost=i['price'];need=i.get('cloth',0) if method=='craft' else 0;dy=int(method=='dye')
   while gold<cost or cloth<need or dye<dy:replay(18)
   gold-=cost;cloth-=need;dye-=dy;owned.add(i['id']);spending[method]+=cost;claim();assert min(gold,cloth,dye)>=0 and replays<5000
 assert len(owned)==455 and len(claims)==86
 return {'days':days,'contracts':days*2,'activity_gold':activity_gold,'tickets_redeemed':redeemed,'stage_reward_replays':finite,'funding_replays':replays-finite,'total_story_replays':replays,'all_items':len(owned),'all_milestones':len(claims),'remaining_gold':gold,'remaining_cloth':cloth,'remaining_dye':dye,'income':dict(income)}
rows=[run(n) for n in [0,28,56,84]];assert rows[0]['total_story_replays']==471 and rows[0]['funding_replays']==423,rows[0]
receipt={'mode':'deterministic model, not actual long-term UI play','baseline':'R15 verified first-clear state; 455 items; 86 milestones','assumptions':['Starts after all 18 story stages, on first day of 28-day season.','Completes two daily contracts every day, chooses gold supply, claims weekly and seasonal milestones.','Does not count rotating weekly collection quest bonuses; all R15 collection milestones are claimed.','Uses tickets for missing stage loot before spending gold; existing R15 costs and repeat rewards unchanged.','Does not include evolution costs or failure/retry time.','Calendar waiting and daily contracts are distinct from story replays; not a claim of zero grind.'],'scenarios':rows};(out/'progression-simulation.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2));print(json.dumps(rows,indent=2))
