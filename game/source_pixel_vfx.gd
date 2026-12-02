extends Node2D
## Authored source layers; presentation only.
const ROOT="res://assets/production/pixel_vfx/"
const IDS=["NIN-002-S5","NIN-002-S6","NIN-112-S5","NIN-112-S7","NIN-127-S1","NIN-127-S3","NIN-004-S5","NIN-042-S5"]
const RAIKIRI="NIN-004-S5"
const KIRIN="NIN-042-S5"
const CLIPS=["charge","zap","hit","thrust","storm","strike","shock"]
var meta:Dictionary={}
var textures:Dictionary={}
var pack_ready:bool=false
var seen:Dictionary={}
var live_sim
var projection:Callable
var positions:Callable
var fraction:float=0.0
var casts:bool=true
var projectiles_on:bool=true
var actor_geometry:Dictionary={}
var lab_mode:bool=false

func load_pack()->bool:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if not FileAccess.file_exists(ROOT+"manifest.json"):return false
	var doc=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not doc is Dictionary or int(doc.get("schema",0))!=1 or not str(doc.get("studio","")).begins_with("TND-V2@"):return false
	meta=doc.get("clips",{})
	for key in CLIPS:
		if not meta.has(key) or not ResourceLoader.exists(ROOT+key+".png"):return false
		var tex:Texture2D=load(ROOT+key+".png") as Texture2D
		var m:Dictionary=meta[key]
		if tex==null or int(m.frames)<6 or int(m.columns)<1 or int(m.cell)<1:return false
		if tex.get_width()!=int(m.columns)*int(m.cell) or tex.get_height()<ceili(float(m.frames)/float(m.columns))*int(m.cell):return false
		textures[key]=tex
	pack_ready=true
	print("NARU_SOURCE_PIXEL_READY ",CLIPS.size())
	return true

func present(sim,project:Callable,visual:Callable,subtick:float,show_cast:bool,show_projectiles:bool,geometry:Dictionary={})->void:
	live_sim=sim
	projection=project
	positions=visual
	fraction=subtick
	casts=show_cast
	projectiles_on=show_projectiles
	actor_geometry=geometry
	queue_redraw()

func family(id:String)->String:
	if id==RAIKIRI:return "raikiri"
	if id==KIRIN:return "kirin"
	return "chidori"

func observed(id:String,phase:String)->void:
	var key:String=id+":"+phase
	if not seen.has(key):print("NARU_SOURCE_PIXEL_DRAW ",family(id)," ",phase," ",id," tick=",live_sim.ticks)
	seen[key]=true

