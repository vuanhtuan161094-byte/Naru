extends SceneTree
# Native-only art review of the existing game. No player save, no reward, no public promotion.
func _initialize() -> void:
	call_deferred("run")

func capture(name_text:String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	var error=image.save_png("res://visual-evidence/"+name_text+".png")
	if error!=OK:push_error("ART_CAPTURE_FAILED "+name_text)
	else:print("ART_CAPTURE_OK ",name_text)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://visual-evidence"))
	var main=load("res://game/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.store.save_path="user://visual_review_isolated.json"
	main.store.new_game(main.reg)
	main.store.rng.seed=42
	main.home_screen()
	await capture("01-village-scene")
	main.growth_screen()
	await capture("02-roster-before")
	var folder="res://art-preview-kits"
	var ids:Array[String]=[]
	var dir=DirAccess.open(folder)
	if dir==null:
		push_error("ART_PREVIEW_NO_KITS")
		quit(2)
		return
	var names=dir.get_files()
	names.sort()
	for file in names:
		if not file.ends_with(".json"):continue
		var id=file.get_basename()
		if not main.art.import_character_overlay(FileAccess.get_file_as_string(folder+"/"+file),id):
			print("ART_PREVIEW_KIT_HOLD ",id," ",main.art.error)
			continue
		# Show the candidate identity in the same existing roster/growth/formation UI.
		# No persistent overwrite or owner acceptance; existing V3/protected art stays untouched.
		var sprite=main.art.texture("characters/"+id+".png")
		if sprite!=null:main.art.textures["portraits/"+id+".png"]=sprite
		ids.append(id)
		print("ART_PREVIEW_KIT_LOADED ",id)
	main.growth_screen()
	await capture("03-roster-same-save-after")
	for id in ids:main.store.grant(main.reg,id)
	main.growth_screen()
	await capture("04-roster-candidate-collection")
	if ids.size()<12:
		push_error("ART_PREVIEW_NEEDS_12_KITS")
		quit(3)
		return
	main.growth_detail("NIN-003")
	await capture("05-sakura-growth")
	main.growth_detail("NIN-014")
	await capture("06-rock-lee-growth")
	main.recruit_screen()
	await capture("07-recruit")
	main.building_screen("BLD-001")
	await capture("08-hq")
	main.start_art_review()
	main.sim.actors.clear()
	main.sim.next_uid=0
	var team:Array[String]=["NIN-003","NIN-005","NIN-007","NIN-013","NIN-014","NIN-020","NIN-021","NIN-022","NIN-024","NIN-027","NIN-028","NIN-041"]
	for i in range(team.size()):
		if not ids.has(team[i]):team[i]=ids[i]
	for i in range(12):
		var id=team[i]
		main.sim.add_actor(id,0 if i<6 else 1,20,int(main.reg.ninjas[id].initial_quality),{},i%6,1.0)
	main.battle_view()
	await capture("09-combat-initial")
	print("ART_PREVIEW_READY ",ids.size()," kits, ",team)
	await create_timer(5.0).timeout
	await capture("10-combat-5s")
	await create_timer(5.0).timeout
	await capture("11-combat-10s")
	await create_timer(10.0).timeout
	var draws:Dictionary={}
	for id in team:draws[id]=main.art.character_clip_draws(id)
	print("ART_PREVIEW_DRAWS ",draws)
	print("ART_PREVIEW_FINISHED")
	quit(0)
