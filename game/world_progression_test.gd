extends SceneTree
const Registry=preload("res://game/data_registry.gd")
const Store=preload("res://game/save_store.gd")
const Guard=preload("res://game/save_guard.gd")
const Village=preload("res://game/village_service.gd")
const Rewards=preload("res://game/world_rewards.gd")
const Quotes=preload("res://game/progression_quotes.gd")
var failures=0
func check(ok: bool,description: String) -> void:
	if not ok:
		failures+=1
		push_error("WORLD_PROGRESSION_FAIL "+description)
func _initialize() -> void:
	var reg=Registry.new()
	if not reg.load_all():
		quit(1)
		return
	var store=Store.new()
	store.save_path="user://world_progression_ci.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(store.save_path+suffix):DirAccess.remove_absolute(store.save_path+suffix)
	store.new_game(reg)
	check(Guard.valid(reg,store.state),"fresh save")
	check(store.setup_starter_jobs(reg),"starter jobs")
	var now=int(store.state.high_water_timestamp)
	check(store.advance_clock(reg,now+600),"natural clock progression")
	check(not store.advance_clock(reg,now+600),"same clock not paid twice")
	check(Guard.valid(reg,store.state),"natural save")
	# Explicit capacity boundary fixture, not natural progression evidence.
	var cap=Rewards.capacity(store.state,"RES-022")
	store.state.inventory["RES-022"]=cap
	Rewards.deliver(store.state,"RES-022",7)
	check(int(store.state.inventory["RES-022"])==cap and int(store.state.reward_inbox["RES-022"])==7,"overflow conserved")
	store.state.building_states["BLD-012"].production={"recipe":"RCP-001","repeat":false,"remaining":12,"reserved":{"RES-022":2}}
	check(store.cancel_production("BLD-012"),"cancel at full storage")
	check(store.state.building_states["BLD-012"].production.is_empty() and int(store.state.reward_inbox["RES-022"])==9,"refund in inbox")
	check(not store.cancel_production("BLD-012"),"cancel once")
	store.state.inventory["RES-022"]=cap-4
	check(store.collect_reward_inbox("RES-022"),"partial inbox claim")
	check(int(store.state.inventory["RES-022"])==cap and int(store.state.reward_inbox["RES-022"])==5,"partial exact quantity")
	check(not store.collect_reward_inbox("RES-022"),"no duplicate claim at cap")
	var corrupt=store.state.duplicate(true)
	corrupt.world_seconds=600
	check(not Guard.valid(reg,corrupt),"reject invalid clock")
	corrupt=store.state.duplicate(true)
	corrupt.world_location="TER-UNKNOWN"
	check(not Guard.valid(reg,corrupt),"reject invalid location")
	corrupt=store.state.duplicate(true)
	corrupt.owned["NIN-001"].summon_contract="MISSING"
	check(not Guard.valid(reg,corrupt),"reject dangling summon")
	corrupt=store.state.duplicate(true)
	corrupt.owned["NIN-001"].beast_id="MISSING"
	check(not Guard.valid(reg,corrupt),"reject dangling beast")
	corrupt=store.state.duplicate(true)
	corrupt.travel={"destination":"TER-001","remaining":10,"path":["TER-UNKNOWN"],"team":corrupt.team.duplicate()}
	check(not Guard.valid(reg,corrupt),"reject invalid travel path")
	check(store.save_now(),"persist")
	var loaded=Store.new()
	loaded.save_path=store.save_path
	loaded.load_or_new(reg)
	check(int(loaded.state.get("reward_inbox",{}).get("RES-022",0))==5,"reload overflow")
	check(Guard.valid(reg,loaded.state),"reload valid")
	progression_checks(reg)
	coverage_checks(reg)
	batch_checks(reg)
	p4_checks(reg)
	p5_checks(reg)
	full_recipe_fixture(reg)
	beast_capture_fixture(reg)
	beast_capture_battle_fixture(reg)
	review_checks(reg)
	p6_checks(reg)
	defended_capture_fixture(reg)
	p7_checks(reg)
	p7r_checks(reg)
	if failures==0:print("NARU_WORLD_PROGRESSION_PASS")
	quit(0 if failures==0 else 1)

