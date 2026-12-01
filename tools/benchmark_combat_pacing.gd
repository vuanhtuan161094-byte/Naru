extends SceneTree
# Isolated calibration. No production stats, saves or progression rules changed.
const Registry=preload("res://game/data_registry.gd")
const Store=preload("res://game/save_store.gd")
const Combat=preload("res://game/combat.gd")
const TEAM=["NIN-001","NIN-002","NIN-003","NIN-004","NIN-016","NIN-070"]

func sample(reg,save:Dictionary,stage_id:String,hp_factor:float,seed_value:int,mirror:bool=false)->Dictionary:
	var sim=Combat.new()
	sim.setup(reg,save,reg.stages[stage_id],seed_value)
	if mirror:
		# Both sides use the same actual build. No rewards; manual player requests
		# follow the original video fixture, enemy uses its ordinary AI.
		for actor in sim.actors.duplicate():
			if int(actor.side)==1:sim.actors.erase(actor)
		for i in range(TEAM.size()):
			var id=TEAM[i]
			var p=save.owned[id]
			sim.add_actor(id,1,int(p.level),int(p.quality),p.permanent,i,1.0,p,save.get("gear_instances",{}))
	# Experiment only: symmetric durability. Leave damage, chakra, movement,
	# cast, recovery, cooldown, regen rates and authored effects unchanged.
	for actor in sim.actors:
		actor.hp=float(actor.hp)*hp_factor
		actor.max_hp=float(actor.max_hp)*hp_factor
		actor.stats.hp=float(actor.stats.hp)*hp_factor
	var first_ko_tick=-1
	var last_alive=sim.primary_alive(0).size()+sim.primary_alive(1).size()
	for i in range(4800):
		if sim.ticks>=60 and sim.ticks%40==0:
			var index=posmod(floori(float(sim.ticks)/40.0),6)
			if index<sim.actors.size():sim.ultimate(index)
		sim.tick(0.05)
		var alive=sim.primary_alive(0).size()+sim.primary_alive(1).size()
		if alive<last_alive and first_ko_tick<0:first_ko_tick=sim.ticks
		last_alive=alive
		if not sim.outcome.is_empty() or sim.deadlock:break
	var casts=0
	for receipt in sim.skill_effect_ledger.values():casts+=int(receipt.get("cast",0))
	var ultimates=0
	for count in sim.ultimate_executed.values():ultimates+=int(count)
	return {"stage":stage_id,"mirror":mirror,"seed":seed_value,"hp_factor":hp_factor,"logical_seconds":sim.ticks*0.05,"outcome":sim.outcome,"deadlock":sim.deadlock,"first_ko_seconds":first_ko_tick*0.05 if first_ko_tick>=0 else -1.0,"casts":casts,"manual_ultimates":ultimates,"allied_alive":sim.primary_alive(0).size(),"enemy_alive":sim.primary_alive(1).size(),"pressure_entries":sim.runtime_metrics.pressure_entries}

func _initialize()->void:
	var reg=Registry.new()
	if not reg.load_all():quit(1);return
	var store=Store.new()
	store.save_path="user://naru_pacing_isolated.json"
	store.new_game(reg)
	store.rng.seed=42
	var starter=store.state.duplicate(true)
	for id in TEAM:store.grant(reg,id)
	for id in TEAM:
		var p=store.state.owned[id]
		p.level=185
		p.realm=9
		p.stars=5
		p.forms=reg.ninjas[id].form_ids.duplicate()
		p.unlocked_skills=reg.ninjas[id].additional_skill_ids.duplicate()
		store.ensure_growth(p)
	if not store.set_team(TEAM):quit(2);return
	var late=store.state.duplicate(true)
	var rows:Array=[]
	for factor in [1.0,2.0,3.5,5.0]:
		var row=sample(reg,late,"STG-101",factor,1)
		rows.append(row)
		print("PACING_SAMPLE ",JSON.stringify(row))
	for factor in [1.0,2.0,3.5]:
		for scenario in ["starter","mirror"]:
			var row=sample(reg,starter if scenario=="starter" else late,"STG-001" if scenario=="starter" else "STG-101",factor,1,scenario=="mirror")
			rows.append(row)
			print("PACING_SAMPLE ",JSON.stringify(row))
	var output=FileAccess.open("res://pacing-report.json",FileAccess.WRITE)
	if output==null:quit(3);return
	output.store_string(JSON.stringify(rows,"  "))
	output.close()
	print("PACING_CALIBRATION_COMPLETE")
	quit(0)
