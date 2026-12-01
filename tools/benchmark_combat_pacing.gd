extends SceneTree
# Isolated calibration. No production stats, saves or progression rules changed.
const Registry=preload("res://game/data_registry.gd")
const Store=preload("res://game/save_store.gd")
const Combat=preload("res://game/combat.gd")
const TEAM=["NIN-001","NIN-002","NIN-003","NIN-004","NIN-016","NIN-070"]

func sample(reg,save:Dictionary,stage_id:String,hp_factor:float,seed_value:int,mirror:bool=false,pacing:bool=true)->Dictionary:
	var sim=Combat.new()
	sim.pacing_hp_factor=hp_factor
	sim.setup(reg,save,reg.stages[stage_id],seed_value,pacing)
	if mirror:
		# Both sides use the same actual build. No rewards; manual player requests
		# follow the original video fixture, enemy uses its ordinary AI.
		for actor in sim.actors.duplicate():
			if int(actor.side)==1:sim.actors.erase(actor)
		for i in range(TEAM.size()):
			var id=TEAM[i]
			var p=save.owned[id]
			sim.add_actor(id,1,int(p.level),int(p.quality),p.permanent,i,1.0,p,save.get("gear_instances",{}))
	# Durability has already been applied before Passive.attach. Record base and effective HP.
	var initial_hp:float=0.0
	var base_hp:float=0.0
	for actor in sim.actors:
		initial_hp+=float(actor.max_hp)
		base_hp+=float(actor.get("passive_base",{}).get("max_hp",actor.max_hp))
	var basic=sim.effective_skill(sim.actors[0],str(sim.actors[0].skills[0]))
	var first_ko_tick=-1
	var last_alive=sim.primary_alive(0).size()+sim.primary_alive(1).size()
	for i in range(6000):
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
	return {"stage":stage_id,"mirror":mirror,"seed":seed_value,"hp_factor":hp_factor,"profile":sim.pacing_profile,"pacing":pacing,"initial_hp":initial_hp,"base_hp":base_hp,"basic_cast":basic.cast_s,"basic_cd":basic.cooldown_s,"logical_seconds":sim.ticks*0.05,"outcome":sim.outcome,"deadlock":sim.deadlock,"first_ko_seconds":first_ko_tick*0.05 if first_ko_tick>=0 else -1.0,"casts":casts,"manual_ultimates":ultimates,"allied_alive":sim.primary_alive(0).size(),"enemy_alive":sim.primary_alive(1).size(),"pressure_entries":sim.runtime_metrics.pressure_entries}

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
	var probe=Combat.new()
	probe.setup(reg,late,reg.stages["STG-101"],1)
	var unit=probe.actors[0]
	var tested=0
	for id in unit.skills:
		var original:Dictionary=probe.skill_definition(str(id))
		var fast=original.duplicate(true)
		var slow=original.duplicate(true)
		fast.cast_s=float(original.cast_s)*0.70
		var faster=probe.product_skill_timing(fast,original)
		var slower=probe.product_skill_timing(slow,original)
		if float(faster.cast_s)>float(slower.cast_s) or float(faster.cast_s)+0.0001<float(faster.windup_floor_s):
			push_error("PACING_CAST_SPEED_CONTRACT "+str(id));quit(5);return
		tested+=1
	print("PACING_CAST_SPEED_CONTRACT ",tested)
	var rows:Array=[]
	for scenario in ["late","starter","mirror"]:
		for variant in [0,1,2]:
			var factor=1.0 if variant==0 else 2.0 if variant==1 else 2.5
			var row=sample(reg,starter if scenario=="starter" else late,"STG-001" if scenario=="starter" else "STG-101",factor,1,scenario=="mirror",variant!=0)
			rows.append(row)
			print("PACING_SAMPLE ",JSON.stringify(row))
			if variant==1 and scenario!="mirror" and (row.outcome!="win" or row.deadlock):
				push_warning("PACING_CANDIDATE_REVIEW "+scenario)
	# Check that the trial really changes base HP; earlier post-attach factors were reset by Passive.refresh.
	if float(rows[1].base_hp)<=float(rows[0].base_hp)*1.9:
		push_error("PACING_BASE_HP_NOT_APPLIED")
		quit(4)
		return
	# Exercise default PvE setup, not just artificial HP overrides.
	for stage_id in ["STG-001","STG-101"]:
		var actual=sample(reg,starter if stage_id=="STG-001" else late,stage_id,0.0,1)
		rows.append(actual)
		print("PACING_PRODUCT_PVE ",JSON.stringify(actual))
	var boss_stage=""
	for stage in reg.stages.values():
		if stage.get("boss_id")!=null and int(str(stage.id).right(3))<=100:boss_stage=str(stage.id)
	if not boss_stage.is_empty():
		var actual=sample(reg,late,boss_stage,0.0,1)
		rows.append(actual)
		print("PACING_PRODUCT_BOSS ",JSON.stringify(actual))
	var output=FileAccess.open("res://pacing-report.json",FileAccess.WRITE)
	if output==null:quit(3);return
	output.store_string(JSON.stringify(rows,"  "))
	output.close()
	print("PACING_CALIBRATION_COMPLETE")
	quit(0)