func progression_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_progression_p2_ci.json"
	store.new_game(reg)
	store.rng.seed=42
	check(store.setup_starter_jobs(reg),"P2 starter jobs")
	check(store.construct(reg,"BLD-001"),"P2 starter HQ")
	var now=int(store.state.high_water_timestamp)
	check(store.advance_clock(reg,now+3600),"P2 earn resource")
	check(Village.level(store.state,"BLD-001")==2,"P2 HQ2 reached")
	var money=int(store.state.inventory["RES-001"])
	check(store.buy_training_scrolls("RES-117",2),"P2 purchase earned scrolls")
	check(int(store.state.inventory["RES-001"])==money-1200,"P2 exact purchase debit")
	check(store.train_batch(reg,"NIN-001","RES-117",2),"P2 real training")
	var ninja=store.state.owned["NIN-001"]
	check(int(ninja.level)>1,"P2 level gained")
	var points=int(ninja.points)
	if points>=10:
		check(store.allocate("NIN-001","strength",10),"P2 bulk points")
		check(int(ninja.points)==points-10,"P2 exact point debit")
	check(not store.allocate("NIN-001","strength",101),"P2 invalid batch")
	# Explicit book fixture verifies atomic quote, not organic material proof.
	var skill="NIN-001-S1"
	var book=store.skill_book(reg,skill)
	store.state.inventory[book]=100
	var quote=Quotes.skill_batch(1,1,100,20)
	check(store.upgrade_skill(reg,"NIN-001",skill,20),"P2 bulk skill")
	check(int(store.skill_progress(ninja,skill).level)==1+int(quote.count),"P2 quoted levels")
	check(int(store.state.inventory[book])==100-int(quote.cost),"P2 exact book cost")
	check(Quotes.grade_chance(1,4)==1.0 and Quotes.realm_chance(5)==1.0 and Quotes.enhancement_chance(30,20)==1.0,"P2 pity quotes")
	var held=""
	for key in reg.passives:
		if reg.passives[key].ninja_id=="NIN-001" and reg.passive_ledger[key]!="DEV_CANDIDATE":
			held=key
			break
	if held!="":
		ninja.realm=100
		check(not store.upgrade_passive(reg,"NIN-001",held),"P2 HOLD backend no spend")
	print("NARU_WORLD_P2_ORGANIC_HQ ",Village.level(store.state,"BLD-001")," LEVEL ",ninja.level," RYO ",store.state.inventory["RES-001"])

func coverage_checks(reg) -> void:
	var sources={}
	for source in reg.supply:sources[source.resource_id]=true
	for recipe in reg.recipes.values():sources[recipe.output.resource_id]=true
	for quest in reg.quests.values():
		for reward in quest.reward:sources[reward.resource_id]=true
	for stage in reg.stages.values():
		for reward in stage.first_clear_rewards+stage.repeat_rewards:sources[reward.resource_id]=true
	check(sources.size()==reg.resources.size(),"P2 150 resource references")
	for gear in reg.gear_templates.values():
		for item in gear.craft.inputs:check(sources.has(item.resource_id),"gear source "+str(gear.id))
	print("NARU_WORLD_P2_STRUCTURAL_RESOURCES ",sources.size()," GEAR ",reg.gear_templates.size())

