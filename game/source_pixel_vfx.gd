extends Node2D
## Authored source layers; presentation only.
const ROOT="res://assets/production/pixel_vfx/"
const IDS=["NIN-002-S5","NIN-002-S6","NIN-112-S5","NIN-112-S7","NIN-127-S1","NIN-127-S3","NIN-004-S5","NIN-042-S5"]
const RAIKIRI="NIN-004-S5"
const KIRIN="NIN-042-S5"
const CLIPS=["chidori-charge","chidori-fork","chidori-flash","contact-spark","raikiri-charge","raikiri-edge","raikiri-arc","raikiri-flash","kirin-cloud","kirin-channel","kirin-slam","kirin-thunder"]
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
	if str(doc.get("profile",""))!="naru-lightning-rebuild-v3":return false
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

# Studio source atlases and event-bound choreography only. No polygon VFX.
func hand_point(a:Dictionary,foot:Vector2,d:Vector2)->Vector2:
	var h:float=float(actor_geometry.get(int(a.uid),{}).get("height",80.0))
	return foot+Vector2((-1.0 if d.x<0.0 else 1.0)*h*0.27,-h*0.49)

func ratio(a:Dictionary)->float:
	return clampf(float(actor_geometry.get(int(a.uid),{}).get("height",80.0))/82.0,0.75,2.0)

func clip_index(key:String,p:float)->int:
	return clampi(floori(clampf(p,0.0,1.0)*int(meta[key].frames)),0,int(meta[key].frames)-1)

func timed(key:String,age:float)->int:
	return int(meta[key].contact)+floori(age*float(meta[key].fps))

func contact_body(world_point:Vector2)->Vector2:
	var nearest:float=1.5
	var h:float=70.0
	for raw in live_sim.actors:
		var a:Dictionary=raw
		var distance:float=Vector2(a.pos).distance_to(world_point)
		if distance<nearest:
			nearest=distance
			h=float(actor_geometry.get(int(a.uid),{}).get("height",70.0))
	return Vector2(projection.call(world_point))-Vector2(0,h*0.50)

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

func charge_chidori(a:Dictionary,foot:Vector2,d:Vector2,p:float,now:float)->void:
	var hand:Vector2=hand_point(a,foot,d)
	var s:float=ratio(a)
	var gain:float=smoothstep(0.07,0.52,p)
	var n:int=2+posmod(floori(now*1.4),7)
	# Charged fingers: a dense central core and two asymmetric fork channels.
	# Three individually animated source cels, not an enlarged circular orb.
	cel("chidori-charge",clip_index("chidori-charge",p),hand,1.14*s,0.83,0.0,d.x<0.0)
	cel("chidori-fork",n,hand,(0.48+0.70*gain)*s,0.94*gain,-0.72 if d.x>=0 else 0.72,d.x<0)
	cel("chidori-fork",2+posmod(n+3,7),hand,(0.35+0.60*gain)*s,0.73*gain,1.45 if d.x>=0 else -1.45,d.x<0)

func charge_raikiri(a:Dictionary,foot:Vector2,d:Vector2,p:float,now:float)->void:
	var hand:Vector2=hand_point(a,foot,d)
	var s:float=ratio(a)
	var gain:float=smoothstep(0.20,0.72,p)
	# Tight energy at the hand, directional electric channels instead of
	# Chidori's radially splayed silhouette.
	cel("raikiri-charge",clip_index("raikiri-charge",p),hand,0.96*s,0.87,0.0,d.x<0)
	var n:int=2+posmod(floori(now*1.5),6)
	cel("raikiri-arc",n,hand,1.12*s,0.96*gain,d.angle())
	cel("raikiri-arc",2+posmod(n+2,6),hand,0.74*s,0.75*gain,d.angle()+0.30)

func charge_kirin(aim:Vector2,p:float)->void:
	var s:float=clampf((aim.y-10.0)/230.0,0.55,1.65)
	# Wide boiling cloud and pre-contact leader, both from Studio. No bolt hit
	# or ground explosion occurs in this phase. Dragon master remains HOLD.
	cel("kirin-cloud",clip_index("kirin-cloud",p),aim-Vector2(0,32)*s,s*1.55,0.92)
	var leader:float=smoothstep(0.45,1.0,p)
	if leader>0.0:cel("kirin-channel",clampi(8+roundi(leader*13.0),8,21),aim,s,0.68*leader)

