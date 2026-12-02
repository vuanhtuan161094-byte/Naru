extends Node2D
## Authored source layers; presentation only.
const ROOT="res://assets/production/pixel_vfx/"
const IDS=["NIN-002-S5","NIN-002-S6","NIN-112-S5","NIN-112-S7","NIN-127-S1","NIN-127-S3","NIN-004-S5","NIN-042-S5"]
const RAIKIRI="NIN-004-S5"
const KIRIN="NIN-042-S5"
const CLIPS=["chidori-charge","chidori-fork","chidori-flash","contact-spark","raikiri-charge","raikiri-edge","raikiri-arc","raikiri-flash","kirin-cloud","kirin-channel","kirin-slam","kirin-thunder"]
var meta:Dictionary={}
var choreography:Dictionary={}
var actor_anchors:Dictionary={}
var anchor_seen:Dictionary={}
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
	if str(doc.get("profile",""))!="naru-studio-v5-art-gate":return false
	actor_anchors=doc.get("actor_anchors",{})
	choreography=doc.get("choreography",{})
	if choreography.size()!=3:return false
	meta=doc.get("clips",{})
	var required:Array=CLIPS.duplicate()
	for group in choreography.values():
		for track in group.get("tracks",[]):
			if not str(track.clip) in required:required.append(str(track.clip))
	for key in required:
		if not meta.has(key) or not ResourceLoader.exists(ROOT+key+".png"):return false
		var tex:Texture2D=load(ROOT+key+".png") as Texture2D
		var m:Dictionary=meta[key]
		if str(m.get("kind",""))=="authored-master" and not bool(m.get("runtime_allowed",false)):return false
		if tex==null or int(m.frames)<(2 if str(m.get("kind",""))=="authored-master" else 6) or int(m.columns)<1 or int(m.cell)<1:return false
		if tex.get_width()!=int(m.columns)*int(m.cell) or tex.get_height()<ceili(float(m.frames)/float(m.columns))*int(m.cell):return false
		textures[key]=tex
	pack_ready=true
	print("NARU_SOURCE_PIXEL_READY ",required.size())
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
func hand_offset(uid:int,d:Vector2)->Vector2:
	var geometry:Dictionary=actor_geometry.get(uid,{})
	var binding:Dictionary=geometry.get("binding",{})
	var path:String=str(binding.get("path",""))
	var record:Dictionary=actor_anchors.get(path,{})
	var frame:int=int(binding.get("frame",-1))
	var points:Array=record.get("points",[])
	var exact:bool=not record.is_empty() and str(record.get("sha256",""))==str(binding.get("sha256","")) and frame>=0 and frame<points.size()
	if exact:exact=points[frame] is Array and points[frame].size()==2
	var key:String="%d:%s:%d:%s"%[uid,path,frame,"annotated" if exact else "estimate"]
	if not anchor_seen.has(key):
		anchor_seen[key]=true
		print("NARU_V5_HAND ",uid," ",path," ",frame," ","annotated" if exact else "estimate")
	if exact:
		var pt:Vector2=Vector2(float(points[frame][0]),float(points[frame][1]))
		var f:Vector2=Vector2(float(record.foot[0]),float(record.foot[1]))
		return (pt-f)*float(binding.get("scale",1.0))
	var h:float=float(geometry.get("height",80.0))
	return Vector2((-1.0 if d.x<0.0 else 1.0)*h*0.27,-h*0.49)

func hand_point(a:Dictionary,foot:Vector2,d:Vector2)->Vector2:
	return foot+hand_offset(int(a.uid),d)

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

