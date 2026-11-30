extends SceneTree
const Registry=preload("res://game/data_registry.gd")
const Store=preload("res://game/save_store.gd")
const Guard=preload("res://game/save_guard.gd")
var failures=0
func check(ok:bool,message:String)->void:
	if not ok:
		failures+=1
		push_error("E1_FAIL "+message)
func _initialize()->void:
	var reg=Registry.new()
	if not reg.load_all():quit(1);return
	var s=Store.new()
	s.save_path="user://e1_recruit_test.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(s.save_path+suffix):DirAccess.remove_absolute(s.save_path+suffix)
	s.new_game(reg)
	var rows=s.draw_batch(reg,10)
	check(rows.size()==10 and int(s.state.draws)==10 and int(s.state.inventory["RES-002"])==0,"ten pulls atomic")
	if rows.size()==10:check(int(rows[0].quality)>=3,"first pity")
	check(s.state.recruit_history.size()==10,"history persisted")
	check(s.draw_batch(reg,1).is_empty() and int(s.state.draws)==10,"insufficient funds")
	var id="NIN-001"
	var reserve=s.shard_reserve(reg,id)
	s.state.owned[id].shards=int(reserve.reserve)+10
	check(not s.recycle_surplus(reg,id,3),"protected reserve")
	check(s.recycle_surplus(reg,id,2) and int(s.state.owned[id].shards)==int(reserve.reserve),"recycle excess only")
	var target=""
	for n in reg.ninjas:
		if not s.state.owned.has(n):target=n;break
	var q=s.fragment_unlock_quote(reg,target)
	check(not s.unlock_by_fragments(reg,target),"no free unlock")
	# Explicit fixture for HQ and currency, not natural progression evidence.
	s.state.building_states["BLD-001"].level=5
	s.state.building_states["BLD-009"].level=1
	s.state.inventory["RES-134"]=100000
	s.state.inventory["RES-001"]=1000000
	while int(s.fragment_unlock_quote(reg,target).stock)<int(q.need):
		var qty=mini(20,int(q.need)-int(s.fragment_unlock_quote(reg,target).stock))
		if not s.buy_target_fragments(reg,target,qty):check(false,"fragment exchange");break
	var recruit_count_before=int(s.state.daily_counts.get("recruit",0))
	check(s.unlock_by_fragments(reg,target) and s.state.owned.has(target),"fragment unlock")
	check(int(s.state.daily_counts.get("recruit",0))==recruit_count_before+1 and int(s.state.lifetime_counts.get("recruit",0))==recruit_count_before+1,"fragment recruitment counts toward daily quest progress")
	check(not s.unlock_by_fragments(reg,target),"no repeat unlock")
	check(Guard.valid(reg,s.state),"valid save")
	var loaded=Store.new()
	loaded.save_path=s.save_path
	loaded.load_or_new(reg)
	check(loaded.state.recruit_history.size()==10 and loaded.state.owned.has(target),"reload")
	var roster=Store.new()
	roster.save_path="user://naru_roster_reachability_test.json"
	roster.new_game(reg)
	roster.state.building_states["BLD-001"].level=5
	roster.state.building_states["BLD-009"].level=1
	# Controlled currency isolates the target-fragment shop route from long-run economy balance.
	roster.state.inventory["RES-134"]=10000000
	roster.state.inventory["RES-001"]=100000000
	var fragment_purchases=0
	for ninja_id in reg.ninjas:
		if roster.state.owned.has(ninja_id):continue
		var quote=roster.fragment_unlock_quote(reg,ninja_id)
		if quote.is_empty() or not bool(quote.gate):
			check(false,"roster target quote "+str(ninja_id))
			continue
		while int(roster.fragment_unlock_quote(reg,ninja_id).stock)<int(quote.need):
			var quantity=mini(20,int(quote.need)-int(roster.fragment_unlock_quote(reg,ninja_id).stock))
			if not roster.buy_target_fragments(reg,ninja_id,quantity):
				check(false,"roster fragment shop purchase "+str(ninja_id))
				break
			fragment_purchases+=1
		check(roster.unlock_by_fragments(reg,ninja_id),"roster target unlock "+str(ninja_id))
	check(roster.state.owned.size()==144 and Guard.valid(reg,roster.state),"all 144 templates have a valid targeted fragment unlock path")
	print("NARU_RECRUIT_ROSTER_REACHABILITY_FIXTURE ",roster.state.owned.size(),"/144 purchases=",fragment_purchases," controlled_currency=true organic_acquisition=false")
	if failures==0:print("NARU_E1_RECRUIT_PASS")
	quit(0 if failures==0 else 1)
