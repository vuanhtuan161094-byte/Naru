#!/usr/bin/env python3
"""Economy only: preserve R10 scoring stars and every original artwork/anchor."""
import argparse,json,pathlib,hashlib,collections,copy,math,base64,io,re
from PIL import Image
P=pathlib.Path;p=argparse.ArgumentParser();p.add_argument('--baseline',type=P,required=True);p.add_argument('--out',type=P,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
sha=lambda x:hashlib.sha256(x).hexdigest();raw=a.baseline.read_bytes();assert sha(raw)=='a4e380c33418dcd22c8b5b0aca3ab5cdcba191427c0963b51bbd22eca75627a6'
s=raw.decode();start=s.index('const D=')+8;end=s.index(';if(!D)',start);d=json.loads(s[start:end]);old=copy.deepcopy(d['r9']['items']);items=d['r9']['items'];assert len(items)==455;by={i['id']:i for i in items};starter={'N'+str(n) for n in [10001,10003,10021,10027,10017,10018,10067,10075,10131,10083,10085,10048,10044,10037]}
# Review existing authored visual profiles and actual source images (dimensions/layers/palette). Rarity is a collection/economy tier, NOT the immutable R10 score star.
metrics={};slots=collections.defaultdict(list)
for i in items:
 im=Image.open(io.BytesIO(base64.b64decode(d['assets'][i['layers'][0]].split(',',1)[1]))).convert('RGBA');im.thumbnail((160,200));px=[v[:3] for v in im.getdata() if v[3]>160];palette=len(set(tuple(x//32 for x in v) for v in px));detail=(len(i['layers'])-1)*1.8+math.log1p(palette)*.5+sum(abs(x) for x in i['style10']['axes'])*.12+(0.4 if 'party' in i['style10']['tags'] or 'traditional' in i['style10']['tags'] else 0)
 metrics[i['id']]={'palette_bins':palette,'visible_sample_pixels':len(px),'detail_index':round(detail,3)};slots[i['slot']].append(i)
for slot,ls in slots.items():
 ranked=sorted(ls,key=lambda i:(metrics[i['id']]['detail_index'],i['id']));n=len(ranked)
 for j,i in enumerate(ranked):
  q=(j+.5)/n;t=1 if q<.22 else 2 if q<.53 else 3 if q<.78 else 4 if q<.94 else 5
  if not i['id'].startswith('W'):t=max(1,min(5,i['rarity']+(1 if i['method']=='craft' else 0)))
  if i['id'] in starter:t=1
  i['economy15']={'tier':t,'unlock':0,'collection':'','source':i['method'],'provenance':'Atelier R15 authored collection tier; R10 score rarity retained'}
# 12 thematic families, split into manageable capsule collections, each item assigned exactly once.
families=[('heritage','Di sản phương Đông',{'traditional','festival'}),('night','Dạ tiệc ánh sao',{'party','fantasy'}),('office','Thanh lịch công sở',{'office'}),('school','Tuổi học trò',{'school'}),('sport','Nhịp sống năng động',{'sport'}),('winter','Bản tình ca mùa đông',{'winter'}),('summer','Ngày hè rực rỡ',{'summer'}),('retro','Dấu ấn hoài cổ',{'retro'}),('garden','Vườn hoa ngọt ngào',{'garden','cute'}),('street','Sắc phố',{'street'}),('formal','Quý cô trang trọng',{'formal'}),('daily','Trà chiều và đời thường',{'tea','casual'})]
groups=collections.defaultdict(list)
for i in items:
 tags=set(i['style10']['tags']);fam=next((k for k,n,ts in families if tags&ts),'daily');groups[fam].append(i)
sets=[]
for k,n,_ in families:
 group=groups[k];num=max(1,math.ceil(len(group)/18));buckets=[[] for _ in range(num)]
 for j,i in enumerate(sorted(group,key=lambda i:(i['slot'],i['style10']['color'],i['id']))):buckets[j%num].append(i)
 for j,b in enumerate(buckets):
  if not b:continue
  cid=f'{k}-{j+1:02}';name=n+(f' · {j+1:02}' if num>1 else '')
  for i in b:i['economy15']['collection']=cid
  N=len(b);thresholds=sorted(set([math.ceil(N*.25),math.ceil(N*.5),N]));rewards=[{'count':c,'gold':60 if c<N*.5 else 140 if c<N else 350,'cloth':1 if c<N*.5 else 2 if c<N else 4,'dye':2 if c==N else 0} for c in thresholds]
  sets.append({'id':cid,'name':name,'items':[i['id'] for i in b],'milestones':rewards})
# Every legacy/pilot method preserved; expanded W wardrobe gets finite deterministic stage drops and new non-consuming pattern recipes.
# Spread reward items over all 18 stages. Keep original base items purchasable to preserve previous benchmark route.
ws=sorted([i for i in items if i['id'].startswith('W')],key=lambda i:(i['economy15']['tier'],i['slot'],i['id']))
shopPrices=[180,320,520,800,1250];stagePools={str(i):[] for i in range(1,19)};craft=list(d['r9']['craft']);newCraft=0;rewardCount=0
for j,i in enumerate(ws):
 e=i['economy15'];tier=e['tier'];band=j%5
 if band==0:
  stage=1+rewardCount%18;rewardCount+=1;i['method']='stage';e.update(source='stage',stage=stage,unlock=stage-1);stagePools[str(stage)].append(i['id']);i['price']=0
 elif band==1:
  refs=[x for x in items if x['id'].startswith('N') and x['slot']==i['slot'] and x['method']=='shop'];base=min(refs,key=lambda x:(sum(abs(a-b) for a,b in zip(i['style10']['axes'],x['style10']['axes']))-2*bool(set(i['style10']['tags'])&set(x['style10']['tags'])),x['price'],x['id'])) if refs else None
  if base:
   i.update(method='craft',base=base['id'],cloth=tier+1,price=[120,180,260,360,500][tier-1]);e.update(source='craft',unlock=0 if tier<=2 else 6 if tier<=4 else 12);craft.append(i['id']);newCraft+=1
  else:i['price']=shopPrices[tier-1];e.update(unlock=0 if tier<=2 else 6 if tier<=4 else 12)
 else:i['price']=shopPrices[tier-1];e.update(unlock=0 if tier<=2 else 6 if tier<=4 else 12)
for i in items:
 e=i['economy15'];t=e['tier']
 if not i['id'].startswith('W'):
  if i['method']=='shop':i['price']=shopPrices[t-1] if i['id'] not in starter else 180
  elif i['method']=='craft':i['price']=160
  elif i['method']=='dye':i['price']=90
 e['source']=i['method'];e['price']=i['price'];e['evolution_gold']=[90+50*t,150+70*t,230+90*t];e['evolution_cloth']=[1,2,3] if t<=3 else [2,3,4]
# Freeze native asset and R10 score fields; allow only economy fields to change.
for before,after in zip(old,items):
 for k,v in before.items():
  if k not in {'method','price','cloth','base'}:assert after[k]==v,(before['id'],k)
assert sum(len(x['items']) for x in sets)==455 and len({i for x in sets for i in x['items']})==455
assert all(by[i['base']]['method']=='shop' for i in items if i['method'] in ('craft','dye'))
d['r9']['craft']=craft;d['r9']['economy15']={'version':1,'sets':sets,'stagePools':stagePools,'tierNames':['Phổ thông','Chọn lọc','Quý hiếm','Cao cấp','Danh phẩm'],'sourceNames':{'shop':'Boutique','craft':'Chế tạo','dye':'Nhuộm màu','stage':'Thưởng ải'}}
t=s[:start]+'/*DATA*/null'+s[end:];here=P(__file__).parent
# Script injection stays inside existing Atelier closure and does not modify engine or Legacy.
def rep(o,n):
 global t
 assert t.count(o)==1,(o[:130],t.count(o));t=t.replace(o,n,1)
rep('function tile(i,mode){', 'function tileOld15(i,mode){')
rep('function fresh(){', (here/'economy.js').read_text()+'\nfunction fresh(){')
rep('function valid(s){return s&&s.v===1','function valid(s){return validEconomy15(s)&&s&&s.v===1')
rep('function migrate(s){if(!s.r10)', 'function migrate(s){if(!s.r15)s.r15={claims:{},repeatClears:0};if(!s.r10)')
rep('FASHION JOURNEY / R14B.2','FASHION JOURNEY / R15')
rep('Nikki_Atelier_R14B2_Save.json','Nikki_Atelier_R15_Save.json')
rep("if(['wardrobe','shop','collection'].includes(view)){", "if(view==='collection')return h+collectionPanel15();if(['wardrobe','shop'].includes(view)){")
rep("if(view==='shop')arr.sort((a,b)=>Number(!!S.owned[a.id])-Number(!!S.owned[b.id]));", "if(view==='shop'){arr=arr.filter(i=>shopTier15===0||i.economy15.tier===shopTier15);arr.sort((a,b)=>Number(!!S.owned[a.id])-Number(!!S.owned[b.id])+0||Number(!available15(a))-Number(!available15(b))||a.price-b.price||a.id.localeCompare(b.id));}")
rep("h+='<div class=\"r9filters\">'+[-1,0,1,2,3,4,5,6,7,8,9,10]", "if(view==='shop')h+=shopFilters15();h+='<div class=\"r9filters\">'+[-1,0,1,2,3,4,5,6,7,8,9,10]")
rep("if(view==='studio'){let i=by.get(selected);", "if(view==='studio')return h+studioPanel15();if(false){let i=by.get(selected);")
rep("+btn(ok?'Phối đồ':'Khóa','mission',m.id,'',!ok)", "+'<small class=\"e15stage\">'+stageLabel15(m.id)+'</small>'+btn(ok?'Phối đồ':'Khóa','mission',m.id,'',!ok)")
rep("function go(v){stopBattle11();view=v;category=-1;page=0;query='';render9()}","function go(v){stopBattle11();view=v;category=-1;page=0;query='';setChoice15=null;shopTier15=0;studioTab15='craft';studioPage15=0;render9()}")
rep("case'buy':if(i&&i.method==='shop'", "case'collection15':setChoice15=id||null;page=0;render9();break;case'claim15':claim15(id);break;case'source15':source15(i);break;case'tier15':shopTier15=+id;page=0;render9();break;case'studio15':studioTab15=id;studioPage15=0;render9();break;case'studioPage15':studioPage15+=+id;render9();break;case'buy':if(i&&available15(i)&&i.method==='shop'")
rep("S.gold>=160){S.cloth-=i.cloth;S.gold-=160;", "available15(i)&&S.gold>=i.price){S.cloth-=i.cloth;S.gold-=i.price;")
rep("S.gold>=90){S.dye--;S.gold-=90;", "available15(i)&&S.gold>=i.price){S.dye--;S.gold-=i.price;")
rep("let level=S.up[id]||0,cost=200+100*level;if(i&&S.owned[id]&&level<3&&S.gold>=cost&&S.cloth>=2){S.gold-=cost;S.cloth-=2;", "let level=S.up[id]||0,cost=i?.economy15.evolution_gold[level],cloth=i?.economy15.evolution_cloth[level];if(i&&S.owned[id]&&level<3&&S.gold>=cost&&S.cloth>=cloth){S.gold-=cost;S.cloth-=cloth;")
rep("if(passed){S.r10.cleared[mission.id]=true;S.gold+=first?mission.gold:35;S.cloth+=first?mission.cloth:0;S.dye+=first?mission.dye:0;if(first)S.clears++}last10={...r,", "let loot15=passed?grantStage15(mission,first):null;if(passed){S.r10.cleared[mission.id]=true;if(first)S.clears++}last10={...r,loot15,")
# Change only reward rendering inside the battle presentation.
lo=t.index("<div class=\"r11reward\">'+(r.passed?");hi=t.index("+'</div></div></section>'",lo);t=t[:lo]+"<div class=\"r11reward\">'+rewardHTML15(r)"+t[hi:]
rep('window.NikkiR9={snapshot:', 'window.NikkiR15={economy:()=>clone9(ECO15),progress:()=>clone9(ECO15.sets.map(c=>({id:c.id,owned:count15(c),claimed:S.r15.claims[c.id]||0}))),validate:validEconomy15};window.NikkiR9={snapshot:')
# CSS appended before final existing style close.
idx=t.rfind('</style>');assert idx>=0;t=t[:idx]+(here/'economy.css').read_text()+t[idx:]
payload=json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('</','<\\/');out=a.out/'Nikki_R15_PRIVATE.html';out.write_text(t.replace('/*DATA*/null',payload,1),encoding='utf-8')
# Independent metadata export for review; does not contain art.
manifest=[{'id':i['id'],'slot':i['slot'],'score_stars':i['rarity'],'economy':i['economy15'],'base':i.get('base'),'cloth':i.get('cloth'),'visual_review':metrics[i['id']]} for i in items]
report={'baseline_sha256':sha(raw),'items':len(items),'collections':len(sets),'families':sum(bool(groups[k]) for k,_,_ in families),'tiers':dict(collections.Counter(str(i['economy15']['tier']) for i in items)),'sources':dict(collections.Counter(i['method'] for i in items)),'new_craft':newCraft,'stage_drops':rewardCount,'shop_price_range':[min(i['price'] for i in items if i['method']=='shop'),max(i['price'] for i in items if i['method']=='shop')],'assets_unchanged':True,'scoring_fields_unchanged':True,'html_sha256':sha(out.read_bytes()),'html_bytes':out.stat().st_size}
(a.out/'economy-registry.json').write_text(json.dumps({'items':manifest,'collections':sets,'stagePools':stagePools},ensure_ascii=False,indent=2));(a.out/'build-receipt.json').write_text(json.dumps(report,ensure_ascii=False,indent=2));print(report)