func cel(key:String,index:int,at:Vector2,scale_value:float,alpha:float=1.0,angle:float=0.0,flip:bool=false)->void:
	if alpha<=0.01:return
	var m:Dictionary=meta[key]
	if index<0 or index>=int(m.frames):return
	var cell:int=int(m.cell)
	var cols:int=int(m.columns)
	var anchor:Vector2=Vector2(float(m.anchor[0]),float(m.anchor[1]))
	var src:=Rect2(Vector2((index%cols)*cell,floori(float(index)/float(cols))*cell),Vector2.ONE*cell)
	draw_set_transform(at.round(),angle,Vector2(-1.0 if flip else 1.0,1.0))
	draw_texture_rect_region(textures[key],Rect2(-anchor*scale_value,Vector2.ONE*cell*scale_value),src,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

# The shared Studio owns rasterization; this script owns Naru-only choreography.
# Actor clips remain on the normal game renderer and are never baked into these cels.
func hand_point(a:Dictionary,foot:Vector2,d:Vector2)->Vector2:
	var geo:Dictionary=actor_geometry.get(int(a.uid),{})
	var height:float=float(geo.get("height",80.0))
	return foot+Vector2((-1.0 if d.x<0.0 else 1.0)*height*0.26,-height*0.48)

func clip_index(key:String,progress:float)->int:
	return clampi(floori(clampf(progress,0.0,1.0)*int(meta[key].frames)),0,int(meta[key].frames)-1)

func contact_index(key:String,age:float,rate:float=30.0)->int:
	return int(meta[key].contact)+floori(age*rate)

func hand_charge(a:Dictionary,foot:Vector2,d:Vector2,p:float,heavy:bool)->void:
	var hand:Vector2=hand_point(a,foot,d)
	var sign_x:float=-1.0 if d.x<0.0 else 1.0
	var now:float=float(live_sim.ticks)+fraction
	var strength:float=smoothstep(0.04,0.55,p)
	var scale_value:float=1.06 if heavy else 0.88
	# The inward charge is subordinate to the bright forked contact arc.
	cel("charge",clip_index("charge",p),hand,0.80*scale_value,0.70,0.0,sign_x<0.0)
	var arc_i:int=2+posmod(floori(now*1.5),8)
	cel("zap",arc_i,hand,lerpf(0.35,0.72,strength)*scale_value,0.85*strength,0.0,sign_x<0.0)

func direction_at(ev:Dictionary)->Vector2:
	for j in range(live_sim.animation_events.size()-1,-1,-1):
		var e:Dictionary=live_sim.animation_events[j]
		if int(e.tick)<int(ev.tick)-3:break
		if int(e.tick)!=int(ev.tick) or str(e.phase)!="contact" or str(e.skill_id)!=str(ev.skill):continue
		if Vector2(e.point).distance_to(Vector2(ev.pos))>0.7:continue
		var foot:Vector2=Vector2(e.foot)
		var d:Vector2=projection.call(foot+Vector2(e.facing))-projection.call(foot)
		if d.length_squared()>0.01:return d.normalized()
	return Vector2.RIGHT

func _draw()->void:
	if not pack_ready or live_sim==null or not projection.is_valid():return
	var now:float=float(live_sim.ticks)+fraction
	if casts:
		for raw in live_sim.actors:
			var a:Dictionary=raw
			if float(a.hp)<=0.0 or a.pending.is_empty():continue
			var sk:Dictionary=a.pending.skill
			var id:String=str(sk.skill_id)
			if not id in IDS:continue
			var p:float=clampf(1.0-(float(a.cast_left)-fraction*0.05)/maxf(0.05,float(sk.cast_s)),0.0,1.0)
			var foot:Vector2=projection.call(positions.call(a))
			var aim:Vector2=projection.call(Vector2(a.pending.get("aim",a.pos)))
			var d:Vector2=(aim-foot).normalized()
			if d.length_squared()<0.01:d=Vector2.RIGHT
			if id==KIRIN:
				# The cloud preset stops before its source ground bolt.
				# A dragon master is HOLD; never label this source strike a finished dragon.
				var scale_value:float=clampf((aim.y-8.0)/230.0,0.60,1.25)
				cel("storm",clip_index("storm",p),aim,scale_value*1.12,0.95)
			else:
				hand_charge(a,foot,d,p,id==RAIKIRI)
			observed(id,"charge")
	if projectiles_on:
		for raw in live_sim.projectiles:
			var q:Dictionary=raw
			var id:String=str(q.skill.skill_id)
			if not id in IDS or id==KIRIN:continue
			var a:Dictionary=live_sim.actor_by_uid(int(q.source))
			if a.is_empty():continue
			var point:Vector2=projection.call(Vector2(q.get("pos",a.pos)))-Vector2(0,16)
			# Only actual simulation projectiles are rendered.
			cel("zap",2+posmod(floori(now*1.5),8),point,0.52,0.85)
			observed(id,"travel")
	if not casts:return
	# A release visual is not a confirmed hit. Direction is from the actual event.
	for raw in live_sim.animation_events:
		var ev:Dictionary=raw
		var id:String=str(ev.skill_id)
		if str(ev.phase)!="release" or not id in IDS or id==KIRIN:continue
		var age:float=(now-float(ev.tick))*0.05
		if age<0.0 or age>=0.26:continue
		var start:Vector2=projection.call(Vector2(ev.foot))-Vector2(0,30)
		var end_at:Vector2=projection.call(Vector2(ev.point))-Vector2(0,30)
		var v:Vector2=end_at-start
		if v.length_squared()<0.01:continue
		var d:Vector2=v.normalized()
		var span:float=minf(v.length(),104.0 if id==RAIKIRI else 55.0)
		var origin:Vector2=end_at-d*span
		var opacity:float=1.0-smoothstep(0.11,0.26,age)
		if id==RAIKIRI:
			cel("thrust",contact_index("thrust",age,36.0),origin,clampf(span/96.0,0.35,1.20),opacity,v.angle())
		else:
			cel("zap",2+floori(age*30.0),origin.lerp(end_at,smoothstep(0.0,0.12,age)),0.64,0.72*opacity,v.angle())
		observed(id,"release")
	var contacts:Array=[]
	for raw in live_sim.art_events:
		var ev:Dictionary=raw
		var age:float=(now-float(ev.tick))*0.05
		if age>=0.0 and age<0.75 and str(ev.kind)=="contact" and str(ev.skill) in IDS:contacts.append(ev)
	var drawn:Dictionary={}
	var strikes:Array[Dictionary]=[]
	for raw in live_sim.art_events:
		var ev:Dictionary=raw
		var id:String=str(ev.skill)
		if not id in IDS:continue
		var age:float=(now-float(ev.tick))*0.05
		if age<0.0 or age>=0.75:continue
		if str(ev.kind)!="contact":
			if str(ev.kind)!="damage" or bool(ev.get("dot",false)):continue
			var duplicate:bool=false
			for contact in contacts:
				if str(contact.skill)==id and absi(int(contact.tick)-int(ev.tick))<=2 and Vector2(contact.pos).distance_to(Vector2(ev.pos))<=0.65:
					duplicate=true
					break
			if duplicate:continue
		var key:String="%s:%d:%d:%d"%[id,int(ev.tick),roundi(float(ev.pos.x)*4),roundi(float(ev.pos.y)*4)]
		if drawn.has(key):continue
		drawn[key]=true
		var foot:Vector2=projection.call(Vector2(ev.pos))
		var body:Vector2=foot-Vector2(0,34)
		var d:Vector2=direction_at(ev)
		if id==KIRIN:
			var near_strike:bool=false
			for previous in strikes:
				if absi(int(previous.tick)-int(ev.tick))<=4 and Vector2(previous.pos).distance_to(foot)<140.0:
					near_strike=true
					break
			if not near_strike:
				strikes.append({"tick":int(ev.tick),"pos":foot})
				var s:float=clampf((foot.y-8.0)/230.0,0.60,1.22)
				cel("strike",contact_index("strike",age,30.0),foot,s,1.0-smoothstep(0.34,0.70,age))
				cel("shock",contact_index("shock",age,30.0),foot,0.78,0.82*(1.0-smoothstep(0.22,0.68,age)))
			cel("hit",floori(age*30.0),body,0.82,1.0-smoothstep(0.10,0.30,age))
		else:
			var scale_value:float=1.12 if id==RAIKIRI else 0.94
			cel("zap",contact_index("zap",age,30.0),body,scale_value,1.0-smoothstep(0.22,0.64,age),d.angle())
			cel("hit",floori(age*30.0),body,scale_value,1.0-smoothstep(0.10,0.30,age),d.angle())
		observed(id,"contact")