func batch_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_progression_p3_ci.json"
	store.new_game(reg)
	store.setup_starter_jobs(reg)
	check(store.construct(reg,"BLD-012"),"P3 farm upgrade")
	check(store.advance_clock(reg,int(store.state.high_water_timestamp)+3600),"P3 natural farm stock")
	check(Village.level(store.state,"BLD-012")==2,"P3 farm level")
	var before=int(store.state.inventory.get("RES-033",0))
	check(store.production(reg,"BLD-012","RCP-001",false,5),"P3 earned finite production")
	check(store.advance_clock(reg,int(store.state.high_water_timestamp)+1800),"P3 production clock")
	check(store.state.building_states["BLD-012"].production.is_empty(),"P3 finite queue completes")
	check(int(store.state.inventory.get("RES-033",0))>=before+5,"P3 five actual outputs")
	var event=store.begin_stage(reg.stages["STG-001"])
	check(event!="","P3 start battle")
	check(store.begin_stage(reg.stages["STG-001"])=="","P3 no concurrent battle")
	var snapshot=store.export_save()
	check(store.import_save(reg,snapshot),"P3 interrupted import")
	var before_invalid=store.export_save()
	check(not store.import_save(reg,"{invalid") and store.export_save()==before_invalid,"P3 malformed import is rejected without mutating progress")
	check(store.state.ledger[event].status=="interrupted","P3 interrupted ledger settled")
	var stamina=int(store.state.stamina)
	check(not store.recover_interrupted(reg) and int(store.state.stamina)==stamina,"P3 refund not repeated")
	check(Guard.valid(reg,store.state),"P3 natural save")
	# Deliberate fixture for all template instantiation and special transaction coverage.
	for id in reg.ninjas:
		if not store.state.owned.has(id):store.grant(reg,id)
	check(store.state.owned.size()==144,"P3 144 owned fixture")
	for resource in reg.resources:store.state.inventory[resource]=100000
	for id in ["BLD-017","BLD-019","BLD-026"]:store.state.building_states[id].level=10
	var crafted=0
	for id in reg.gear_templates:
		var item=store.craft_gear(reg,id)
		if item!="":crafted+=1
	check(crafted==reg.gear_templates.size() and crafted==160,"P3 160 gear craft transactions fixture")
	var n=store.state.owned["NIN-001"]
	n.shards=10000
	for i in range(14):check(store.raise_star(reg,"NIN-001"),"P3 star step "+str(i))
	check(int(n.stars)==15 and not store.raise_star(reg,"NIN-001"),"P3 star cap")
	for id in reg.contracts:
		check(store.make_contract(reg,id),"P3 contract "+str(id))
		check(store.train_contract(id,5),"P3 contract batch "+str(id))
		check(int(store.state.summon_contracts[id].level)==6,"P3 contract level "+str(id))
	for id in reg.beasts:
		store.state.beasts[id]={"host":"","level":1,"xp":0}
		check(store.train_beast(reg,id,10),"P3 beast batch "+str(id))
		check(int(store.state.beasts[id].level)>1,"P3 beast level "+str(id))
	print("NARU_WORLD_P3_FIXTURE ninja=",store.state.owned.size()," gear=",crafted," contracts=",store.state.summon_contracts.size()," beasts=",store.state.beasts.size())

func p4_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_progression_p4_ci.json"
	store.new_game(reg)
	check(store.craft_gear(reg,"EQ-001-Q1",true)=="","P4 starter HQ gate")
	store.setup_starter_jobs(reg)
	check(store.construct(reg,"BLD-001"),"P4 HQ build")
	check(store.advance_clock(reg,int(store.state.high_water_timestamp)+3600),"P4 natural economy")
	var before=int(store.state.inventory["RES-001"])
	var gear=store.craft_gear(reg,"EQ-001-Q1",true)
	check(gear!="" and int(store.state.inventory["RES-001"])==before-180,"P4 earned starter gear")
	if gear!="":
		check(int(store.state.gear_instances[gear].quality)==1 and store.equip_gear(reg,"NIN-001",gear),"P4 fixed Q1 equip")
	check(store.craft_gear(reg,"EQ-001-Q2",true)=="","P4 no high tier bypass")
	check(not store.exchange_shards("NIN-001",1),"P4 shard gate")
	# Market fixture for same-stock-boundary quote; no positive round trip at any tested volume.
	var world=preload("res://game/world_service.gd")
	for qty in [1,10,100]:
		var stock=store.state.faction_states["FAC-001"].stock
		var initial=int(stock.get("RES-006",0))
		var buy=world.quote_trade(reg,store.state,"FAC-001","RES-006",qty,true)
		stock["RES-006"]=initial-qty
		var sell=world.quote_trade(reg,store.state,"FAC-001","RES-006",qty,false)
		check(buy>=sell,"P4 no reversal profit "+str(qty))
		stock["RES-006"]=initial
	# Explicit progression fixture; not evidence of naturally reaching HQ5 or harvest gate.
	store.state.building_states["BLD-001"].level=5
	store.state.building_states["BLD-009"].level=1
	store.state.inventory["RES-134"]=10
	var shards=int(store.state.owned["NIN-001"].shards)
	check(store.exchange_shards("NIN-001",5),"P4 targeted exchange")
	check(int(store.state.owned["NIN-001"].shards)==shards+5 and int(store.state.inventory["RES-134"])==0,"P4 shard exact cost")
	check(not store.exchange_shards("NIN-001",1),"P4 no free shard")
	check(not store.harvest_territory(reg,"TER-057","RES-095"),"P4 unowned harvest")
	store.state.territory_states["TER-057"].owner="FAC-009"
	store.state.building_states["BLD-019"].level=6
	check(store.assign_job(reg,"NIN-005","BLD-019","JOB-10"),"P4 workshop crew")
	var old=int(store.state.inventory.get("RES-095",0))
	check(store.harvest_territory(reg,"TER-057","RES-095"),"P4 supplemental harvest")
	check(int(store.state.inventory.get("RES-095",0))==old+1,"P4 exact harvest")
	check(not store.harvest_territory(reg,"TER-057","RES-095"),"P4 cooldown")
	check(not store.harvest_territory(reg,"TER-058","RES-006"),"P4 no raw double harvest")
	check(not store.beast_capture_ready(reg,"NIN-001","BIJ-1"),"P4 beast gate")
	check(not store.beast_bind_ready(reg,"NIN-001","BIJ-1"),"P4 no uncaptured beast bind")
	check(Guard.valid(reg,store.state),"P4 save valid")
	print("NARU_WORLD_P4_TRANSACTIONS_PASS")

