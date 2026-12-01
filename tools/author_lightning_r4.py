"""Naru lightning R4: original authored pixel key poses, no external image or AI sheet.
Hero cels are drawn on a 1px native grid. Ordered paths/polygon silhouettes are
art direction; animation is discrete frame-by-frame. PixelEffects supplies accents.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import math, json, hashlib
INK=(25,28,78,255); BLUE=(38,71,184,255); CYAN=(22,173,249,255); PALE=(126,237,255,255); WHITE=(242,255,255,255)
DUST=(107,156,207,160)
# Six directed hand-authored arcs around the held electrical knot, not a circle.
ARCS=[[(0,0),(-11,-9),(-15,-19),(-31,-25),(-35,-39)],[(0,0),(12,-8),(20,-7),(26,-20),(43,-27)],[(0,0),(12,7),(24,5),(32,16),(45,12)],[(0,0),(-10,12),(-23,10),(-31,25),(-42,30)],[(0,0),(-7,-12),(-3,-27),(-12,-39)],[(0,0),(8,14),(4,25),(17,38)]]
FORKS=[[(0,0),(-7,2),(-17,-8)],[(0,0),(9,4),(17,-2)],[(0,0),(-1,11),(9,18)],[(0,0),(-12,-3),(-19,5)],[(0,0),(12,-4),(19,-13)],[(0,0),(-12,5),(-16,16)]]
def path(draw,pts,wide=5):
    pts=[(round(x),round(y)) for x,y in pts]
    if len(pts)<2:return
    draw.line(pts,fill=INK,width=wide+4,joint='curve')
    draw.line(pts,fill=BLUE,width=wide+2,joint='curve')
    draw.line(pts,fill=CYAN,width=wide,joint='curve')
    draw.line(pts,fill=PALE,width=max(2,wide-2),joint='curve')
    draw.line(pts,fill=WHITE,width=1 if wide<5 else 2,joint='curve')
def poly(d,pts,fill,outline=None):
    d.polygon([(round(x),round(y)) for x,y in pts],fill=fill,outline=outline)
def map_pts(pts,x,y,s=1.0):return [(x+a*s,y+b*s) for a,b in pts]
def spark(d,x,y,r=2):
    x,y,r=round(x),round(y),max(1,round(r))
    poly(d,[(x-r*2,y),(x,y-r),(x+r*2,y),(x,y+r)],CYAN)
    d.point((x,y),fill=WHITE)
def knot(i):
    im=Image.new('RGBA',(112,112));d=ImageDraw.Draw(im);x,y=56,56
    # One 24-frame cycle with four deliberately staggered poses, a stable anchor.
    pose=i//3%8; flick=[.80,.96,.85,1.00,.89,.94,.82,.99][pose]*(.94+.03*(i%3))
    for j,a in enumerate(ARCS):
        k=(j+pose)%6
        f=flick*(.78 if k in (1,4) else 1.0)
        pp=[(x+u*f,y+v*f+(0 if h==0 else ((pose+j+h)%3-1)*2)) for h,(u,v) in enumerate(a)]
        if k==4:pp=pp[:4]
        path(d,pp,3 if k in (1,4) else 4)
        if k%2==0:
            ax,ay=pp[2];path(d,map_pts(FORKS[j],ax,ay,.68),2)
        if k%3!=1:
            ex,ey=pp[-1];spark(d,ex+(-1 if j%2 else 1)*3,ey+2,1)
    # Broken, jagged electrical knot with no round ring or orb.
    shape=[(-12,-3),(-8,-9),(-2,-5),(3,-12),(9,-7),(12,-1),(7,4),(10,8),(2,10),(-2,5),(-9,9),(-7,3)]
    poly(d,map_pts(shape,x,y,1.2),INK)
    poly(d,map_pts(shape,x,y,.92),CYAN)
    poly(d,map_pts(shape,x,y,.62),PALE)
    poly(d,map_pts([(-5,-2),(-2,-5),(2,-2),(5,-4),(4,2),(0,4),(-3,2)],x,y,1),WHITE)
    return im
# A lance-like wedge, not a sword sprite: five discrete stage silhouettes and
# offset branching trail. The point is +X, source anchor at the caster.
THRUST=[(0,0),(18,-3),(34,-10),(61,-6),(89,-13),(125,0),(91,10),(64,6),(36,11),(18,3)]
def lance(i):
    im=Image.new('RGBA',(192,112));d=ImageDraw.Draw(im);x,y=20,56
    p=i/19;grow=min(1,(i+2)/5);fade=max(0,1-max(0,i-10)/9)
    if i>=18:return im
    length=0.38+0.62*grow; width=(.70+.30*grow)*(1 if i<12 else max(.2,fade))
    start=round(max(0,i-7)*3.6)
    pts=[(x+start+u*length,y+v*width) for u,v in THRUST]
    poly(d,pts,INK)
    poly(d,[(x+start+u*length,y+v*width*.72) for u,v in THRUST],BLUE)
    poly(d,[(x+start+u*length,y+v*width*.43) for u,v in THRUST],CYAN)
    path(d,[(x+start,y),(x+start+27*length,y-2),(x+start+55*length,y+2),(x+start+89*length,y-1),(x+start+125*length,y)],4 if i<11 else 2)
    for j in range(4):
        bx=x+start+round((16+22*j)*length);by=y+(-1 if j%2 else 1)*4
        side=-1 if (j+i//3)%2==0 else 1
        e=side*(12+((i+j*4)%5)*3)*width
        path(d,[(bx,by),(bx+12*length,by+e*.5),(bx+7*length,by+e),(bx+26*length,by+e*1.3)],3)
        spark(d,bx-6-j*3,by+e,1)
    if i>=12:
        a=im.getchannel('A').point(lambda v:round(v*fade));im.putalpha(a)
    return im
# Authored downward dragon silhouette: horns, split mane, brow, eye, snout,
# open jaw, fangs. These are pixel-art contours, not a stock dragon recolor.
HEAD=[(-13,-47),(-27,-65),(-24,-45),(-39,-54),(-34,-32),(-53,-37),(-43,-19),(-59,-20),(-44,-7),(-50,9),(-31,7),(-34,24),(-22,30),(-18,16),(-12,27),(-8,43),(0,33),(8,43),(12,27),(18,16),(22,30),(34,24),(31,7),(50,9),(44,-7),(59,-20),(43,-19),(53,-37),(34,-32),(39,-54),(24,-45),(27,-65),(13,-47),(0,-51)]
MASK=[(-20,-26),(-13,-37),(0,-30),(13,-37),(20,-26),(16,-9),(26,0),(17,16),(10,19),(6,28),(0,18),(-6,28),(-10,19),(-17,16),(-26,0),(-16,-9)]
MANE=[ [(-10,-39),(-24,-44),(-29,-29),(-44,-33),(-38,-12),(-52,-15)],[(10,-39),(24,-44),(29,-29),(44,-33),(38,-12),(52,-15)],[(-21,-13),(-32,-3),(-26,11),(-41,14) ],[(21,-13),(32,-3),(26,11),(41,14)],[(0,-40),(6,-61),(-5,-76),(7,-90),(-4,-108)]]
def dragon(i):
    im=Image.new('RGBA',(224,256));d=ImageDraw.Draw(im)
    # Anchor is ground (112,230). 24 cels: emerge high, dive, contact, dissipate.
    if i>=22:return im
    t=i/23;form=min(1,(i+1)/5);fall=min(1,max(0,(i-4)/9));fade=max(0,1-max(0,i-14)/8)
    x=112+[-5,-2,2,4,0,3,-3,1][i%8];y=78+94*fall**1.42
    s=(.73+.27*form)*(1.0 if i<15 else max(.70,fade))
    # Forked energy body above the dragon, jagged but controlled and continuous.
    path(d,[(x,y-43*s),(x-12,max(5,y-61*s)),(x+8,max(5,y-79*s)),(x-9,max(5,y-101*s)),(x+4,max(5,y-125*s))],8)
    poly(d,map_pts(HEAD,x,y,s),INK)
    poly(d,map_pts(HEAD,x,y,s*.92),BLUE)
    poly(d,map_pts(HEAD,x,y,s*.80),CYAN)
    for j,a in enumerate(MANE):
        if j==4 and i<3:continue
        path(d,map_pts(a,x,y,s),4)
    poly(d,map_pts(MASK,x,y,s),INK)
    poly(d,map_pts(MASK,x,y,s*.84),PALE)
    # Eyes and brows carve the recognisable face, preserving negative space.
    for sign in (-1,1):
        poly(d,map_pts([(sign*3,-14),(sign*19,-23),(sign*15,-11),(sign*7,-8)],x,y,s),INK)
        poly(d,map_pts([(sign*5,-13),(sign*15,-18),(sign*11,-11)],x,y,s),WHITE)
        path(d,map_pts([(sign*2,-28),(sign*10,-34),(sign*17,-30)],x,y,s),3)
        poly(d,map_pts([(sign*10,8),(sign*15,11),(sign*9,22)],x,y,s),WHITE)
    poly(d,map_pts([(-13,3),(-7,12),(0,8),(7,12),(13,3),(7,25),(0,19),(-7,25)],x,y,s),INK)
    path(d,map_pts([(-18,-2),(-7,-5),(0,0),(7,-5),(18,-2)],x,y,s),4)
    # Downward discharge and forked contact pulse appear with the dive, not early.
    if i>=11:
        tip=min(230,y+64*s)
        path(d,[(x,y+22*s),(x-6,y+38*s),(x+2,tip),(112,230)],7)
        if i>=13:
            for j,sgn in enumerate((-1,1)):
                path(d,[(112,230),(112+sgn*16,221),(112+sgn*32,226),(112+sgn*(48+3*(i-13)),215)],4)
    for j in range(6):
        sx=x+(-1 if j%2 else 1)*(38+(j*7+i*3)%26)*s;sy=y-36*s+(j*11+i*5)%66*s
        spark(d,sx,sy,1+(j%2))
    if i>=15:im.putalpha(im.getchannel('A').point(lambda v:round(v*fade)))
    return im
# Contact: radial jagged pulse, branching discharge and separated after-sparks.
def impact(i):
    im=Image.new('RGBA',(160,160));d=ImageDraw.Draw(im);x,y=80,80
    if i>=20:return im
    grow=min(1,(i+2)/5);fade=max(0,1-max(0,i-7)/13)
    for j,a in enumerate(ARCS):
        k=1.05*grow*(.9+.1*((j+i)%3));pp=map_pts(a,x,y,k)
        path(d,pp,5 if i<6 else 3)
        ex,ey=pp[-1];spark(d,ex+(ex-x)*i*.026,ey+(ey-y)*i*.026,2 if i<6 else 1)
    if i<8:
        q=1.4*grow
        poly(d,map_pts([(-16,0),(-5,-5),(0,-20),(5,-5),(17,0),(5,5),(0,16),(-5,5)],x,y,q),CYAN)
        poly(d,map_pts([(-10,0),(-3,-3),(0,-12),(3,-3),(10,0),(3,3),(0,10),(-3,3)],x,y,q),WHITE)
    im.putalpha(im.getchannel('A').point(lambda v:round(v*fade)))
    return im
SPECS={'hero_knot':(knot,24,112,(56,56)),'hero_lance':(lance,20,192,(20,56)),'hero_dragon':(dragon,24,256,(112,230)),'hero_impact':(impact,22,160,(80,80))}
def build(out:Path, evidence:Path):
    out.mkdir(parents=True,exist_ok=True);evidence.mkdir(parents=True,exist_ok=True);manifest={}
    for name,(fn,n,cell,anchor) in SPECS.items():
        cols=6;rows=math.ceil(n/cols);atlas=Image.new('RGBA',(cols*cell,rows*cell));frames=[]
        for i in range(n):
            raw=fn(i);im=Image.new('RGBA',(cell,cell));im.alpha_composite(raw,(0,0));atlas.alpha_composite(im,((i%cols)*cell,(i//cols)*cell));frames.append(im)
        path_out=out/(name+'.png');atlas.save(path_out,optimize=True)
        distinct=len({hashlib.sha256(f.tobytes()).hexdigest() for f in frames});nonblank=sum(bool(f.getbbox()) for f in frames)
        assert distinct>=n-4 and nonblank>=n-2,(name,distinct,nonblank)
        manifest[name]={'source':'original authored pixel key poses R4','frames':n,'distinct':distinct,'nonblank':nonblank,'fps':30,'cell':cell,'columns':cols,'anchor':list(anchor),'peak':min(12,n-1),'preview':min(8,n-1),'contact':0,'atlas_sha256':hashlib.sha256(path_out.read_bytes()).hexdigest()}
        gifs=[]
        for im in frames:
            bg=Image.new('RGBA',im.size,(117,100,77,255));bg.alpha_composite(im);gifs.append(bg.convert('RGB').resize((cell*2,cell*2),Image.Resampling.NEAREST))
        gifs[0].save(evidence/(name+'.gif'),save_all=True,append_images=gifs[1:],duration=34,loop=0,disposal=2)
    return manifest
if __name__=='__main__':
    import sys
    o=Path(sys.argv[1]);e=Path(sys.argv[2]);m=build(o,e);(o/'hero_manifest.json').write_text(json.dumps(m,indent=2));print(json.dumps(m,indent=2))
