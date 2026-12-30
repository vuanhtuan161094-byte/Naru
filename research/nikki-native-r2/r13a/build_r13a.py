#!/usr/bin/env python3
"""Recover native motion from private verified source; keep all R12 artwork and game rules unchanged."""
import sys,pathlib,re,yaml,json,base64,hashlib,math
P=pathlib.Path; here=P(__file__).parent;src=P(sys.argv[1]); native=P(sys.argv[2]);out=P(sys.argv[3]);out.mkdir(parents=True,exist_ok=True)
expected='efeba0263b6e1fb7271f406efecc4db8abe3e7d215ad451d5ff394ad746205c6'
assert hashlib.sha256(src.read_bytes()).hexdigest()==expected
receipt=json.loads((native/'source-receipt.json').read_text())
assert receipt['source']=='247db1578231331165f0f665706197790efb86e3'
for name,r in receipt['files'].items():assert hashlib.sha256((native/name).read_bytes()).hexdigest()==r['sha256'],name

def docs(name):
    s=(native/name).read_text(encoding='utf-8-sig')
    return {int(m.group(2)):yaml.safe_load(m.group(3)) for m in re.finditer(r'^--- !u!(\d+) &(\d+)\n([\s\S]*?)(?=^--- !u!|\Z)',s,re.M)}
atlas=next(x['MonoBehaviour']['mSprites'] for x in docs('renwu.prefab').values() if 'MonoBehaviour' in x and 'mSprites' in x['MonoBehaviour'])
rect={s['name']:[s[k] for k in ['x','y','width','height','paddingLeft','paddingTop','paddingRight','paddingBottom']] for s in atlas}
rigs={}
def v(x,keys):return [float(x[k]) for k in keys]
def scalar(x):
    try:return float(x) if math.isfinite(float(x)) else None
    except (ValueError,TypeError):return None
for mode in ['idle','walk']:
    n='eff_renwu_'+mode; d=docs(n+'.prefab'); objs={i:x['GameObject'] for i,x in d.items() if 'GameObject' in x};trs={i:x['Transform'] for i,x in d.items() if 'Transform' in x};byobj={t['m_GameObject']['fileID']:i for i,t in trs.items()}
    def path(i):
        t=trs[i];parent=t['m_Father']['fileID'];name=objs[t['m_GameObject']['fileID']]['m_Name']
        return (path(parent)+'/' if path(parent) else '')+name if parent else ''
    nodes=[]
    for i,t in trs.items():
        o=objs[t['m_GameObject']['fileID']];parent=t['m_Father']['fileID'];nodes.append({'id':i,'parent':parent,'path':path(i),'pos':v(t['m_LocalPosition'],'xy'),'rot':v(t['m_LocalRotation'],'xyzw'),'scale':v(t['m_LocalScale'],'xy'),'active':bool(o['m_IsActive'])})
    sprites=[]
    for i,x in d.items():
        m=x.get('MonoBehaviour',{});
        if 'mSpriteName' not in m:continue
        assert m['mPivot']==4 and m['mFlip']==0 and m['mSpriteName'] in rect
        sprites.append({'node':byobj[m['m_GameObject']['fileID']],'sprite':m['mSpriteName'],'size':[m['mWidth'],m['mHeight']],'depth':m['mDepth'],'id':i,'enabled':bool(m['m_Enabled'])})
    sprites.sort(key=lambda x:(x['depth'],x['id']))
    clip=docs(n+'.anim')[7400000]['AnimationClip']; tracks=[]
    for kind,keys in [('Rotation','xyzw'),('Position','xy'),('Scale','xy'),('Float',None)]:
        for c in clip['m_'+kind+'Curves']:
            if kind=='Float':assert c['attribute']=='m_IsActive'
            def val(k):return v(k,keys) if keys else [scalar(k)]
            keys_out=[[float(k['time']),val(k['value']),val(k['inSlope']),val(k['outSlope'])] for k in c['curve']['m_Curve']]
            path_name=c.get('path') or '';assert path_name in {o['path'] for o in nodes}
            tracks.append({'path':path_name,'kind':kind,'keys':keys_out})
    rigs[mode]={'nodes':nodes,'sprites':sprites,'tracks':tracks,'duration':float(clip['m_AnimationClipSettings']['m_StopTime']),'sampleRate':clip['m_SampleRate']}