# Declarative visual tracks compiled and checked by Studio. No gameplay writes.
func play_phase(id:String,phase:String,u:float,now:float,ctx:Dictionary)->void:
	var group:Dictionary=choreography.get(family(id),{})
	for raw in group.get("tracks",[]):
		var t:Dictionary=raw
		if str(t.phase)!=phase:continue
		if bool(t.get("primary_only",false)) and not bool(ctx.get("primary",true)):continue
		var lo:float=float(t.window[0])
		var hi:float=float(t.window[1])
		if u<lo or u>=hi:continue
		var p:float=clampf((u-lo)/(hi-lo),0.0,0.999)
		var start:int=int(t.frames[0])
		var end:int=int(t.frames[1])
		var idx:int=start
		match str(t.mode):
			"progress":idx=clampi(start+floori(p*float(end-start+1)),start,end)
			"loop":idx=start+posmod(floori(now*1.5),end-start+1)
			"age":idx=start+floori((u-lo)*float(meta[str(t.clip)].fps))
		var durations:Array=meta[str(t.clip)].get("duration_ms",[])
		if durations.size()>end:
			var total:float=0.0
			for j in range(start,end+1):total+=float(durations[j])
			var ms:float=p*total
			if str(t.mode)=="age":ms=(u-lo)*1000.0
			elif str(t.mode)=="loop":ms=fmod(now*50.0,total)
			idx=start
			while idx<=end and ms>=float(durations[idx]):
				ms-=float(durations[idx])
				idx+=1
		if idx>end:continue
		var at:Vector2=ctx.get(str(t.anchor),Vector2.ZERO)
		var d:Vector2=ctx.get("direction",Vector2.RIGHT)
		var scale_value:float=float(t.scale)
		match str(t.scale_by):
			"actor":scale_value*=float(ctx.get("actor_scale",1.0))
			"sky":scale_value*=clampf((at.y-10.0)/230.0,0.55,1.65)
			"reach":
				var length_px:float=minf(float(ctx.get("reach",100.0)),float(t.get("reach",125.0)))
				scale_value*=clampf(length_px/(118.0 if id==RAIKIRI else 65.0),0.45,2.0)
				if str(t.anchor)=="release-origin":at=Vector2(ctx.get("target-body",at))-d*length_px
		var angle:float=float(t.get("angle",0.0))
		if str(t.rotation)=="direction":angle+=d.angle()
		elif d.x<0.0:angle=-angle
		var y0:float=float(t.get("offset_y_from",t.get("offset_y",0.0)))
		var y1:float=float(t.get("offset_y_to",y0))
		at.y+=lerpf(y0,y1,smoothstep(0.0,1.0,p))*scale_value
		var alpha:float=float(t.alpha)
		var fi:float=float(t.get("fade_in",0.0))
		var fo:float=float(t.get("fade_out",0.0))
		if fi>0.0:alpha*=smoothstep(0.0,fi,p)
		if fo>0.0:alpha*=1.0-smoothstep(1.0-fo,1.0,p)
		cel(str(t.clip),idx,at,scale_value,alpha,angle,bool(t.get("mirror",false)) and d.x<0.0)

func release_visual(ev:Dictionary,now:float)->void:
	var id:String=str(ev.skill_id)
	if id==KIRIN or not id in IDS:return
	var age:float=(now-float(ev.tick))*0.05
	if age<0.0 or age>=0.30:return
	var target:Vector2=contact_body(Vector2(ev.point))
	var release_foot:Vector2=projection.call(Vector2(ev.foot))
	var direction:Vector2=(target-release_foot).normalized()
	if direction.length_squared()<0.01:direction=Vector2.RIGHT
	var origin:Vector2=release_foot+hand_offset(int(ev.get("actor_uid",0)),direction)
	var v:Vector2=target-origin
	if v.length_squared()<0.01:return
	play_phase(id,"release",age,now,{"target-body":target,"release-origin":origin,"direction":v.normalized(),"reach":v.length()})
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
			play_phase(id,"cast",minf(p,0.999),now,{"hand":hand_point(a,foot,d),"target-ground":aim,"target-body":contact_body(Vector2(a.pending.get("aim",a.pos))),"direction":d,"actor_scale":ratio(a)})
			observed(id,"charge")
	if projectiles_on:
		for raw in live_sim.projectiles:
			var q:Dictionary=raw
			var id:String=str(q.skill.skill_id)
			if not id in IDS or id==KIRIN:continue
			var a:Dictionary=live_sim.actor_by_uid(int(q.source))
			if a.is_empty():continue
			var point:Vector2=projection.call(Vector2(q.get("pos",a.pos)))-Vector2(0,16)
			play_phase(id,"travel",0.0,now,{"projectile":point,"direction":Vector2.RIGHT})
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
		var primary:bool=true
		if id==KIRIN:
			for previous in strikes:
				if absi(int(previous.tick)-int(ev.tick))<=4 and Vector2(previous.pos).distance_to(foot)<160.0:
					primary=false
					break
			if primary:strikes.append({"tick":int(ev.tick),"pos":foot})
		play_phase(id,"contact",age,now,{"target-ground":foot,"target-body":body,"direction":d,"primary":primary})
		observed(id,"contact")