func p5_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_progression_p5_ci.json"
	store.new_game(reg)
	check(store.merchant_quote(reg,"RES-006").is_empty(),"P5 merchant hall gate")
	# Scoped capacity/limit fixture; not organic proof.
	store.state.building_states["BLD-021"].level=1
	store.state.building_states["BLD-001"].level=11
	var cap=Village.capacity(store.state,"RES-006")
	store.state.inventory["RES-006"]=cap
	var q=store.merchant_quote(reg,"RES-006")
	var ryo=int(store.state.inventory["RES-001"])
	check(store.fulfill_merchant_order(reg,"RES-006"),"P5 merchant first")
	check(int(store.state.inventory["RES-001"])==ryo+int(q.total) and int(store.state.inventory["RES-006"])==cap-int(q.qty),"P5 merchant exact exchange")
	check(store.fulfill_merchant_order(reg,"RES-006"),"P5 merchant second")
	check(not store.fulfill_merchant_order(reg,"RES-006"),"P5 reserve floor")
	store.state.inventory["RES-009"]=cap
	check(store.fulfill_merchant_order(reg,"RES-009"),"P5 merchant third")
	check(not store.fulfill_merchant_order(reg,"RES-009"),"P5 daily limit")
	check(store.advance_clock(reg,int(store.state.high_water_timestamp)+86400),"P5 day advance")
	check(store.fulfill_merchant_order(reg,"RES-009"),"P5 next day order")
	check(store.buy_training_scrolls("RES-116",50),"P5 bulk scroll purchase")
	store.state.building_states["BLD-003"].level=1
	store.state.inventory["RES-118"]=20
	check(store.train_stat(reg,"NIN-001","strength",5),"P5 stat batch")
	check(float(store.state.owned["NIN-001"].training.strength)>=5,"P5 stat gain")
	check(Guard.valid(reg,store.state),"P5 new save compatible")
	var invalid=store.state.duplicate(true)
	invalid.merchant_orders.used=4
	check(not Guard.valid(reg,invalid),"P5 rejects invalid merchant count")
	print("NARU_WORLD_P5_TRANSACTIONS_PASS")

