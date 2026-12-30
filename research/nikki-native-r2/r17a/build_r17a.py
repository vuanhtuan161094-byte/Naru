import argparse,pathlib as P,json,hashlib
p=argparse.ArgumentParser();p.add_argument('--baseline',type=P.Path,required=True);p.add_argument('--out',type=P.Path,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
raw=a.baseline.read_bytes();sha=lambda b:hashlib.sha256(b).hexdigest();assert sha(raw)=='9b45da4cb651a00df1e3a17c005a2fb6e742bb05607b86cc0ddcaa767ea88b4c'
s=raw.decode();x=s.index('const D=')+8;y=s.index(';if(!D)',x);data=s[x:y];d=json.loads(data);assert len(d['r9']['items'])==455;t=s[:x]+'/*DATA*/null'+s[y:];here=P.Path(__file__).parent
# Avoid altering any scoring, action handlers, economy or save methods.
def rep(old,new):
 global t
 assert t.count(old)==1,(old[:100],t.count(old));t=t.replace(old,new,1)
def span(start,end,new):
 global t
 i=t.index(start);j=t.index(end,i);t=t[:i]+new+t[j:]
rep("let view='wardrobe',category=", "let view='home',category=")
span('function header9(){','function panel9(){',(here/'presentation.js').read_text()+'\nfunction header9(){return r17Header()}\nfunction nav9(){return r17Nav()}\n')
rep('function panel9(){let title=',"function panel9(){if(view==='home')return r17Home();let title=")
rep('<input class="r9search" placeholder="Tìm trang phục..." value="\'+E(query)+\'">', "'+r17SortBar()+'")
rep('let n=Math.max(1,Math.ceil(arr.length/18));','arr=r17SortItems(arr);let n=Math.max(1,Math.ceil(arr.length/18));')
rep("app.classList.toggle('r11mode',view==='result'&&!!last10);", "app.classList.toggle('r11mode',view==='result'&&!!last10);app.dataset.r17view=view;")
span("app.innerHTML=header9()+'<div class=\"r9body\">'+nav9()+", "compose9();let f=", "app.innerHTML=header9()+'<div class=\"r9body\">'+nav9()+r17Stage()+'<section class=\"r9panel\">'+panel9()+'</section></div><div class=\"r9status\">'+E(message)+'</div>';r17Bind();")
rep("function go(v){stopBattle11();if(v==='activities')mission=null;view=v;", "function go(v){stopBattle11();if(v==='activities')mission=null;view=v;r17sort='default';r17stock='all';")
# Keep home free-dressing semantics explicit, without altering the existing mission action route.
rep("case'nav':go(id);break;", "case'nav':if(view==='home'&&id==='wardrobe')mission=null;go(id);break;")
# Search remains the same change-handler, with an accessible label. Style and layout only elsewhere.
i=t.rfind('</style>');t=t[:i]+(here/'presentation.css').read_text()+t[i:]
out=a.out/'Nikki_R17A_PRIVATE.html';out.write_text(t.replace('/*DATA*/null',data,1));z=out.read_text();assert z[z.index('const D=')+8:z.index(';if(!D)')]==data
# Confirm selected behavioral functions have identical source spans.
checks={}
for start,end in [('function fresh(){','let view='),('function grant16(','let tab16='),('function breakdown(','function composeAvatar11('),('function composeAvatar11(','function compose9('),('function claim15(','function collectionPanel15('),('function buildOpponent11(','function go('),('function revealResult(','function buildOpponent11(')]:
 orig=s[s.index(start):s.index(end,s.index(start))];new=z[z.index(start):z.index(end,z.index(start))];checks[start]=orig==new;assert checks[start],start
receipt={'baseline_sha256':sha(raw),'html_sha256':sha(out.read_bytes()),'html_bytes':out.stat().st_size,'items':455,'data_byte_identical':True,'function_identity':checks,'views':['home','wardrobe','story','shop','studio','collection','activities','save','result'],'scope':'Atelier presentation only; Legacy unchanged; UI-only sorting/filtering'};(a.out/'build-receipt.json').write_text(json.dumps(receipt,indent=2));print(receipt)
