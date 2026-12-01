extends Node2D
## Authored source layers; presentation only.
const ROOT="res://assets/production/pixel_vfx/"
const IDS=["NIN-002-S5","NIN-002-S6","NIN-112-S5","NIN-112-S7","NIN-127-S1","NIN-127-S3","NIN-004-S5","NIN-042-S5"]
const RAIKIRI="NIN-004-S5"
const KIRIN="NIN-042-S5"
const CLIPS=["charge","zap","shock","travel","hit","thrust","storm","strike"]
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

func present(sim,project:Callable,visual:Callable,subtick:float,show_cast:bool,show_projectiles:bool)->void:
	live_sim=sim
	projection=project
	positions=visual
	fraction=subtick
	casts=show_cast
	projectiles_on=show_projectiles
	queue_redraw()

func family(id:String)->String:
	if id==RAIKIRI:return "raikiri"
	if id==KIRIN:return "kirin"
	return "chidori"

func observed(id:String,phase:String)->void:
	var key:String=id+":"+phase
	if not seen.has(key):print("NARU_SOURCE_PIXEL_DRAW ",family(id)," ",phase," ",id," tick=",live_sim.ticks)
	seen[key]=true

func cel(key:String,index:int,at:Vector2,scale_value:float,alpha:float=1.0,angle:float=0.0)->void:
	if alpha<=0.01:return
	var m:Dictionary=meta[key]
	if index<0 or index>=int(m.frames):return
	var cell:int=int(m.cell)
	var cols:int=int(m.columns)
	var anchor:Vector2=Vector2(float(m.anchor[0]),float(m.anchor[1]))
	var src:=Rect2(Vector2((index%cols)*cell,floori(float(index)/float(cols))*cell),Vector2.ONE*cell)
	draw_set_transform(at.round(),angle)
	draw_texture_rect_region(textures[key],Rect2(-anchor*scale_value,Vector2.ONE*cell*scale_value),src,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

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
			var end:int=clampi(int(meta.charge.contact)-1,1,int(meta.charge.frames)-1)
			if id==KIRIN:
				# Cloud has its own authored lightning loop. Use the early cloud cels
				# during casting and reserve the full strike for actual contact.
				var cloud_end:int=mini(24,int(meta.storm.frames)-1)
				cel("storm",roundi(p*float(cloud_end)),aim,1.0,0.9)
				cel("charge",roundi(p*float(end)),foot+d*12.0,0.58,0.80)
			elif id==RAIKIRI:
				cel("charge",roundi(p*float(end)),foot+d*16.0,0.93)
			else:
				cel("charge",roundi(p*float(end)),foot+d*12.0,0.78)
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
	var contacts:Array=[]
	for raw in live_sim.art_events:
		var e:Dictionary=raw
		var age:float=(now-float(e.tick))*0.05
		if age>=0.0 and age<0.78 and str(e.kind)=="contact" and str(e.skill) in IDS:contacts.append(e)
	var drawn:Dictionary={}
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
			var strike_start:int=maxi(0,int(meta.strike.peak)-2)
			cel("strike",strike_start+floori(age*40.0),foot,1.20,1.0-smoothstep(0.45,0.77,age))
			cel("shock",int(meta.shock.contact)+floori(age*42.0),foot,1.0,0.82*(1.0-smoothstep(0.25,0.75,age)))
			cel("hit",floori(age*54.0),body,1.1,0.75*(1.0-smoothstep(0.10,0.30,age)))
		elif id==RAIKIRI:
			# Directional authored thrust, not a simulated extra dash.
			cel("thrust",floori(age*48.0),body-d*38.0,0.92,1.0-smoothstep(0.14,0.35,age),d.angle())
			cel("zap",floori(age*42.0),body,1.18,1.0-smoothstep(0.27,0.68,age),d.angle())
			cel("hit",floori(age*54.0),body+d*4.0,1.04,0.90*(1.0-smoothstep(0.10,0.30,age)),d.angle())
			cel("shock",int(meta.shock.contact)+floori(age*43.0),foot,0.78,0.65*(1.0-smoothstep(0.25,0.73,age)))
		else:
			cel("shock",int(meta.shock.contact)+floori(age*43.0),foot,0.63,0.72*(1.0-smoothstep(0.25,0.73,age)))
			cel("zap",floori(age*42.0),body,1.02,1.0-smoothstep(0.30,0.69,age),d.angle())
			cel("hit",floori(age*54.0),body+d*4.0,0.94,0.90*(1.0-smoothstep(0.10,0.30,age)),d.angle())
		observed(id,"contact")