func full_recipe_fixture(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_recipe_full_p5.json"
	store.new_game(reg)
	for resource in reg.resources:store.state.inventory[resource]=10000
	store.state.building_states["BLD-001"].level=15
	var assigned={}
	var index=0
	var ninjas=reg.ninjas.keys()
	for recipe in reg.recipes.values():
		var building=str(recipe.building_id)
		if assigned.has(building):continue
		store.state.building_states[building].level=9
		var ninja=str(ninjas[index])
		index+=1
		if not store.state.owned.has(ninja):store.grant(reg,ninja)
		check(store.assign_job(reg,ninja,building,Village.specialty(building)),"P5 recipe worker "+building)
		assigned[building]=true
	var count=0
	for recipe in reg.recipes.values():
		var building=str(recipe.building_id)
		var resource=str(recipe.output.resource_id)
		var before=int(store.state.inventory.get(resource,0))
		if not store.production(reg,building,str(recipe.id),false):
			check(false,"P5 recipe enqueue "+str(recipe.id))
			continue
		store.advance_clock(reg,int(store.state.high_water_timestamp)+600)
		var settled=store.state.building_states[building].production.is_empty() and int(store.state.inventory.get(resource,0))>before
		check(settled,"P5 recipe settle "+str(recipe.id))
		if settled:count+=1
	check(count==63,"P5 all recipes real transactions fixture")
	check(Guard.valid(reg,store.state),"P5 recipe fixture save")
	print("NARU_WORLD_P5_RECIPE_FIXTURE ",count,"/63")

func beast_capture_fixture(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_beast_full_p5.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(store.save_path+suffix):DirAccess.remove_absolute(store.save_path+suffix)
	store.new_game(reg)
	store.state.building_states["BLD-001"].level=15
	store.state.building_states["BLD-027"].level=1
	store.state.inventory["RES-100"]=1000
	var veteran=store.state.owned["NIN-001"]
	veteran.realm=14
	veteran.level=280
	veteran.permanent={"strength":100000,"vitality":100000,"intellect":100000,"spirit":100000,"agility":100000}
	var captured=0
	var bound=0
	for beast_id in reg.beasts:
		var req=reg.beasts[beast_id].capture_requires
		var event_id=store.begin_beast_capture(reg,"NIN-001",beast_id)
		check(not event_id.is_empty(),"P9 reserve capture seals "+str(beast_id))
		if event_id.is_empty():continue
		var encounter=store.state.duplicate(true)
		encounter.team=["NIN-001"]
		var stage={"id":"CAPTURE-"+str(beast_id),"name_vi":"Thu phục • "+str(reg.beasts[beast_id].name),"enemy_ids":[],"beast_id":beast_id,"beast_level":int(req.realm)*20+10,"map_profile":str(reg.combat_v3.default_map)}
		var sim=preload("res://game/combat.gd").new()
		sim.setup(reg,encounter,stage,4100+captured)
		for tick in range(24000):
			sim.tick(0.05)
			if not sim.outcome.is_empty():break
		var won=sim.outcome=="win"
		check(won,"P9 shared combat capture "+str(beast_id))
		check(store.finish_beast_capture(reg,event_id,won),"P9 capture result commits "+str(beast_id))
		if not won:continue
		captured+=1
		check(store.begin_beast_capture(reg,"NIN-001",beast_id).is_empty(),"P9 captured beast cannot be recaptured "+str(beast_id))
		for host in reg.beasts[beast_id].compatibility.preferred_host_ids:
			if not store.state.owned.has(host):store.grant(reg,host)
			if store.bind_beast(reg,host,beast_id):
				bound+=1
				break
		check(str(store.state.beasts[beast_id].host)!="","P9 compatible bind "+str(beast_id))
		check(store.train_beast(reg,beast_id),"P9 train captured "+str(beast_id))
	check(captured==9 and bound==9,"P9 capture and bind all fixture")
	check(Guard.valid(reg,store.state),"P9 beast fixture save")
	var loaded=Store.new()
	loaded.save_path=store.save_path
	loaded.load_or_new(reg)
	check(loaded.state.beasts.size()==9,"P9 all nine captured beasts survive reload")
	for beast_id in reg.beasts:
		check(not str(loaded.state.beasts.get(beast_id,{}).get("host","" )).is_empty(),"P9 linked beast survives reload "+str(beast_id))
	print("NARU_WORLD_P9_CAPTURE_ROSTER battles=",captured," captured=",captured," bound=",bound," reload=",loaded.state.beasts.size())

func beast_capture_battle_fixture(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_beast_battle_ci.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(store.save_path+suffix):DirAccess.remove_absolute(store.save_path+suffix)
	store.new_game(reg)
	store.state.building_states["BLD-027"].level=1
	var ninja=store.state.owned["NIN-001"]
	ninja.realm=14
	ninja.level=280
	ninja.permanent={"strength":100000,"vitality":100000,"intellect":100000,"spirit":100000,"agility":100000}
	var beast_id="BIJ-1"
	var req=reg.beasts[beast_id].capture_requires
	store.state.inventory[req.seal_resource]=int(req.seal_qty)
	var event=store.begin_beast_capture(reg,"NIN-001",beast_id)
	check(not event.is_empty() and int(store.state.inventory[req.seal_resource])==0,"P9 capture battle reserves seals once")
	check(Guard.valid(reg,store.state),"P9 started capture save valid")
	check(store.begin_beast_capture(reg,"NIN-001",beast_id).is_empty(),"P9 capture refuses a concurrent battle")
	var encounter=store.state.duplicate(true)
	encounter.team=["NIN-001"]
	var stage={"id":"CAPTURE-"+beast_id,"name_vi":"Thu phục","enemy_ids":[],"beast_id":beast_id,"beast_level":int(req.realm)*20+10,"map_profile":str(reg.combat_v3.default_map)}
	var sim=preload("res://game/combat.gd").new()
	sim.setup(reg,encounter,stage,42)
	for tick in range(24000):
		sim.tick(0.05)
		if not sim.outcome.is_empty():break
	var beast_actor={}
	for actor in sim.actors:
		if actor.get("beast",false):beast_actor=actor
	print("NARU_WORLD_P9_CAPTURE_ACTORS count=",sim.actors.size()," id=",beast_actor.get("id","")," beast=",beast_actor.get("beast",false))
	check(sim.actors.size()>=2 and beast_actor.get("beast",false),"P9 visible capture encounter uses the actual beast combat kit")
	check(sim.outcome=="win","P9 focused capture battle wins with eligible veteran")
	check(store.finish_beast_capture(reg,event,sim.outcome=="win"),"P9 capture battle commits result")
	check(store.state.beasts.has(beast_id) and store.state.ledger[event].status=="win","P9 captured beast persisted")
	check(Guard.valid(reg,store.state),"P9 completed capture save valid")
	check(not store.finish_beast_capture(reg,event,true),"P9 capture reward commits once")
	var reload=Store.new()
	reload.save_path=store.save_path
	reload.load_or_new(reg)
	check(reload.state.beasts.has(beast_id),"P9 captured beast survives reload")
	var pending=Store.new()
	pending.save_path="user://world_beast_interrupted_ci.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(pending.save_path+suffix):DirAccess.remove_absolute(pending.save_path+suffix)
	pending.new_game(reg)
	pending.state.building_states["BLD-027"].level=1
	pending.state.owned["NIN-001"].realm=14
	pending.state.inventory[req.seal_resource]=int(req.seal_qty)
	var reserved=pending.begin_beast_capture(reg,"NIN-001",beast_id)
	var interrupted=Store.new()
	interrupted.save_path=pending.save_path
	interrupted.load_or_new(reg)
	check(not reserved.is_empty() and interrupted.state.ledger[reserved].status=="interrupted","P9 interrupted capture is recovered")
	check(int(interrupted.state.inventory[req.seal_resource])==int(req.seal_qty),"P9 interrupted capture refunds reserved seals")
	check(Guard.valid(reg,interrupted.state),"P9 recovered capture save valid")
	print("NARU_WORLD_P9_CAPTURE_BATTLE win=1 interrupted_refund=1")

func review_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_review_p5_ci.json"
	store.new_game(reg)
	store.rng.seed=12345
	check(store.save_now(),"review seed save")
	check(str(store.state.rng_seed)==str(store.rng.seed),"review seed persisted")
	var raw=store.export_save()
	var loaded=Store.new()
	loaded.save_path=store.save_path
	loaded.load_or_new(reg)
	check(loaded.rng.seed==store.rng.seed and loaded.rng.state==store.rng.state,"review RNG reload")
	var next=store.rng.randi()
	check(loaded.rng.randi()==next,"review RNG reproducible")
	check(loaded.import_save(reg,raw),"review RNG import")
	var content=preload("res://game/content_service.gd")
	var cap=Rewards.capacity(store.state,"RES-001")
	store.state.inventory["RES-001"]=cap
	check(store.start_mission(reg,"NIN-001","RES-001",true),"review full wallet mission")
	content.step(store.state,1000)
	check(int(store.state.inventory["RES-001"])==cap and int(store.state.missions["NIN-001"].remaining)==0,"review currency cap waits")
	store.state.inventory["RES-001"]=cap-1000
	content.step(store.state,1)
	check(int(store.state.inventory["RES-001"])>cap-1000 and int(store.state.inventory["RES-001"])<=cap,"review mission resumes")
	print("NARU_WORLD_REVIEW_PASS")

func p6_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_p6_ci.json"
	store.new_game(reg)
	var recovery=Store.new()
	recovery.save_path="user://world_p6_recovery_ci.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(recovery.save_path+suffix):DirAccess.remove_absolute(recovery.save_path+suffix)
	recovery.new_game(reg)
	recovery.state.inventory["RES-001"]=1234
	check(recovery.save_now(),"P6 recovery source save")
	var recovery_json=FileAccess.get_file_as_string(recovery.save_path)
	var backup=FileAccess.open(recovery.save_path+".bak",FileAccess.WRITE)
	backup.store_string(recovery_json)
	backup.close()
	var broken=FileAccess.open(recovery.save_path,FileAccess.WRITE)
	broken.store_string("{invalid")
	broken.close()
	var restored=Store.new()
	restored.save_path=recovery.save_path
	restored.load_or_new(reg)
	check(restored.load_notice=="Đã phục hồi từ bản dự phòng." and int(restored.state.inventory["RES-001"])==1234 and Guard.valid(reg,restored.state),"P6 malformed primary restores valid backup without losing progress")
	var guide=preload("res://game/resource_guide.gd")
	var plan=guide.plan(reg,{"RES-110":1,"RES-111":1},{})
	check(int(plan.orders.get("RCP-051",0))==2,"P6 shared intermediate exact requirement")
	check(plan.raw.has("RES-011"),"P6 underlying raw dependency")
	var preview=store.player_preview(reg,"NIN-001")
	check(preview.has("hp") and preview.has("natk"),"P6 shared snapshot")
	store.state.owned["NIN-001"].stars=5
	var expected=preload("res://game/combat_stat_snapshot.gd").snapshot(reg,reg.ninjas["NIN-001"],1,int(store.state.owned["NIN-001"].quality),{},store.state.owned["NIN-001"],{},true).stats
	check(is_equal_approx(float(store.player_preview(reg,"NIN-001").hp),float(expected.hp)),"P6 exact star snapshot")
	check(store.xp_to_cap("NIN-001")>0,"P6 XP quote")
	check(store.beast_capture_reason(reg,"NIN-001","BIJ-1")!="","P6 beast gate reason")
	store.state.building_states["BLD-026"].level=1
	store.state.inventory["RES-148"]=10
	check(store.make_contract(reg,"SUM-001"),"P6 contract create")
	check(store.assign_contract("SUM-001","NIN-001"),"P6 contract assign")
	check(store.unassign_contract("SUM-001") and store.assign_contract("SUM-001","NIN-003"),"P6 reassign contract")
	store.state.inventory["RES-116"]=100
	var q=store.training_scroll_quote(reg,"NIN-001","RES-116")
	check(int(q.qty)>0 and store.train_to_cap(reg,"NIN-001","RES-116"),"P6 bounded scroll transaction fixture")
	check(int(store.state.inventory["RES-116"])==100-int(q.qty),"P6 exact scroll debit")
	var context=preload("res://game/world_combat_context.gd")
	check(int(context.progress(store.state,"NIN-003").contract_level)==1,"P6 linked summon progression")
	check(Guard.valid(reg,store.state),"P6 save valid")
	print("NARU_WORLD_P6_TRANSACTIONS_PASS")

func defended_capture_fixture(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_p6_defended.json"
	store.new_game(reg)
	# Explicit strong roster and disputed border fixture; actual faction defenders and transaction.
	for id in store.state.team:
		var n=store.state.owned[id]
		n.level=280
		n.realm=14
		n.permanent={"strength":100000,"vitality":100000,"intellect":100000,"spirit":100000,"agility":100000}
	var target="TER-057"
	var enemy="FAC-001"
	store.state.territory_states[target].owner=enemy
	check(not reg.factions[enemy].teams.is_empty(),"P6 real faction defender teams")
	check(store.travel_to(reg,target),"P6 defended travel")
	store.advance_clock(reg,int(store.state.high_water_timestamp)+130)
	check(not store.capture_territory(reg,target),"P6 cannot capture without war")
	check(store.diplomatic_action(reg,enemy,"war"),"P6 declare war")
	check(store.capture_territory(reg,target),"P6 defended combat resolved")
	check(store.state.territory_states[target].owner=="FAC-009","P6 defended capture win")
	check(Guard.valid(reg,store.state),"P6 defended save")
	print("NARU_WORLD_P6_DEFENDED_FIXTURE ",store.state.territory_states[target].owner)

func p7_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_p7_ci.json"
	store.new_game(reg)
	var initial=int(store.state.stamina)
	var event=store.begin_stage(reg.stages["STG-001"])
	check(event!="" and store.interrupt_stage(reg,event),"P7 watchdog refund")
	check(int(store.state.stamina)==initial and not store.interrupt_stage(reg,event),"P7 refund once")
	check(not store.finish_stage(reg,reg.stages["STG-001"],event,true,{}),"P7 interrupted cannot reward")
	var q=store.breakthrough_quote("NIN-001")
	check(not q.ready and int(q.missing)>=0,"P7 breakthrough quote")
	store.state.building_states["BLD-001"].level=5
	store.state.building_states["BLD-009"].level=1
	var roster=["NIN-001","NIN-003"]
	for id in roster:
		store.state.owned[id].level=20
		store.state.owned[id].permanent={"strength":100000,"vitality":100000,"intellect":100000,"spirit":100000,"agility":100000}
	var before=int(store.state.inventory.get("RES-128",0))
	check(int(store.resource_trial_batch(reg,"RES-128",["NIN-001","NIN-001"]).attempts)==0,"P7 duplicate trial rejected")
	var trial=store.resource_trial_batch(reg,"RES-128",roster)
	check(int(trial.attempts)==2 and int(trial.wins)==2,"P7 actual two duels fixture")
	check(int(store.state.inventory.get("RES-128",0))==before+int(trial.earned),"P7 exact trial rewards")
	check(int(store.resource_trial_batch(reg,"RES-128",roster).attempts)==0,"P7 per-ninja cooldown")
	check(Guard.valid(reg,store.state),"P7 save guard")
	print("NARU_WORLD_P7_TRANSACTIONS_PASS")

func p7r_checks(reg) -> void:
	var store=Store.new()
	store.save_path="user://world_p7r_roundtrip.json"
	store.new_game(reg)
	store.state.inventory["RES-001"]=123456789012
	store.state.owned["NIN-001"].permanent={"strength":0.12345678901234567,"intellect":1.00000000000001}
	check(store.save_now(),"P7R full precision write")
	var parsed=JSON.parse_string(FileAccess.get_file_as_string(store.save_path))
	check(Guard.valid(reg,parsed),"P7R primary file guard")
	var loaded=Store.new()
	loaded.save_path=store.save_path
	loaded.load_or_new(reg)
	check(loaded.load_notice=="" and Guard.valid(reg,loaded.state),"P7R no fallback")
	check(int(loaded.state.inventory["RES-001"])==123456789012,"P7R exact integer")
	check(absf(float(loaded.state.owned["NIN-001"].permanent.strength)-0.12345678901234567)<1e-15,"P7R fractional precision")
	check(loaded.rng.state==store.rng.state and loaded.rng.seed==store.rng.seed,"P7R exact RNG")
	check(store.beast_bind_reason(reg,"NIN-001","BIJ-1")=="Không tương thích","P7R incompatible host")
	check(store.beast_bind_reason(reg,"NIN-024","BIJ-1")=="Chưa chiêu mộ chủ thể","P7R missing compatible host")
	print("NARU_WORLD_P7R_TRANSACTIONS_PASS")
