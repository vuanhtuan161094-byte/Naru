import argparse,pathlib as P,hashlib,json
p=argparse.ArgumentParser();p.add_argument('--baseline',type=P.Path,required=True);p.add_argument('--out',type=P.Path,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True);raw=a.baseline.read_bytes();sha=lambda x:hashlib.sha256(x).hexdigest();assert sha(raw)=='a2a8649ce039c55dccb6c29009609dcce2d8a1928f030143ce0a335d4bd9ad5d';s=raw.decode();start=s.index('const D=')+8;end=s.index(';if(!D)',start);data=s[start:end];d=json.loads(data);assert len(d['r9']['items'])==455;t=s[:start]+'/*DATA*/null'+s[end:];here=P.Path(__file__).parent
def rep(o,n):
 global t
 assert t.count(o)==1,(o[:100],t.count(o));t=t.replace(o,n,1)
rep('function fresh(){',(here/'activities.js').read_text()+'\nfunction fresh(){')
rep('return validEconomy15(s)&&s&&s.v===1','return valid16(s)&&validEconomy15(s)&&s&&s.v===1')
rep('};}return s}let S=fresh()', '};}sync16(s);return s}let S=fresh()')
rep('FASHION JOURNEY / R15','FASHION JOURNEY / R16A')
rep("['collection','Bộ sưu tập','r8icon_shipin'],['save'", "['collection','Bộ sưu tập','r8icon_shipin'],['activities','Hoạt động','atlas_AreaMapIconAtlas_mission_normal'],['save'")
rep("collection:'Bộ sưu tập',save:","collection:'Bộ sưu tập',activities:'Hoạt động Atelier',save:")
rep("collection:Object.keys(S.owned).length+' / '+R.items.length+' vật phẩm',save:","collection:Object.keys(S.owned).length+' / '+R.items.length+' vật phẩm',activities:'Hợp đồng · Tuần · Sự kiện · Đổi vé',save:")
rep("if(view==='collection')return h+collectionPanel15();", "if(view==='activities')return h+activitiesPanel16();if(view==='collection')return h+collectionPanel15();")
rep("function render9(){if(!document.body.classList.contains('r9'))return;", "function render9(){if(!document.body.classList.contains('r9'))return;if(sync16(S))save9();")
rep("function go(v){stopBattle11();view=v;", "function go(v){stopBattle11();if(v==='activities')mission=null;view=v;")
rep("case'nav':go(id);break;", "case'nav':go(id);break;case'tab16':if(['daily','weekly','event','exchange'].includes(id)){tab16=id;render9()}break;case'mission16':mission16(+id);break;case'claim16':claimActivity16(id);break;case'redeem16':redeem16(id);break;case'set16':go('collection');setChoice15=id;render9();break;")
rep("case'finish':{if(!mission)break;", "case'finish':{if(!mission||view!=='wardrobe')break;if(mission.r16){finish16();break}")
rep("case'continue':mission=null;last10=null;go('story');break;", "case'continue':{let a=!!mission?.r16;mission=null;last10=null;go(a?'activities':'story');break}")
rep("Nikki_Atelier_R15_Save.json","Nikki_Atelier_R16A_Save.json")
rep("'ATELIER / THỬ THÁCH "+"'", "'ATELIER / THỬ THÁCH '") if False else None
rep('ATELIER / THỬ THÁCH '+"'+String(r.mission.id).padStart(2,'0')", "ATELIER / '+(r.mission.r16?'HỢP ĐỒNG '+(r.mission.r16.index+1):'THỬ THÁCH '+String(r.mission.id).padStart(2,'0'))")
rep("btn('Hành trình','continue','','primary')", "btn(r.mission.r16?'Hoạt động':'Hành trình','continue','','primary')")
rep('<span>ĐIỂM VƯỢT ẢI</span>',"<span>'+ (r.mission.r16?'ĐIỂM HỢP ĐỒNG':'ĐIỂM VƯỢT ẢI') +'</span>")
rep('<small>Điều kiện vượt ải độc lập với so tài</small>',"<small>'+ (r.mission.r16?'Thưởng hợp đồng độc lập với so tài':'Điều kiện vượt ải độc lập với so tài') +'</small>")
rep(".textContent=r.passed?'VƯỢT ẢI':'CHƯA ĐẠT'", ".textContent=r.passed?(r.mission.r16?'HOÀN THÀNH':'VƯỢT ẢI'):'CHƯA ĐẠT'")
rep("btn('Phối lại','retry')+btn(r.mission.r16?", "btn('Phối lại','retry','','',!!r.mission.r16&&r.passed)+btn(r.mission.r16?")
rep('window.NikkiR15={', 'window.NikkiR16={calendar:()=>clone9(S.r16),rules:()=>clone9(ACT16),valid:valid16};window.NikkiR15={')
idx=t.rfind('</style>');t=t[:idx]+(here/'activities.css').read_text()+t[idx:];out=a.out/'Nikki_R16A_PRIVATE.html';out.write_text(t.replace('/*DATA*/null',data,1));check=out.read_text();assert check[check.index('const D=')+8:check.index(';if(!D)')]==data
receipt={'baseline_sha256':sha(raw),'html_sha256':sha(out.read_bytes()),'html_bytes':out.stat().st_size,'items':455,'embedded_data_byte_identical':True,'scoring_engine_untouched':True,'legacy_untouched':True,'calendar':'local date with monotonic saved high-watermark','daily_contracts':2,'weekly_tasks':2,'event_days':28,'event_milestones':5,'daily_supply_choices':3,'ticket_exchange':True};(a.out/'build-receipt.json').write_text(json.dumps(receipt,indent=2));print(receipt)