func release_visual(ev:Dictionary,now:float)->void:
	var id:String=str(ev.skill_id)
	if id==KIRIN or not id in IDS:return
	var age:float=(now-float(ev.tick))*0.05
	if age<0.0 or age>=0.30:return
	var target:Vector2=contact_body(Vector2(ev.point))
	var start:Vector2=Vector2(projection.call(Vector2(ev.foot)))-Vector2(0,34)
	var v:Vector2=target-start
	if v.length_squared()<0.01:return
	var d:Vector2=v.normalized()
	var opacity:float=1.0-smoothstep(0.13,0.30,age)
	if id==RAIKIRI:
		# One source lance, aligned from the real release toward the target.
		var span:float=minf(v.length(),245.0)
		var origin:Vector2=target-d*span
		cel("raikiri-edge",timed("raikiri-edge",age),origin,clampf(span/118.0,0.42,2.08),opacity,v.angle())
		cel("raikiri-arc",2+floori(age*30.0),target,clampf(span/72.0,0.82,2.2),0.83*opacity,v.angle())
	else:
		# Compact jagged electrical surge. The tip ends at the real target.
		var span:float=minf(v.length(),125.0)
		cel("chidori-fork",2+floori(age*30.0),target,clampf(span/65.0,0.65,1.9),opacity,v.angle())
	observed(id,"release")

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
			if id==KIRIN:charge_kirin(aim,p)
			elif id==RAIKIRI:charge_raikiri(a,foot,d,p,now)
			else:charge_chidori(a,foot,d,p,now)
			observed(id,"charge")
	if projectiles_on:
		for raw in live_sim.projectiles:
			var q:Dictionary=raw
			var id:String=str(q.skill.skill_id)
			if not id in IDS or id==KIRIN:continue
			var a:Dictionary=live_sim.actor_by_uid(int(q.source))
			if a.is_empty():continue
			var point:Vector2=projection.call(Vector2(q.get("pos",a.pos)))-Vector2(0,16)
			var name:String="raikiri-arc" if id==RAIKIRI else "chidori-fork"
			cel(name,2+posmod(floori(now*1.5),7),point,0.85,0.93)
			observed(id,"travel")
	if not casts:return
	for raw in live_sim.animation_events:
		var ev:Dictionary=raw
		if str(ev.phase)=="release":release_visual(ev,now)
	var contacts:Array=[]
	for raw in live_sim.art_events:
		var ev:Dictionary=raw
		var age:float=(now-float(ev.tick))*0.05
		if age>=0.0 and age<0.85 and str(ev.kind)=="contact" and str(ev.skill) in IDS:contacts.append(ev)
	var drawn:Dictionary={}
	var strikes:Array[Dictionary]=[]
	for raw in live_sim.art_events:
		var ev:Dictionary=raw
		var id:String=str(ev.skill)
		if not id in IDS:continue
		var age:float=(now-float(ev.tick))*0.05
		if age<0.0 or age>=0.85:continue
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
		var body:Vector2=contact_body(Vector2(ev.pos))
		var d:Vector2=direction_at(ev)
		if id==KIRIN:
			var near_strike:bool=false
			for previous in strikes:
				if absi(int(previous.tick)-int(ev.tick))<=4 and Vector2(previous.pos).distance_to(foot)<160.0:
					near_strike=true
					break
			if not near_strike:
				strikes.append({"tick":int(ev.tick),"pos":foot})
				var s:float=clampf((foot.y-10.0)/230.0,0.55,1.65)
				# A single electric channel and layered ground discharge, rubble,
				# residual arcs. Ground effects begin only on confirmed contact.
				cel("kirin-slam",timed("kirin-slam",age),foot,1.25,0.90*(1.0-smoothstep(0.50,0.85,age)))
				cel("kirin-thunder",timed("kirin-thunder",age),foot,1.15,0.82*(1.0-smoothstep(0.28,0.73,age)))
				cel("kirin-channel",timed("kirin-channel",age),foot,s,1.0-smoothstep(0.40,0.75,age))
			cel("contact-spark",floori(age*30.0),body,1.0,1.0-smoothstep(0.10,0.30,age))
		elif id==RAIKIRI:
			cel("raikiri-flash",timed("raikiri-flash",age),body,1.62,0.96*(1.0-smoothstep(0.28,0.70,age)),d.angle())
			cel("raikiri-arc",timed("raikiri-arc",age),body,1.44,0.94*(1.0-smoothstep(0.22,0.62,age)),d.angle())
		else:
			cel("chidori-flash",timed("chidori-flash",age),body,1.25,0.95*(1.0-smoothstep(0.18,0.52,age)),d.angle())
			cel("chidori-fork",timed("chidori-fork",age),body,1.34,0.95*(1.0-smoothstep(0.20,0.60,age)),d.angle())
			cel("contact-spark",floori(age*30.0),body,0.85,0.90*(1.0-smoothstep(0.08,0.25,age)),d.angle())
		observed(id,"contact")