roottrack=next(t for t in rigs['walk']['tracks'] if t['path']=='' and t['kind']=='Position')
assert [k[1][1] for k in roottrack['keys']]==[0,5,0,5,0]
data={'atlas':'data:image/png;base64,'+base64.b64encode((native/'renwu.png').read_bytes()).decode(),'rect':rect,'rigs':rigs,'source':receipt['source']}
old=src.read_text();s=old
# Insert code inside Atelier closure. No change to data, scoring or reward functions.
def rep(a,b):
 global s
 assert s.count(a)==1,(a[:90],s.count(a));s=s.replace(a,b,1)
rep('FASHION JOURNEY / R12','FASHION JOURNEY / R13A')
rep('function enterShow12(){','const NativeMotion13='+json.dumps(data,separators=(',',':'),ensure_ascii=False,allow_nan=False)+';\n'+(here/'motion.js').read_text()+'\nfunction enterShow12(){')
rep("showPhase12('intro');enterShow12();", "showPhase12('intro');enterShow13();")
rep("function settleShow12(){for(let e of app.querySelectorAll(\".r11figure,.r12scoreflash\"))e.getAnimations().forEach(a=>a.cancel())}","function settleShow12(){stopMotion13();for(let e of app.querySelectorAll(\".r11figure,.r12scoreflash\"))e.getAnimations().forEach(a=>a.cancel())}")
rep('function stopBattle11(){','function stopBattle11(){stopMotion13();')
rep("if(round>=0&&round<5)showPhase12('judge');","if(round>=0&&round<5){showPhase12('judge');poseShow13()}")
rep("btn('Bỏ qua hiệu ứng','skipscore')+btn('Xem lại','replaybattle')", "btn('Chuyển động gốc','motionlab')+btn('Bỏ qua hiệu ứng','skipscore')+btn('Xem lại','replaybattle')")
rep("case'skipscore':revealResult(true);break;", "case'motionlab':openMotionLab13();break;case'skipscore':revealResult(true);break;")
rep('Nikki_Atelier_R12_Save.json','Nikki_Atelier_R13A_Save.json')
rep('</style>',(here/'motion.css').read_text()+'</style>')
# Prove original model data, scoring engine, fixed NPCs and reward path retained exactly.
def seg(x,a,b):return x[x.index(a):x.index(b,x.index(a))]
for a,b in [('const D=',';if(!D)'),('const Styling10=',";(()=>{'use strict';\nconst R=D.r9"),('const opponents11=','const fmt11='),("case'finish':", "case'retry':")]:assert seg(old,a,b)==seg(s,a,b),a
f=out/'Nikki_R13A_PRIVATE.html';f.write_text(s)
report={'baseline_sha256':expected,'html_sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'bytes':f.stat().st_size,'data_exact':True,'engine_exact':True,'npc_exact':True,'reward_exact':True,'items':128,'source_recovery':receipt,'rigs':{k:{'nodes':len(r['nodes']),'sprites':len(r['sprites']),'tracks':len(r['tracks']),'keys':sum(len(t['keys']) for t in r['tracks']),'duration':r['duration'],'sampleRate':r['sampleRate']} for k,r in rigs.items()},'dress_motion':'walk root track retargeted as rigid composite; presentation sway newly authored, no limb retarget; native chibi is separate','unity_play_mode':False}
(out/'build-receipt.json').write_text(json.dumps(report,indent=2));print(json.dumps({k:v for k,v in report.items() if k!='source_recovery'},indent=2))
