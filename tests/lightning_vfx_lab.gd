extends Control
# Controlled presentation fixture: actual Naru actor textures + production renderer.
# This is not a simulated battle and does not assert gameplay contact.
const Art=preload("res://game/review_art.gd")
const FX=preload("res://game/source_pixel_vfx.gd")
var art=Art.new()
var fx:Node2D
var mode:String="chidori"
var skill_id:String="NIN-002-S5"
var ninja_id:String="NIN-002"
var windup:float=0.80
var clock:float=0.0
var slow:float=1.0
var caster:Vector2=Vector2(440,530)
var target:Vector2=Vector2(720,530)
var actor:Dictionary={}
var enemy:Dictionary={}
class Fixture:
	var ticks:int=0
	var actors:Array=[]
	var projectiles:Array=[]
	var art_events:Array=[]
	var animation_events:Array=[]
var fixture=Fixture.new()

func _ready()->void:
	for arg in OS.get_cmdline_user_args():
		if arg in ["chidori","raikiri","kirin"]:mode=arg
		if arg=="slow":slow=0.35
	match mode:
		"raikiri":ninja_id="NIN-004";skill_id="NIN-004-S5";windup=0.80
		"kirin":ninja_id="NIN-042";skill_id="NIN-042-S5";windup=0.80
	if mode=="kirin":target=Vector2(800,530)
	var pack:String="res://assets/public/naru-art.json"
	assert(FileAccess.file_exists(pack) and art.import_text(FileAccess.get_file_as_string(pack),false),"public art")
	var overlay:String="res://assets/production/r13/NIN-002.json"
	if FileAccess.file_exists(overlay):art.import_character_overlay(FileAccess.get_file_as_string(overlay),"NIN-002")
	actor={"id":ninja_id,"uid":1,"hp":100.0,"side":0,"pos":caster,"pending":{},"cast_left":windup,"active_form":{}}
	enemy={"id":"NIN-003","uid":2,"hp":100.0,"side":1,"pos":target,"pending":{},"cast_left":0.0,"active_form":{}}
	fx=FX.new()
	add_child(fx)
	assert(fx.load_pack(),"source pack")
	print("NARU_LIGHTNING_LAB ",mode," ",ninja_id," ",skill_id," controlled_preview")

func identity(p:Vector2)->Vector2:return p
func position_of(a:Dictionary)->Vector2:return Vector2(a.pos)

func _process(delta:float)->void:
	clock+=delta*slow
	queue_redraw()

func _draw()->void:
	if not is_instance_valid(fx):return
	var age:float=fmod(clock,3.8)-0.55
	var post:float=age-windup
	var p:float=clampf(age/windup,0.0,1.0)
	var tick:int=floori(maxf(0.0,age)*20.0)
	var impact_tick:int=roundi(windup*20.0)
	fixture.ticks=tick
	fixture.art_events=[]
	fixture.animation_events=[]
	actor.pos=caster
	enemy.pos=target
	actor.pending={}
	if age>=0.0 and post<0.0:
		actor.pending={"skill":{"skill_id":skill_id,"cast_s":windup},"aim":target}
		actor.cast_left=windup-age
	if post>=0.0:
		fixture.art_events=[{"kind":"contact","skill":skill_id,"tick":impact_tick,"pos":target,"amount":0.0}]
		fixture.animation_events=[{"phase":"release","skill_id":skill_id,"actor_uid":1,"tick":impact_tick,"foot":caster,"point":target,"facing":Vector2.RIGHT},{"phase":"contact","skill_id":skill_id,"tick":impact_tick,"foot":caster,"point":target,"facing":Vector2.RIGHT}]
	fixture.actors=[actor,enemy]
	art.background(self,"")
	var caster_state:Dictionary={"render_id":ninja_id,"direction":"SE","action":"Cast" if age>=0.0 and post<0.16 else "Idle","cast_progress":p,"started_tick":0,"fractional_tick":maxf(0.0,age)*20.0}
	var enemy_state:Dictionary={"render_id":"NIN-003","direction":"SW","action":"Hit" if post>=0.0 and post<0.26 else "Idle","started_tick":impact_tick if post>=0.0 else 0}
	if post>=0.0 and post<0.22 and mode!="kirin" and art.release_clip_available(ninja_id,"SE"):
		caster_state.action="Attack"
		caster_state.cast_progress=clampf(post/0.22,0.0,0.999)
	var before:int=art.authored_actor_draws
	var h:float=art.draw_actor(self,actor,caster,tick,2.15,caster_state)
	if h<=0.0:
		push_error("LAB_ACTOR_MISSING "+ninja_id)
	var enemy_height:float=art.draw_actor(self,enemy,target,tick,2.15,enemy_state)
	fx.present(fixture,identity,position_of,clampf(maxf(0.0,age)*20.0-tick,0.0,0.999),true,false,{1:art.frame_geometry(1,h),2:art.frame_geometry(2,enemy_height)})
	var font:Font=ThemeDB.fallback_font
	draw_string(font,Vector2(28,38),mode.to_upper()+" | "+ninja_id+" | CONTROLLED VFX REVIEW",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color.WHITE)
	draw_string(font,Vector2(28,65),"Studio V5 / master + frame-bound anchor fixture, not live PvE",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#e1eced"))
