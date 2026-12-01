extends Node2D
## Authored source layers; presentation only.
const ROOT="res://assets/production/pixel_vfx/"
const IDS=["NIN-002-S5","NIN-002-S6","NIN-112-S5","NIN-112-S7","NIN-127-S1","NIN-127-S3","NIN-004-S5","NIN-042-S5"]
const RAIKIRI="NIN-004-S5"
const KIRIN="NIN-042-S5"
const CLIPS=["charge","zap","shock","travel","hit","thrust","storm","strike","arcs","burst","hero_knot","hero_lance","hero_dragon","hero_impact"]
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
	if not doc is Dictionary or int(doc.get("schema",0))!=1:return false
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

# A hand-centered electric knot uses authored directional zap and body-arc frames,
# not the circular charge-up sequence (which reads as Rasengan).
func hand_point(a:Dictionary,foot:Vector2,d:Vector2)->Vector2:
	var geo:Dictionary=actor_geometry.get(int(a.uid),{})
	var height:float=float(geo.get("height",80.0))
	var sign_x:float=-1.0 if d.x<0.0 else 1.0
	return foot+Vector2(sign_x*height*0.26,-height*0.48)

func hand_charge(a:Dictionary,foot:Vector2,d:Vector2,p:float,scale_value:float,alpha:float=1.0)->void:
	var hand:Vector2=hand_point(a,foot,d)
	var sign_x:float=-1.0 if d.x<0.0 else 1.0
	var now:float=float(live_sim.ticks)+fraction
	var strength:float=smoothstep(0.0,0.40,p)
	var size_value:float=lerpf(0.24,0.65,strength)*scale_value
	# Hero silhouette is a distinct authored pixel knot; source arcs supply fine motion.
	var arc_index:int=posmod(floori(now*1.5),int(meta.arcs.frames))
	cel("arcs",arc_index,hand+Vector2(0,11)*scale_value,0.55*scale_value,alpha*strength*0.58,0.0,sign_x<0.0)
	var hero_index:int=posmod(floori(now*1.5),int(meta.hero_knot.frames))
	cel("hero_knot",hero_index,hand,size_value,alpha*strength,0.0,sign_x<0.0)
	# Source electric micro-sparks contribute detail without obscuring the silhouette.
	var zap_index:int=3+posmod(floori(now*1.35),mini(8,int(meta.zap.frames)-3))
	cel("zap",zap_index,hand,0.43*scale_value,alpha*strength*0.68,0.0,sign_x<0.0)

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
			var skill:Dictionary=a.pending.skill
			var id:String=str(skill.skill_id)
			if not id in IDS:continue
			var p:float=clampf(1.0-(float(a.cast_left)-fraction*0.05)/maxf(0.05,float(skill.cast_s)),0.0,1.0)
			var foot:Vector2=projection.call(positions.call(a))
			var aim:Vector2=projection.call(Vector2(a.pending.get("aim",a.pos)))
			var d:Vector2=(aim-foot).normalized()
			if d.length_squared()<0.01:d=Vector2.RIGHT
			if id==KIRIN:
				# Cloud has its own authored lightning loop. Use the early cloud cels
				# during casting and reserve the full strike for actual contact.
				var cloud_end:int=mini(24,int(meta.storm.frames)-1)
				var dragon_scale:float=clampf((aim.y-10.0)/230.0,0.48,1.30)
				cel("storm",roundi(p*float(cloud_end)),aim,dragon_scale*1.36,0.85)
				# The dragon forms and dives toward the point in the final cast segment.
				# Frames 0..10 are aerial only. No ground discharge before contact.
				var form:float=smoothstep(0.30,1.0,p)
				if form>0.0:
					cel("hero_dragon",mini(10,roundi(form*10.0)),aim,dragon_scale,smoothstep(0.0,0.25,form))
				hand_charge(a,foot,d,p,0.55,0.65)
			elif id==RAIKIRI:
				hand_charge(a,foot,d,p,1.20)
			else:
				hand_charge(a,foot,d,p,1.0)
			observed(id,"charge")
	if projectiles_on:
		for raw in live_sim.projectiles:
			var q:Dictionary=raw
			var id:String=str(q.skill.skill_id)
			if not id in IDS:continue
			var source:Dictionary=live_sim.actor_by_uid(int(q.source))
			var target:Dictionary=live_sim.actor_by_uid(int(q.target))
			if source.is_empty() or target.is_empty():continue
			var at:Vector2=projection.call(Vector2(q.get("pos",source.pos)))-Vector2(0,14)
			cel("travel",posmod(floori(now*1.5),int(meta.travel.frames)),at,0.68,0.95)
			observed(id,"travel")
	if not casts:return
	# The source release event is authoritative. Chidori and Raikiri use distinct
	# directional traces; the latter uses the lance's full reach.
	for raw in live_sim.animation_events:
		var ev:Dictionary=raw
		var id:String=str(ev.skill_id)
		if str(ev.phase)!="release" or not id in IDS or id==KIRIN:continue
		var release_age:float=(now-float(ev.tick))*0.05
		if release_age<0.0 or release_age>=0.34:continue
		var start:Vector2=projection.call(Vector2(ev.foot))-Vector2(0,30)
		var end_at:Vector2=projection.call(Vector2(ev.point))-Vector2(0,30)
		var v:Vector2=end_at-start
		if v.length_squared()<0.01:continue
		var d:Vector2=v.normalized()
		var length_px:float=minf(v.length(),155.0 if id==RAIKIRI else 76.0)
		var size_value:float=clampf(length_px/125.0,0.34,1.24)
		var from:Vector2=end_at-d*length_px
		var progress:float=smoothstep(0.0,0.10,release_age)
		var opacity:float=1.0-smoothstep(0.13,0.34,release_age)
		if id==RAIKIRI:
			var i:int=mini(19,floori(release_age*54.0))
			cel("hero_lance",i,from,size_value,opacity,v.angle())
			cel("thrust",int(meta.thrust.contact)+floori(release_age*37.0),from+Vector2(0,24).rotated(v.angle())*size_value,size_value,0.70*opacity,v.angle())
		else:
			cel("hero_knot",posmod(floori(now*1.5),24),from.lerp(end_at,progress),0.52,opacity,v.angle())
			cel("hero_lance",mini(19,floori(release_age*60.0)),from,size_value*0.90,0.52*opacity,v.angle())
		observed(id,"release")
	var contacts:Array=[]
	for raw in live_sim.art_events:
		var e:Dictionary=raw
		var age:float=(now-float(e.tick))*0.05
		if age>=0.0 and age<0.78 and str(e.kind)=="contact" and str(e.skill) in IDS:contacts.append(e)
	var drawn:Dictionary={}
	var strike_centers:Array[Dictionary]=[]
	# Aggregate nearby same-tick Kirin contact events into a single visual center.
	# The actual hit events and target sparks are preserved.
	for raw in live_sim.art_events:
		var e:Dictionary=raw
		var id:String=str(e.skill)
		if not id in IDS:continue
		var age:float=(now-float(e.tick))*0.05
		if age<0.0 or age>=0.78:continue
		if str(e.kind)!="contact":
			if str(e.kind)!="damage" or bool(e.get("dot",false)):continue
			var duplicate:bool=false
			for contact in contacts:
				if str(contact.skill)==id and absi(int(contact.tick)-int(e.tick))<=2 and Vector2(contact.pos).distance_to(Vector2(e.pos))<=0.65:
					duplicate=true
					break
			if duplicate:continue
		var key:String="%s:%d:%d:%d"%[id,int(e.tick),roundi(float(e.pos.x)*4),roundi(float(e.pos.y)*4)]
		if drawn.has(key):continue
		drawn[key]=true
		var foot:Vector2=projection.call(Vector2(e.pos))
		var body:Vector2=foot-Vector2(0,34)
		var d:Vector2=direction_at(e)
		# All three are built from independent, ordered authored source clips.
		if id==KIRIN:
			# Target-anchored vertical source; no additional target or damage.
			# The source peak is aligned to confirmed contact, not the cast.
			var near_strike:bool=false
			for previous in strike_centers:
				if absi(int(previous.tick)-int(e.tick))<=4:
					near_strike=true
					break
			if not near_strike:
				strike_centers.append({"tick":int(e.tick),"pos":foot})
				var strike_start:int=maxi(0,int(meta.strike.peak)-2)
				# Leave headroom inside the battlefield and keep the actor readable.
				var strike_scale:float=clampf((foot.y-8.0)/230.0,0.48,1.30)
				# Ground contact begins at authored dragon frame 13. The previous
				# aerial sequence was played during the actual pending cast.
				cel("strike",strike_start+floori(age*34.0),foot,strike_scale,0.62*(1.0-smoothstep(0.25,0.59,age)))
				cel("hero_dragon",13+floori(age*30.0),foot,strike_scale,1.0)
				cel("hero_impact",floori(age*32.0),body,1.30,0.98)
				var peak:int=maxi(0,int(meta.burst.peak)-3)
				cel("burst",peak+floori(age*40.0),foot,0.88,0.95*(1.0-smoothstep(0.13,0.36,age)))
				cel("shock",int(meta.shock.contact)+floori(age*42.0),foot,0.85,0.78*(1.0-smoothstep(0.22,0.70,age)))
			# Secondary hit targets get small contact sparks, not cloned full columns.
			cel("hit",floori(age*54.0),body,0.82,0.80*(1.0-smoothstep(0.10,0.27,age)))
		elif id==RAIKIRI:
			# Directional authored thrust, not a simulated extra dash.
			cel("hero_impact",floori(age*36.0),body,0.94,1.0,d.angle())
			cel("zap",2+floori(age*34.0),body,1.24,0.76*(1.0-smoothstep(0.22,0.60,age)),d.angle())
			cel("hit",floori(age*54.0),body+d*4.0,1.04,0.90*(1.0-smoothstep(0.10,0.30,age)),d.angle())
			cel("shock",int(meta.shock.contact)+floori(age*43.0),foot,0.78,0.65*(1.0-smoothstep(0.25,0.73,age)))
		else:
			cel("shock",int(meta.shock.contact)+floori(age*43.0),foot,0.56,0.60*(1.0-smoothstep(0.20,0.60,age)))
			cel("hero_impact",floori(age*36.0),body,0.72,1.0,d.angle())
			cel("zap",2+floori(age*34.0),body,1.16,0.72*(1.0-smoothstep(0.20,0.53,age)),d.angle())
			cel("hit",floori(age*48.0),body+d*4.0,0.95,1.0-smoothstep(0.07,0.22,age),d.angle())
		observed(id,"contact")
