extends Control
const Registry=preload("res://game/data_registry.gd")
const SaveStore=preload("res://game/save_store.gd")
const Combat=preload("res://game/combat.gd")
var reg=Registry.new()
var store=SaveStore.new()
var sim
var battle_stage: Dictionary={}
var event_id=""
var accumulator=0.0
var root: VBoxContainer
var status: Label
var field: Control
const SourcePixelVFX=preload("res://game/source_pixel_vfx.gd")
var source_pixel_vfx:Node2D
var battle_feedback_overlay:Control
var feedback_entries:Array[Dictionary]=[]
var feedback_obstacles:Array[Dictionary]=[]
var vfx_review_actor_seen:Dictionary={}
const VFX_REVIEW_IDS=["NIN-002-S5","NIN-002-S6","NIN-004-S5","NIN-042-S5"]
var log_label: Label
var ult_buttons: Array[Button]=[]
var selected_stage="STG-001"
var clock_accumulator=0.0
var web_qa=false
const ReviewArt=preload("res://game/review_art.gd")
const CombatFeedback=preload("res://game/combat_feedback.gd")
var art=ReviewArt.new()
const VillageMap=preload("res://game/village_map_r11.gd")
var village_map=VillageMap.new()
var art_callback: JavaScriptObject
var auto_art_callback: JavaScriptObject
var save_file_callback: JavaScriptObject
var review_mode=false
var combat_video_mode=false
var beast_capture_mode=false
var beast_capture_id=""
var beast_capture_ninja=""
var internal_tools=false
var private_backdrop: TextureRect
var screen_id="home"
var building_return_screen="home"
var building_return_resource=""
var building_return_beast=""
var building_return_gear_material=""
var resource_detail_selected_id=""
var resource_detail_tab=0
var craft_building_filter=""
var craft_visible_recipe_count=0
var beast_detail_selected_id=""
var gear_material_selected_id=""
var production_screen_mode="center"
var shell: VBoxContainer
var header: HBoxContainer
var navigation: HBoxContainer
var scene_title: Label
var scene_back: Button

var resource_bar: Label
var e4_resource_values: Array[Label]=[]
var e4_section_caption: Label
var paused=false
# Real 1x clock: pacing is controlled by authored engine action timing, not global slow motion.
const BATTLE_TEMPO:float=1.0
var battle_speed=1.0
var battle_previous_positions:Dictionary={}
var battle_clock_started_ms:int=0
var ult_actions: Array[Dictionary]=[]
var battle_cards: Array[Dictionary]=[]
var observation_mode=false
var battle_details=false
var battle_grid=false
var battle_show_skills=true
var battle_skill_toggle:Button
var battle_auto_toggle:Button
var battle_actor_auto_toggle:Button
var battle_ult_styles:Dictionary={}
var battle_actions_panel: ScrollContainer
var battle_dock: PanelContainer
var battle_dock_content: VBoxContainer
var battle_selected_portrait: TextureRect
var battle_skill_info: Label
var battle_state_info: Label
var battle_mini: HBoxContainer
var battle_pause_button: Button
var battle_observe_button: Button
var battle_detail_button: Button
var battle_grid_button: Button
var battle_speed_buttons: Dictionary={}
var battle_team_status: Label
var battle_frame:Dictionary={"zoom":1.0,"shift":Vector2.ZERO}
var fallback_label_offsets:Array[Vector2]=[]
var battle_action_groups: Dictionary={}
const BattleCamera=preload("res://game/battle_camera.gd")
var battle_inspector: Label
var inspected_uid=0
var hud_clock=0.0
var cast_callouts:Array[Label]=[]
var form_actions: Array[Dictionary]=[]
var last_video_ult_tick=-1
var last_private_trace_tick=-1
var qa_clock=0.0
var roster_query=""
var roster_quality=0
var roster_element=""
var roster_era=""
var roster_job=""
var inventory_query=""
var inventory_group="all"
var selected_territory="TER-058"
var selected_slot=0
var formation_query=""
var squad_filter_query=""
var last_reward: Array=[]
var last_growth: Dictionary={}
const Village=preload("res://game/village_service.gd")
const World=preload("res://game/world_service.gd")
const Stats=preload("res://game/stats_service.gd")
const CombatStats=preload("res://game/combat_stat_snapshot.gd")
const Content=preload("res://game/content_service.gd")
const WorldCatalog=preload("res://game/world_content_catalog.gd")
const Projects=preload("res://game/world_economy_projects.gd")
const Activities=preload("res://game/world_activities.gd")
var quest_filter=0
var quest_focus_id=""
var gear_filter_quality=0
var gear_filter_query=""
var gear_filter_ready=false
var gear_detail_return_ninja_id=""
var expedition_filter=0
var production_filter=0
var expedition_query=""
var wiki_category=0
var wiki_query=""
var wiki_page=0
var building_worker_page=0
var building_worker_filter=""
var building_worker_id=""
var building_tab=0
var village_district_index=0
var contract_owner_selected_id=""
var beast_capture_candidate_id=""
var beast_bind_host_id=""
var ninja_detail_tab=0
var detail_ninja_id=""
var world_tab=0
var settings_tab=0
var wiki_stats:Dictionary={}

func _ready() -> void:
	internal_tools="--naru-dev-tools" in OS.get_cmdline_user_args()
	theme=make_theme()
	art.restore()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--art-pack="):
			var path=arg.trim_prefix("--art-pack=")
			if FileAccess.file_exists(path):art.import_text(FileAccess.get_file_as_string(path),false)
	var bg=ColorRect.new()
	bg.color=Color("#101a1a")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	private_backdrop=TextureRect.new()
	private_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	private_backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	private_backdrop.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	private_backdrop.modulate=Color(0.32,0.37,0.37,0.65)
	private_backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(private_backdrop)
	shell=VBoxContainer.new()
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.offset_left=14
	shell.offset_right=-14
	shell.offset_top=10
	shell.offset_bottom=-10
	shell.add_theme_constant_override("separation",8)
	add_child(shell)
	header=HBoxContainer.new()
	shell.add_child(header)
	var brand_box=VBoxContainer.new()
	brand_box.custom_minimum_size.x=210
	header.add_child(brand_box)
	scene_title=label(brand_box,"NARUTO",21)
	scene_title.modulate=Color("#ffc780")
	e4_section_caption=label(brand_box,"LÀNG LÁ",13)
	e4_section_caption.modulate=Color("#b9c5d4")
	resource_bar=label(header,"",13)
	resource_bar.hide()
	for caption in ["RYO","NGỌC","GỖ","ĐÁ","THỂ LỰC"]:
		var chip=PanelContainer.new()
		chip.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		header.add_child(chip)
		var stack=VBoxContainer.new()
		stack.add_theme_constant_override("separation",1)
		chip.add_child(stack)
		label(stack,caption,12).modulate=Color("#aab9c9")
		var amount=label(stack,"0",19)
		amount.modulate=Color("#ffe2b5")
		e4_resource_values.append(amount)
	navigation=HBoxContainer.new()
	navigation.add_theme_constant_override("separation",5)
	shell.add_child(navigation)
	for item in [["Hành trình",journey_screen],["Làng",menu],["Ninja",ninja_hub],["Phiêu lưu",adventure_hub],["Nhẫn giới",world_screen],["Kho",inventory_screen],["Cài đặt",settings_screen]]:
		var nav_button=button(navigation,item[0],item[1])
		nav_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		nav_button.custom_minimum_size=Vector2(66,36)
		nav_button.add_theme_font_size_override("font_size",15)
	scene_back=button(header,"‹ Làng Lá",menu)
	scene_back.custom_minimum_size=Vector2(112,36)
	root=VBoxContainer.new()
	root.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation",8)
	shell.add_child(root)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	shell.move_child(navigation,shell.get_child_count()-1)
	# Owner-approved public build includes the exact verified pack in the PCK.
	var pack_path="res://assets/public/naru-art.json"
	if FileAccess.file_exists(pack_path) or OS.has_feature("public_art"):
		if not FileAccess.file_exists(pack_path) or not art.import_text(FileAccess.get_file_as_string(pack_path),false) or art.textures.size()!=224:
			navigation.hide()
			header.hide()
			label(root,"Lỗi nạp mỹ thuật bản Web. Hãy tải lại trang. "+art.error)
			push_error("NARU_PUBLIC_ART_FAIL "+art.error)
			return
		art.source_label="MỸ THUẬT TÍCH HỢP • "+str(art.textures.size())+" ảnh"
		print("NARU_PUBLIC_ART_READY ",art.textures.size())
		# Load only complete, validated per-character overlays when the binary is actually present.
		for overlay_id in ["NIN-001","NIN-002"]:
			var overlay_path="res://assets/production/r13/"+overlay_id+".json"
			if FileAccess.file_exists(overlay_path):
				if art.import_character_overlay(FileAccess.get_file_as_string(overlay_path),overlay_id):
					print("NARU_CHARACTER_OVERLAY_READY ",overlay_id)
				else:
					push_warning("NARU_CHARACTER_OVERLAY_HOLD "+overlay_id+": "+art.error)
		# The release must contain the exact approved Sasuke kit, not a fallback.
		if OS.has_feature("public_art") and not art.character_overlays.has("NIN-002"):
			navigation.hide()
			header.hide()
			label(root,"Lỗi nạp bộ Sasuke V3. Hãy tải lại trang.")
			push_error("NARU_PUBLIC_ART_FAIL Sasuke V3 missing")
			return
		if OS.has_feature("web"):JavaScriptBridge.eval("window.naruPublicArtCount="+str(art.textures.size()))
	if not ("--smoke" in OS.get_cmdline_user_args()) and not (OS.has_feature("web") and bool(JavaScriptBridge.eval("new URLSearchParams(location.search).has(\'qa\')"))):art.restore_overlays()
	if not reg.load_all():
		label(root,"Lỗi dữ liệu: "+str(reg.errors))
		return
	if OS.has_feature("web"):
		web_qa=bool(JavaScriptBridge.eval("new URLSearchParams(location.search).has('qa')"))
		internal_tools=internal_tools or web_qa
		if web_qa:
			store.save_path="user://naru_ui_qa.json"
			store.new_game(reg)
			store.rng.seed=42
		else:store.load_or_new(reg)
	else:
		if "--e4-capture" in OS.get_cmdline_user_args():
			store.save_path="user://naru_e4_capture.json"
			store.new_game(reg)
			store.rng.seed=42
		else:store.load_or_new(reg)
	if "--smoke" in OS.get_cmdline_user_args():
		if art.enabled:
			var coverage=art.product_coverage()
			if coverage.renderable_ninjas!=144 or coverage.renderable_portraits!=144:
				push_error("NARU_STATIC_ROSTER_FAIL "+str(coverage))
				get_tree().quit(1)
				return
			print("NARU_STATIC_ROSTER_COVERAGE ",coverage.renderable_ninjas," ",coverage.renderable_portraits)
		print("NARU_REGISTRY_OK ",reg.ninjas.size()," ",reg.skills.size()," ",reg.stages.size())
		get_tree().quit()
		return
	store.advance_clock(reg,int(Time.get_unix_time_from_system()))
	apply_settings()
	# The village is the playable navigation center on every platform; the
	# journey board remains one tap away from its "Việc tiếp theo" action.
	menu(store.load_notice)
	if "--e4-capture" in OS.get_cmdline_user_args():
		call_deferred("e4_capture_screens")
		return
	if "--combat-video" in OS.get_cmdline_user_args():
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--d2-pack="):
				if not art.load_d2_pack(arg.trim_prefix("--d2-pack=")):
					push_error("NARU_D2_PACK_FAIL")
					get_tree().quit(3)
					return
		if "--private-capture" in OS.get_cmdline_user_args():
			if not art.enabled or art.textures.size()<224:
				push_error("NARU_PRIVATE_CAPTURE_FAIL missing P3 art pack")
				get_tree().quit(2)
				return
			for id in ["NIN-041","NIN-042","NIN-043","NIN-004","NIN-060","NIN-093","NIN-001","NIN-002","NIN-003","NIN-016","NIN-070","NIN-068"]:
				if art.texture("characters/"+id+".png")==null:
					push_error("NARU_PRIVATE_CAPTURE_FAIL missing "+id)
					get_tree().quit(2)
					return
			print("NARU_PRIVATE_CAPTURE_ART_READY ",art.textures.size()," textures, 12 character identities")
			start_art_review()
			print("NARU_VIDEO_BATTLE_REVIEW ",sim.actors.size()," actors")
		else:
			if not setup_combat_video_profile():
				push_error("NARU_VIDEO_PROFILE_FAIL")
				get_tree().quit(4)
				return
			combat_video_mode=true
			start_battle(reg.stages["STG-101"])
			if sim==null:
				push_error("NARU_VIDEO_BATTLE_FAIL stage=STG-101")
				get_tree().quit(5)
				return
			print("NARU_VIDEO_BATTLE stage=",selected_stage," players=",sim.primary_alive(0).size()," enemies=",sim.primary_alive(1).size()," actors=",sim.actors.size())
		return
	if OS.has_feature("web") and not web_qa and art.textures.is_empty():call_deferred("try_local_art_pack")
	if web_qa:
		JavaScriptBridge.eval("window.naruReady=true")
		call_deferred("web_probe")

func e4_capture_screens()->void:
	var folder=ProjectSettings.globalize_path("res://e4-evidence")
	DirAccess.make_dir_recursive_absolute(folder)
	var id=str(store.state.owned.keys()[0])
	var screens:Array=[
		["01-journey",journey_screen],["02-village",home_screen],
		["03-ninja",growth_screen],["04-growth",func():growth_detail(id)],
		["04-power-attributes",func():detail_ninja_id=id;ninja_detail_tab=2;growth_detail(id)],
		["05-skills",func():skill_screen(id)],["06-equipment",func():ninja_gear_screen(id)],
		["07-recruit",recruit_screen],["08-formation",roster],
		["09-inventory",inventory_screen],["10-adventure",adventure_hub],
		["11-story",campaign],["12-expeditions",expedition_screen],
		["13-quests",quest_screen],["14-world",world_screen],
		["15-settings",settings_screen]]
	for building_id in reg.buildings:
		var key=str(building_id)
		screens.append(["building-"+key,func():building_screen(key)])
	for item in screens:
		item[1].call()
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image=get_viewport().get_texture().get_image()
		var code=image.save_png(folder+"/"+str(item[0])+".png")
		if code!=OK:
			push_error("E4_CAPTURE_FAIL "+str(item[0]))
			get_tree().quit(2)
			return
		print("E4_CAPTURE_OK ",item[0]," ",image.get_size())
	# Capture unlocked views on the isolated QA save only; do not change player progression.
	for key in store.state.building_states:
		store.state.building_states[key].level=maxi(1,int(reg.buildings[key].unlock_hq))
	store.state.building_states["BLD-001"].level=100
	for building_id in reg.buildings:
		var key=str(building_id)
		for tab_index in range(3):
			building_worker_id=key
			building_tab=tab_index
			building_screen(key)
			await get_tree().process_frame
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var name_text="unlocked-"+key+"-tab-"+str(tab_index)
			var code=get_viewport().get_texture().get_image().save_png(folder+"/"+name_text+".png")
			if code!=OK:
				push_error("E4_CAPTURE_FAIL "+name_text)
				get_tree().quit(2)
				return
			print("E4_CAPTURE_OK ",name_text)
	print("E4_CAPTURE_COMPLETE ",screens.size()+reg.buildings.size()*3)
	get_tree().quit()

func clear() -> void:
	for c in root.get_children():
		root.remove_child(c)
		c.queue_free()

# Shared product header: uses private authored images when present, without changing gameplay.
func product_art_header(parent: Node,path: String,title_text: String,subtitle: String,extent: int) -> VBoxContainer:
	var frame=PanelContainer.new()
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel",combat_panel(Color("#202b36"),Color("#65738a"),8))
	parent.add_child(frame)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	frame.add_child(row)
	var tex=art.texture(path)
	if tex!=null:
		var portrait=TextureRect.new()
		portrait.texture=tex
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size=Vector2(extent,extent)
		portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
		row.add_child(portrait)
	var info=VBoxContainer.new()
	info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	info.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_child(info)
	label(info,title_text,30).modulate=Color("#ffdb9d")
	var sub=label(info,subtitle,16)
	sub.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return info

func ninja_feature_layout(id:String,title_text:String,subtitle:String) -> Dictionary:
	var body=HBoxContainer.new()
	body.name="NinjaFeatureLayout"
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",16)
	root.add_child(body)
	var stage=PanelContainer.new()
	stage.name="NinjaPortraitStage"
	stage.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.27,260,350)
	stage.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stage.add_theme_stylebox_override("panel",combat_panel(Color(0.055,0.085,0.09,0.84),Color("#b89962"),14))
	body.add_child(stage)
	var hero=VBoxContainer.new()
	hero.alignment=BoxContainer.ALIGNMENT_CENTER
	hero.add_theme_constant_override("separation",7)
	stage.add_child(hero)
	var section=label(hero,title_text,15)
	section.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	section.modulate=Color("#e9c477")
	var portrait=TextureRect.new()
	portrait.texture=art.texture("portraits/"+id+".png")
	if portrait.texture==null:portrait.texture=art.texture("characters/"+id+".png")
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.custom_minimum_size.y=240
	portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL
	portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hero.add_child(portrait)
	var name_label=label(hero,str(reg.ninjas[id].name_vi),23)
	name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	name_label.modulate=quality_color(int(store.state.owned[id].quality))
	var p=store.state.owned[id]
	var status_line=label(hero,"Cấp %d • Phẩm %d • Cảnh %d" % [int(p.level),int(p.quality),int(p.realm)],15)
	status_line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var detail=label(hero,subtitle,15)
	detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var content=VBoxContainer.new()
	content.name="NinjaFeatureContent"
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",8)
	body.add_child(content)
	return {"body":body,"hero":hero,"content":content}

func e4_metric_grid(parent:Node,items:Array,columns:int=4)->void:
	var grid=GridContainer.new()
	grid.columns=columns
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(grid)
	for item in items:
		var panel=PanelContainer.new()
		panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		panel.add_theme_stylebox_override("panel",combat_panel(Color("#202c39"),Color("#596b80"),8))
		grid.add_child(panel)
		var stack=VBoxContainer.new()
		panel.add_child(stack)
		label(stack,str(item[0]),14).modulate=Color("#b4c2d3")
		label(stack,str(item[1]),24).modulate=Color("#ffe0a8")

func label(parent: Node,value: String,size: int=22) -> Label:
	var l=Label.new()
	l.text=value
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	l.tooltip_text=value
	l.add_theme_font_size_override("font_size",size)
	if parent is HBoxContainer or parent is GridContainer:
		l.custom_minimum_size.x=clampf(ThemeDB.fallback_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,45,320)
	parent.add_child(l)
	return l

func button(parent: Node,title: String,fn: Callable) -> Button:
	var b=Button.new()
	b.text=title
	var max_width=190.0 if parent is GridContainer else 260.0
	var measured=0.0
	for line in title.split("\n"):measured=maxf(measured,ThemeDB.fallback_font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+24)
	b.custom_minimum_size=Vector2(clampf(measured,76,max_width),44)
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tooltip_text=title
	b.pressed.connect(fn)
	parent.add_child(b)
	return b

func relation_label(state:String) -> String:
	match state:
		"war":return "Chiến tranh"
		"trade":return "Thương mại"
		"allied":return "Đồng minh"
		"neutral":return "Trung lập"
		_:return "Không rõ"

func element_display_name(element:String) -> String:
	var names={"neutral":"Không thuộc tính","fire":"Hỏa","water":"Thủy","earth":"Thổ","wind":"Phong","lightning":"Lôi","wood":"Mộc","ice":"Băng","poison":"Độc"}
	return str(names.get(element,element))

func menu(message: String="") -> void:
	sim=null
	review_mode=false
	home_screen(message)

func recruit_one() -> void:
	perform_recruit(1)

func roster(message: String="") -> void:
	open_screen("formation")
	label(root,"BỐ TRẬN • 3×3 • "+str(store.state.team.size())+"/6 ninja",26)
	var tools=HBoxContainer.new()
	root.add_child(tools)
	button(tools,"Đội viễn chinh / phòng thủ",squad_menu)
	button(tools,"Vào cốt truyện",campaign)
	label(tools,"Hàng trước • giữa • sau",16)
	var options=OptionButton.new()
	tools.add_child(options)
	var ids=reg.formations.keys()
	for id in ids:
		var rule=reg.formations[id]
		options.add_item(str(rule.name_vi)+" • Lv."+str(store.state.formation_levels[id]))
	options.select(ids.find(store.state.formation_id))
	options.disabled=not store.state.travel.is_empty()
	options.item_selected.connect(func(index):store.select_formation(reg,str(ids[index]));roster())
	var active=str(store.state.formation_id)
	var current=int(store.state.formation_levels[active])
	var up=button(tools,"Nâng trận pháp • "+str(ceili(float(reg.combat_v3.upgrade.base_cost)*pow(float(current),float(reg.combat_v3.upgrade.cost_power))))+" Ryo",func():roster("Đã nâng trận pháp" if store.upgrade_formation(reg,active) else "Không đủ Ryo hoặc đang triển khai"))
	up.disabled=current>=int(reg.combat_v3.upgrade.max_level) or not store.state.travel.is_empty()
	var rule=reg.formations[active]
	var stats={"attack":"Công kích","defense":"Phòng thủ","move":"Tốc độ","chakra":"Hồi chakra"}
	var link_names={"adjacent":"ô kề","rank":"cùng hàng","lane":"cùng cột","diagonal":"chéo"}
	label(root,"%s +%.1f%% • Liên kết %s: +2,5%% thủ/đồng đội gần (tối đa 2) • %s" % [stats[rule.stat],100.0*(float(rule.base)+float(reg.combat_v3.upgrade.level_growth)*(current-1)),link_names[rule.link],message],16)
	var content=HBoxContainer.new()
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(content)
	var left=VBoxContainer.new()
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio=1.4
	content.add_child(left)
	var slots=GridContainer.new()
	slots.columns=3
	slots.size_flags_vertical=Control.SIZE_EXPAND_FILL
	left.add_child(slots)
	for i in range(9):
		var id=""
		for ninja in store.state.formation_slots:
			if int(store.state.formation_slots[ninja])==i:id=str(ninja);break
		var b=button(slots,("● " if selected_slot==i else "")+str(i+1)+"\n"+(reg.ninjas[id].name_vi if id!="" else "Ô trống"),func():selected_slot=i;roster())
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.custom_minimum_size=Vector2(0,100)
		b.size_flags_vertical=Control.SIZE_EXPAND_FILL
		b.add_theme_stylebox_override("normal",combat_panel(Color("#4e4632") if selected_slot==i else Color("#23322e"),Color("#deb878") if selected_slot==i else Color("#546b5b"),8))
		if id!="":
			var tex=art.texture("portraits/"+id+".png")
			if tex!=null:
				b.icon=tex
				b.expand_icon=true
				b.add_theme_constant_override("icon_max_width",66)
	var controls=HBoxContainer.new()
	left.add_child(controls)
	button(controls,"Bỏ ninja khỏi ô",func():roster("Đã bỏ" if store.set_formation_slot(selected_slot,"") else "Ô trống hoặc đang triển khai"))
	var right=VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_child(right)
	label(right,"Chọn ninja cho ô %d" % (selected_slot+1),20)
	var filter=HBoxContainer.new()
	right.add_child(filter)
	var search=LineEdit.new()
	search.placeholder_text="Tìm ninja để bố trận"
	search.text=formation_query
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	filter.add_child(search)
	button(filter,"Tìm",func():formation_query=search.text;roster())
	var rows=scroll_rows(right)
	var found=0
	for id in store.state.owned:
		var p=store.state.owned[id]
		if not formation_query.is_empty() and not str(reg.ninjas[id].name_vi).to_lower().contains(formation_query.to_lower()):continue
		found+=1
		var b=button(rows,"%s • Cấp %d • Phẩm %d%s" % [reg.ninjas[id].name_vi,int(p.level),int(p.quality)," • Trong đội" if id in store.state.team else ""],func():
			roster("Đã bố trận" if store.set_formation_slot(selected_slot,id) else "Đã đủ 6 ninja hoặc ninja đang triển khai ở đội khác"))
		b.disabled=not store.state.travel.is_empty()
		b.custom_minimum_size.y=54
		var portrait=art.texture("portraits/"+str(id)+".png")
		if portrait!=null:
			b.icon=portrait
			b.expand_icon=true
			b.add_theme_constant_override("icon_max_width",42)
	if found==0:label(rows,"Không tìm thấy ninja theo tên này.",16)

func growth_screen() -> void:
	open_screen("ninja_roster")
	label(root,"DANH SÁCH NINJA • "+str(store.state.owned.size())+"/144",26)
	var filters=HBoxContainer.new()
	root.add_child(filters)
	var search=LineEdit.new()
	search.placeholder_text="Tìm ninja"
	search.text=roster_query
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	filters.add_child(search)
	var qualities=OptionButton.new()
	qualities.add_item("Mọi phẩm chất",0)
	for i in range(1,9):qualities.add_item("Phẩm "+str(i),i)
	qualities.select(roster_quality)
	filters.add_child(qualities)
	var elements=OptionButton.new()
	elements.add_item("Mọi hệ")
	for e in ["neutral","fire","water","earth","wind","lightning","wood","ice","poison"]:
		elements.add_item(element_display_name(e))
		elements.set_item_metadata(elements.item_count-1,e)
	filters.add_child(elements)
	var eras=OptionButton.new()
	eras.add_item("Mọi thời kỳ")
	var era_values=[]
	for n in reg.ninjas.values():
		if not n.era in era_values:era_values.append(n.era);eras.add_item(n.era)
	filters.add_child(eras)
	var jobs=OptionButton.new()
	jobs.add_item("Mọi nghề")
	for p in reg.professions.values():jobs.add_item(p.name_vi)
	filters.add_child(jobs)
	for pair in [[eras,roster_era],[jobs,roster_job]]:
		for i in range(pair[0].item_count):
			if pair[0].get_item_text(i)==pair[1]:pair[0].select(i)
	for i in range(elements.item_count):
		if str(elements.get_item_metadata(i))==roster_element:elements.select(i)
	button(filters,"Lọc",func():
		roster_query=search.text
		roster_quality=qualities.selected
		roster_element="" if elements.selected==0 else str(elements.get_selected_metadata())
		roster_era="" if eras.selected==0 else eras.get_item_text(eras.selected)
		roster_job="" if jobs.selected==0 else jobs.get_item_text(jobs.selected)
		growth_screen())
	var rows=scroll_rows(root)
	var grid=GridContainer.new()
	grid.columns=4
	rows.add_child(grid)
	for id in store.state.owned:
		var n=reg.ninjas[id]
		var p=store.state.owned[id]
		if not roster_query.is_empty() and not n.name_vi.to_lower().contains(roster_query.to_lower()):continue
		if roster_quality>0 and int(p.quality)!=roster_quality:continue
		if roster_element!="" and not roster_element in n.chakra_elements:continue
		if roster_era!="" and n.era!=roster_era:continue
		if roster_job!="" and n.profession_hint!=roster_job:continue
		var b=button(grid,"%s\nCấp %d • Phẩm %d • %d sao" % [n.name_vi,int(p.level),int(p.quality),int(p.stars)],func():growth_detail(id))
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y=156
		b.add_theme_stylebox_override("normal",combat_panel(Color("#263832"),quality_color(int(p.quality)).darkened(0.3),7))
		var portrait=art.texture("portraits/"+id+".png")
		if portrait!=null:
			b.icon=portrait
			b.expand_icon=true
			b.add_theme_constant_override("icon_max_width",94)
	if grid.get_child_count()==0:label(rows,"Không có ninja phù hợp.",18)

const WorldQuotes=preload("res://game/progression_quotes.gd")
const ResourceGuide=preload("res://game/resource_guide.gd")

func growth_detail(id: String,message: String="") -> void:
	if detail_ninja_id!=id:
		detail_ninja_id=id
		ninja_detail_tab=0
	open_screen("ninja_detail")
	var p=store.state.owned[id]
	store.ensure_growth(p)
	var body=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",16)
	root.add_child(body)
	var hero_stage=PanelContainer.new()
	hero_stage.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.34,250,430)
	hero_stage.size_flags_vertical=Control.SIZE_EXPAND_FILL
	hero_stage.add_theme_stylebox_override("panel",combat_panel(Color(0.05,0.08,0.12,0.72),quality_color(int(p.quality)).darkened(0.25),12))
	body.add_child(hero_stage)
	var hero=VBoxContainer.new()
	hero.alignment=BoxContainer.ALIGNMENT_CENTER
	hero.add_theme_constant_override("separation",6)
	hero_stage.add_child(hero)
	var hero_name=label(hero,str(reg.ninjas[id].name_vi),26)
	hero_name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hero_name.custom_minimum_size=Vector2(0,72)
	hero_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	hero_name.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
	hero_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hero_name.modulate=quality_color(int(p.quality))
	var portrait=TextureRect.new()
	portrait.texture=art.texture("portraits/"+id+".png")
	if portrait.texture==null:portrait.texture=art.texture("characters/"+id+".png")
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size.y=280
	portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL
	hero.add_child(portrait)
	var role=label(hero,str(reg.ninjas[id].role_hint),15)
	role.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	role.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var hero_stats=label(hero,"Cấp %d/%d   •   %d/15 sao\nPhẩm %d   •   Cảnh %d" % [int(p.level),(int(p.realm)+1)*20,int(p.stars),int(p.quality),int(p.realm)],18)
	hero_stats.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(hero,"Trở về",growth_screen)
	var detail=VBoxContainer.new()
	detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_child(detail)
	if message!="":label(detail,message,16)
	var tabs=HFlowContainer.new()
	detail.add_child(tabs)
	for i in range(3):
		var tab=button(tabs,["Tăng trưởng","Phân bổ điểm","Thuộc tính"][i],func():ninja_detail_tab=i;growth_detail(id))
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.disabled=ninja_detail_tab==i
	button(tabs,"Nhẫn thuật",func():skill_screen(id))
	button(tabs,"Thức tỉnh",func():awakening_screen(id))
	button(tabs,"Trang bị ninja",func():ninja_gear_screen(id))
	var rows=scroll_rows(detail)
	if ninja_detail_tab==0:
		var nav=HFlowContainer.new()
		rows.add_child(nav)
		button(nav,"Tu luyện EXP",func():training_screen(id))
		var realm_quote=store.breakthrough_quote(id)
		var realm_cost=int(realm_quote.cost)
		var breakthrough_button=button(nav,"Đột phá • %d/%d ấn" % [int(realm_quote.stock),realm_cost],func():growth_detail(id,store.breakthrough(id)))
		breakthrough_button.disabled=not realm_quote.ready
		breakthrough_button.tooltip_text="Còn thiếu "+str(realm_quote.missing)+" ấn • XP tích lũy "+str(realm_quote.banked_xp)
		var star_button=button(nav,"Tăng sao",func():growth_detail(id,"Đã tăng sao" if store.raise_star(reg,id) else "Thiếu điều kiện"))
		var star_quote=store.star_quote(reg,id)
		star_button.disabled=not star_quote.ready
		star_button.tooltip_text=str(star_quote.reason)
		var actual=store.player_preview(reg,id)
		e4_metric_grid(rows,[["Sinh lực","%.0f"%float(actual.hp)],["Công thể","%.0f"%float(actual.patk)],["Nhẫn công","%.0f"%float(actual.natk)],["Giáp","%.0f"%float(actual.armor)],["Kháng nhẫn","%.0f"%float(actual.nres)]],3)
		var reserve=store.shard_reserve(reg,id)
		label(rows,"Mảnh: %d • cần %d cho sao, %d cho phẩm • dư %d"%[int(reserve.stock),int(reserve.stars),int(reserve.quality),int(reserve.surplus)],16)
		var units=mini(100,floori(float(reserve.surplus)/5.0))
		var recycle=button(rows,"Đổi %d mảnh dư • nhận %d mảnh sao"%[units*5,units],func():growth_detail(id,"Đã đổi mảnh dư" if store.recycle_surplus(reg,id,units) else "Không đủ mảnh dư"))
		recycle.disabled=units<1
		label(rows,"Thiên phú: "+talent_display_name(str(p.get("talent","")))+" • "+str(reg.ninjas[id].fixed_talent),17)
		label(rows,"XP lên cấp: %d/%d | Đột phá: %d %s • %.0f%% • bảo hiểm %d/5" % [int(p.xp),WorldQuotes.xp_need(int(p.level),int(p.realm)),realm_cost,reg.resources["RES-128"].name_vi,100*WorldQuotes.realm_chance(int(p.realm_failures)),int(p.realm_failures)],16)
		if int(p.stars)<15:
			var star_rule=reg.growth.stars[int(p.stars)-1]
			label(rows,"Sao kế tiếp: %d/%d mảnh • %s" % [int(p.shards),int(star_rule.shards),cost_text(star_rule.resources)],16)
			var star_cost={}
			for res in star_rule.resources:star_cost[res.resource_id]=int(res.qty)
			journey_shortages(rows,Journey.missing(store.state,star_cost))
		var exchange=button(rows,"Đổi 5 mảnh ninja • 10 mảnh sao + 1000 Ryo",func():growth_detail(id,"Đã đổi" if store.exchange_shards(id,5) else "Cần Tổng bộ 5, Điện thức tỉnh và nguyên liệu"))
		exchange.disabled=Village.level(store.state,"BLD-001")<5 or Village.level(store.state,"BLD-009")==0 or not store.has_cost(store.shard_exchange_cost(5))
		return
	if ninja_detail_tab==1:
		var grid=GridContainer.new()
		grid.columns=3
		rows.add_child(grid)
		var stats={"strength":"Sức mạnh","vitality":"Thể chất","spirit":"Tinh thần","agility":"Nhanh nhẹn","intellect":"Trí tuệ","potential":"Tiềm năng"}
		for key in stats:
			var b=button(grid,"%s +1 | Đã cộng %s" % [stats[key],p.allocated.get(key,0)],func():growth_detail(id,"Đã phân bổ" if store.allocate(id,key) else "Không còn điểm"))
			b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			b.disabled=int(p.points)<1
			var bulk=button(grid,"%s +10" % stats[key],func():growth_detail(id,"Đã phân bổ" if store.allocate(id,key,10) else "Thiếu điểm"))
			bulk.disabled=int(p.points)<10
		return
	var natural=bool(store.state.get("settings",{}).get("depth_v5_dev",true))
	var stat_snapshot=CombatStats.player(reg,reg.ninjas[id],p,store.state.gear_instances,store.state.get("beasts",{}),natural)
	var all_stats=stat_snapshot.stats
	var breakdown_n=reg.ninjas[id].duplicate(true)
	if natural:
		var star_multiplier=1.0+0.04*(int(p.get("stars",1))-1)
		for key in breakdown_n.base_stats:
			breakdown_n.base_stats[key]=float(breakdown_n.base_stats[key])*star_multiplier
			breakdown_n.level_growth[key]=float(breakdown_n.level_growth[key])*star_multiplier
	label(rows,"%d THUỘC TÍNH • trước biến thân / hiệu ứng trận" % all_stats.size(),20)
	label(rows,"XP còn thiếu tới trần cảnh: "+str(store.xp_to_cap(id)),16)
	button(rows,"Nguồn ấn đột phá",func():resource_detail("RES-128"))
	var stat_grid=GridContainer.new()
	stat_grid.columns=3
	rows.add_child(stat_grid)
	for key in all_stats:
		var name_value=stat_title(key)
		var val=float(all_stats[key])
		var l=Label.new()
		l.text="%s: %s" % [name_value,Stats.display_value(reg,key,val)]
		l.add_theme_font_size_override("font_size",15)
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size=Vector2(0,38)
		l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var tooltip_sources=Stats.breakdown(reg,breakdown_n,p,stat_snapshot.gear,key)
		if natural and int(p.get("stars",1))>1:tooltip_sources.modifiers.append("Sao tự nhiên đã áp dụng cho nền/tăng trưởng: ×%.2f" % stat_snapshot.natural_star_multiplier)
		if not natural and key in ["hp","patk","natk"]:tooltip_sources.modifiers.append("Sao trong trận: ×%.2f" % stat_snapshot.natural_star_multiplier)
		l.tooltip_text=Stats.tooltip(reg,key,val,tooltip_sources)
		stat_grid.add_child(l)

const Journey=preload("res://game/player_journey.gd")
var journey_tab=0
func journey_route(route:String,target:String="")->void:
	match route:
		"battle":
			if reg.stages.has(target):start_battle(reg.stages[target])
		"formation":roster()
		"recruit":recruit_screen()
		"building":building_screen(target)
		"jobs":village_hub()
		"training":training_screen(target)
		"detail":growth_detail(target)
		"skill":skill_screen(target)
		"resource":resource_detail(target)
		"campaign":campaign()
		"food":world_food_screen()
		"growth":growth_screen()
		"production":production_center()
		"craft":craft_screen()
		"mission":mission_screen()
		"trade","world":world_screen()
		"quests":quest_screen()
		"tower":tower_screen()
		"expeditions":expedition_screen()
		"weekly":weekly_screen()

func journey_wrap(parent:Node,value:String,font_size:int=15)->Label:
	var l=label(parent,value,font_size)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
	return l

func journey_shortages(parent:Node,missing:Dictionary)->void:
	if missing.is_empty():return
	var row=HBoxContainer.new()
	parent.add_child(row)
	for resource in missing:
		if not reg.resources.has(resource):continue
		var id=str(resource)
		var amount=int(missing[id])
		var b=button(row,"Thiếu %d %s • xem nguồn"%[amount,reg.resources[id].name_vi],func():resource_detail(id))
		b.add_theme_font_size_override("font_size",12)
		b.custom_minimum_size.y=32
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func journey_card(parent:Node,item:Dictionary)->void:
	var row=ui_card_row(parent,Color("#708d83") if item.get("ready",false) else Color("#53636d"))
	var info=VBoxContainer.new()
	info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(info)
	journey_wrap(info,str(item.title),18)
	journey_wrap(info,str(item.desc),14)
	journey_shortages(info,item.get("missing",{}))
	if int(item.get("shard_missing",0))>0:
		button(info,"Thiếu %d mảnh ninja • Nguồn chiêu mộ / Điện thức tỉnh"%int(item.shard_missing),recruit_screen)
	var route=str(item.route)
	var target=str(item.target)
	var action=button(row,"Thực hiện" if item.get("ready",false) else "Mở",func():journey_route(route,target))
	action.custom_minimum_size=Vector2(104,42)

func journey_screen(message:String="")->void:
	open_screen("journey")
	var data=Journey.snapshot(reg,store)
	label(root,"HÀNH TRÌNH NHẪN GIỚI",29)
	label(root,"%s  •  Cốt truyện %d/%d  •  Tổng bộ %d  •  Đội hình %d/6  •  Sở hữu %d ninja"%[data.phase,data.cleared,data.total,data.hq,data.team,data.owned],16)
	if not message.is_empty():journey_wrap(root,message)
	var tabs=HBoxContainer.new()
	root.add_child(tabs)
	for i in range(3):
		var tab=button(tabs,["Việc tiếp theo","Tăng sức mạnh","Nhiệm vụ (%d)"%data.claimable.size()][i],func():journey_tab=i;journey_screen())
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.disabled=journey_tab==i
	button(tabs,"Làm mới",func():journey_screen())
	var rows=scroll_rows(root)
	if journey_tab==0:
		var story:Dictionary=data.story
		if not story.is_empty():
			var row=ui_card_row(rows,Color("#c4a76d"))
			var info=VBoxContainer.new()
			info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			row.add_child(info)
			journey_wrap(info,"MỤC TIÊU CHÍNH • "+str(story.name),22)
			journey_wrap(info,"Địch cấp %d • Cần %d thể lực • Hiện có %d"%[int(story.enemy_level),int(story.cost),int(store.state.stamina)])
			journey_wrap(info,"Thưởng lần đầu: "+cost_text(story.rewards))
			if not str(story.reason).is_empty():
				journey_wrap(info,str(story.reason))
				if int(story.missing_stamina)>0:journey_wrap(info,"Hồi tự nhiên đủ sau khoảng %d giây • hoặc dùng thức ăn nếu có."%int(story.wait_s),14)
			var stage_id=str(story.id)
			var route=str(story.route)
			var food_id=str(story.food)
			button(row,"Vào ải" if route=="battle" else "Bố trận" if route=="formation" else "Hồi thể lực" if route=="food" else "Cốt truyện",func():
				if route=="food" and not food_id.is_empty():resource_detail(food_id)
				else:journey_route(route,stage_id))
		else:
			journey_wrap(rows,"Đã hoàn thành cốt truyện hoặc không còn ải đang mở. Tiếp tục tháp, phó bản, làng và lãnh thổ.",18)
		if not data.claimable.is_empty():
			var first:Dictionary=data.claimable[0]
			var reward_row=ui_card_row(rows,Color("#c6aa69"))
			var t=label(reward_row,"%d nhiệm vụ có thể nhận • %s"%[data.claimable.size(),first.title],16)
			t.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			button(reward_row,"Xem / nhận",func():journey_tab=2;journey_screen())
		if not store.state.reward_inbox.is_empty():button(rows,"Có tài nguyên chờ nhận trong kho",reward_inbox_screen)
		journey_wrap(rows,"ĐỀ XUẤT PHÁT TRIỂN",19)
		for item in data.steps:journey_card(rows,item)
		journey_wrap(rows,"HOẠT ĐỘNG KHÁC",19)
		var quick=HBoxContainer.new()
		rows.add_child(quick)
		button(quick,"Phó bản",expedition_screen)
		button(quick,"Tháp",tower_screen)
		button(quick,"Nhẫn giới",world_screen)
		button(quick,"Nhiệm vụ tuần",weekly_screen)
	elif journey_tab==1:
		journey_wrap(rows,"Ưu tiên các nâng cấp đang đủ điều kiện. Chỉ tiêu hao tài nguyên khi bạn chủ động xác nhận tại màn chức năng.",15)
		if data.growth.is_empty():button(rows,"Bố trận ninja trước",roster)
		for item in data.growth:journey_card(rows,item)
	else:
		journey_wrap(rows,"CÓ THỂ NHẬN THƯỞNG",19)
		if data.claimable.is_empty():journey_wrap(rows,"Chưa có nhiệm vụ hoàn thành.",14)
		for item in data.claimable:
			var row=ui_card_row(rows,Color("#c4a76d"))
			var col=VBoxContainer.new()
			col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			row.add_child(col)
			journey_wrap(col,str(item.title),17)
			journey_wrap(col,"Thưởng: "+cost_text(item.reward),14)
			var id=str(item.id)
			button(row,"Nhận thưởng",func():journey_screen("Đã nhận" if store.claim_quest(reg,id) else "Chưa nhận được"))
		journey_wrap(rows,"NHIỆM VỤ HẰNG NGÀY",19)
		for item in data.daily:
			var row=ui_card_row(rows)
			var col=VBoxContainer.new()
			col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			row.add_child(col)
			journey_wrap(col,"%s • %d/%d"%[item.title,item.count,item.goal],17)
			journey_wrap(col,"Thưởng: "+cost_text(item.reward),14)
			var progress=ProgressBar.new()
			progress.max_value=maxi(1,int(item.goal))
			progress.value=mini(int(item.count),int(item.goal))
			progress.show_percentage=false
			progress.custom_minimum_size.y=9
			col.add_child(progress)
			var route=str(item.route)
			button(row,"Đi thực hiện",func():journey_route(route))
		button(rows,"Toàn bộ nhiệm vụ",quest_screen)


func next_story_stage() -> String:
	for number in range(1,121):
		var id="STG-%03d"%number
		if not reg.stages.has(id) or store.state.cleared.has(id):continue
		var stage=reg.stages[id]
		if stage.requires==null or store.state.cleared.has(str(stage.requires)):return id
	return ""

func ui_card_row(parent:Node,edge:Color=Color("#536a5d")) -> HBoxContainer:
	var panel=PanelContainer.new()
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",combat_panel(Color("#20302c"),edge,7))
	parent.add_child(panel)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	panel.add_child(row)
	return row

func campaign() -> void:
	open_screen("campaign")
	label(root,"CỐT TRUYỆN  /  "+str(store.state.cleared.size())+" / 120 ải",26)
	var row=HBoxContainer.new()
	root.add_child(row)
	var chapter_select=OptionButton.new()
	for id in reg.chapters:chapter_select.add_item(str(reg.chapters[id].name_vi))
	chapter_select.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(chapter_select)
	button(row,"Bố trận",roster)
	button(row,"Phó bản",expedition_screen)
	var suggested=next_story_stage()
	var selected=selected_stage if suggested.is_empty() else suggested
	var chapter_index=maxi(0,floori(float(selected.right(3).to_int()-1)/5.0))
	chapter_select.select(mini(23,chapter_index))
	var rows=HBoxContainer.new()
	root.add_child(rows)
	rows.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var populate=func(index: int):
		for child in rows.get_children():
			rows.remove_child(child)
			child.queue_free()
		var key="CH-%03d" % (index+1)
		for id in reg.chapters[key].stage_ids:
			var s=reg.stages[id]
			var locked=s.requires!=null and not store.state.cleared.has(str(s.requires))
			var frame=PanelContainer.new()
			frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			frame.add_theme_stylebox_override("panel",combat_panel(Color(0.09,0.14,0.19,0.84),Color("#e5b86c") if id==suggested else Color("#506171"),8))
			rows.add_child(frame)
			var line=VBoxContainer.new()
			line.add_theme_constant_override("separation",8)
			frame.add_child(line)
			var number=label(line,"ẢI "+str(id).right(3),19)
			number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			number.modulate=Color("#f2d398")
			var enemy_lv=0
			for npc_id in s.enemy_ids:enemy_lv=maxi(enemy_lv,int(reg.npcs[npc_id].level))
			var enemy_id=str(reg.npcs[s.enemy_ids[0]].template_ninja_id) if not s.enemy_ids.is_empty() else ""
			var art_view=TextureRect.new()
			art_view.texture=art.texture("portraits/"+enemy_id+".png")
			art_view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			art_view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art_view.size_flags_vertical=Control.SIZE_EXPAND_FILL
			art_view.custom_minimum_size.y=100
			line.add_child(art_view)
			var l=label(line,str(s.name_vi),19)
			l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			label(line,"Địch cấp %d • %d thể lực" % [enemy_lv,int(s.stamina_cost)],14).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			label(line,"Đã vượt" if store.state.cleared.has(id) else "Chưa mở" if locked else "Sẵn sàng",14).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			var b=button(line,"Chưa mở" if locked else "Vào trận",func():start_battle(s))
			b.disabled=locked or int(store.state.stamina)<int(s.stamina_cost) or store.state.team.is_empty()
			if s.boss_id!=null:label(line,"BOSS",16).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			var requirement_name=str(reg.stages.get(str(s.requires),{}).get("name_vi","ải trước")) if locked else ""
			var reason="Cần vượt "+requirement_name if locked else "Thiếu thể lực" if int(store.state.stamina)<int(s.stamina_cost) else "Cần bố trận ninja" if store.state.team.is_empty() else "Sẵn sàng"
			b.tooltip_text=reason+" • Thưởng: "+cost_text(s.repeat_rewards if store.state.cleared.has(id) else s.first_clear_rewards)
	label(root,"Thắng ải để mở ải kế tiếp. Tuyệt kỹ do người chơi điều khiển.",16)
	chapter_select.item_selected.connect(populate)
	populate.call(chapter_select.selected)

func start_battle(stage: Dictionary,expedition:String="",tower_floor:int=0) -> void:
	var id=store.begin_tower(reg,tower_floor) if tower_floor>0 else (store.begin_stage(stage) if expedition.is_empty() else store.begin_expedition(reg,expedition))
	if id.is_empty():
		menu("Thiếu thể lực, đội hình hoặc điều kiện mở ải")
		return
	review_mode=false
	beast_capture_mode=false
	beast_capture_id=""
	beast_capture_ninja=""
	selected_stage=stage.id
	battle_stage=Activities.tower_stage(reg,tower_floor) if tower_floor>0 else (stage if expedition.is_empty() else WorldCatalog.battle_stage(reg,expedition))
	event_id=id
	last_reward=Activities.tower_rewards(tower_floor) if tower_floor>0 else (stage.repeat_rewards if store.state.cleared.has(stage.id) else stage.first_clear_rewards).duplicate(true)
	if not expedition.is_empty():
		var extra=WorldCatalog.find(expedition)
		last_reward.append({"resource_id":extra.resource,"qty":extra.qty})
	last_growth={}
	for ninja in store.state.team:last_growth[ninja]=ninja_growth_snapshot(store.state.owned[ninja])
	sim=Combat.new()
	sim.setup(reg,store.state,battle_stage,int(store.state.battle_seq))
	battle_view()

func start_beast_capture_battle(beast_id:String,ninja_id:String) -> void:
	var id=store.begin_beast_capture(reg,ninja_id,beast_id)
	if id.is_empty():
		var reason=store.beast_capture_reason(reg,ninja_id,beast_id)
		beast_detail(beast_id,reason if not reason.is_empty() else "Một trận đấu khác đang diễn ra.")
		return
	var beast=reg.beasts[beast_id]
	var req=beast.capture_requires
	beast_capture_mode=true
	beast_capture_id=beast_id
	beast_capture_ninja=ninja_id
	review_mode=false
	selected_stage="CAPTURE-"+beast_id
	event_id=id
	battle_stage={"id":selected_stage,"name_vi":"Thu phục • "+str(beast.name),"enemy_ids":[],"beast_id":beast_id,"beast_level":int(req.realm)*20+10,"map_profile":str(reg.combat_v3.default_map)}
	last_reward=beast.capture_reward.duplicate(true)
	last_growth={}
	sim=Combat.new()
	var encounter_save=store.state.duplicate(true)
	encounter_save.team=[ninja_id]
	sim.setup(reg,encounter_save,battle_stage,int(store.state.battle_seq))
	battle_view()

func setup_combat_video_profile() -> bool:
	store.save_path="user://naru_gameplay_video.json"
	for suffix in ["",".bak",".tmp"]:DirAccess.remove_absolute(store.save_path+suffix)
	store.new_game(reg)
	store.rng.seed=42
	var video_team=["NIN-001","NIN-002","NIN-003","NIN-004","NIN-016","NIN-070"]
	if "--vfx01-video" in OS.get_cmdline_user_args():
		video_team=["NIN-001","NIN-041","NIN-126","NIN-002","NIN-003","NIN-004"]
		print("NARU_VFX01_VIDEO_TEAM ",video_team)
	if "--vfx02-video" in OS.get_cmdline_user_args():
		video_team=["NIN-004","NIN-002","NIN-042","NIN-003","NIN-016","NIN-010"]
		print("NARU_VFX02_VIDEO_TEAM ",video_team)
	for id in video_team:store.grant(reg,id)
	for stage_number in range(1,101):store.state.cleared["STG-%03d"%stage_number]=true
	for id in video_team:
		var p=store.state.owned[id]
		p.level=185
		p.realm=9
		p.stars=5
		p.forms=reg.ninjas[id].form_ids.duplicate()
		p.unlocked_skills=reg.ninjas[id].additional_skill_ids.duplicate()
		store.ensure_growth(p)
	store.state.stamina=120
	return store.set_team(video_team)

func battle_display_name() -> String:
	return "Trận thử 6v6" if review_mode else str(battle_stage.name_vi)

func battle_view() -> void:
	art.reset_battle()
	vfx_review_actor_seen.clear()
	actor_skill_hud_cache.clear()
	actor_skill_hud_tick=-1
	accumulator=0
	battle_previous_positions.clear()
	battle_clock_started_ms=Time.get_ticks_msec()
	paused=false
	observation_mode=false
	battle_details=false
	battle_grid=false
	battle_show_skills=true
	battle_ult_styles.clear()
	sim.auto_player_ultimate=false
	sim.player_ultimate_overrides.clear()
	battle_action_groups.clear()
	battle_speed_buttons.clear()
	battle_pause_button=null
	inspected_uid=0
	hud_clock=1.0
	form_actions.clear()
	last_video_ult_tick=-1
	battle_speed=1.0
	battle_frame={"zoom":1.0,"shift":Vector2.ZERO}
	open_screen("battle")
	var toolbar_frame=PanelContainer.new()
	toolbar_frame.add_theme_stylebox_override("panel",combat_panel(Color("#0b2427"),Color("#69877c"),5))
	root.add_child(toolbar_frame)
	var toolbar=HFlowContainer.new()
	toolbar.add_theme_constant_override("h_separation",4)
	toolbar.add_theme_constant_override("v_separation",3)
	toolbar_frame.add_child(toolbar)
	status=label(toolbar,"CHIẾN ĐẤU • "+battle_display_name(),13)
	status.custom_minimum_size.x=174
	status.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	status.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	status.add_theme_color_override("font_color",Color("#f4d39a"))
	battle_team_status=label(toolbar,"%d VS %d" % [sim.primary_alive(0).size(),sim.primary_alive(1).size()],14)
	battle_team_status.custom_minimum_size.x=52
	battle_pause_button=combat_button(toolbar,"Tạm dừng",func():toggle_battle_pause(),88)
	for speed in [0.5,1.0,2.0,3.0,4.0]:
		var speed_text="0.5x" if speed<1.0 else str(int(speed))+"x"
		var b=combat_button(toolbar,speed_text,func():battle_speed=speed;refresh_battle_toggles(),32)
		battle_speed_buttons[speed]=b
	combat_button(toolbar,"Rút lui",func():finish(false),72).add_theme_color_override("font_color",Color("#ffaca0"))
	battle_skill_toggle=combat_button(toolbar,"Ẩn kỹ năng",func():battle_show_skills=not battle_show_skills;scroll_battle_visibility(),86)
	battle_auto_toggle=combat_button(toolbar,"Tự động tuyệt kỹ: Tắt",toggle_team_ultimate_auto,132)
	battle_observe_button=combat_button(toolbar,"Quan sát",func():observation_mode=not observation_mode;scroll_battle_visibility(),62)
	battle_detail_button=combat_button(toolbar,"Chi tiết",func():battle_details=not battle_details;scroll_battle_visibility(),54)
	battle_grid_button=combat_button(toolbar,"Lưới",func():battle_grid=not battle_grid;refresh_battle_toggles();field.queue_redraw(),38)
	for control in toolbar.get_children():
		if control is Button:
			control.custom_minimum_size.y=26
			control.add_theme_font_size_override("font_size",11)
			for style_name in ["normal","hover","pressed","disabled"]:
				var style=control.get_theme_stylebox(style_name).duplicate()
				style.content_margin_top=2
				style.content_margin_bottom=2
				style.content_margin_left=4
				style.content_margin_right=4
				control.add_theme_stylebox_override(style_name,style)
	var cast_strip=HBoxContainer.new()
	cast_strip.add_theme_constant_override("separation",12)
	root.add_child(cast_strip)
	cast_callouts.clear()
	for side in [0,1]:
		var callout=label(cast_strip,"",11)
		callout.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		callout.custom_minimum_size.x=0
		callout.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		callout.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if side==0 else HORIZONTAL_ALIGNMENT_RIGHT
		callout.modulate=Color("#e7d39c") if side==0 else Color("#f0b0ac")
		cast_callouts.append(callout)
	var body=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",6)
	root.add_child(body)
	var left=VBoxContainer.new()
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation",5)
	body.add_child(left)
	field=Control.new()
	field.custom_minimum_size=Vector2(280,240)
	field.size_flags_vertical=Control.SIZE_EXPAND_FILL
	field.clip_contents=true
	field.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	field.draw.connect(draw_field)
	field.gui_input.connect(inspect_battle_input)
	left.add_child(field)
	source_pixel_vfx=SourcePixelVFX.new()
	field.add_child(source_pixel_vfx)
	art.chidori_source_active=source_pixel_vfx.load_pack()
	battle_feedback_overlay=Control.new()
	battle_feedback_overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	field.add_child(battle_feedback_overlay)
	battle_feedback_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	battle_feedback_overlay.draw.connect(draw_feedback_overlay)
	feedback_entries.clear()
	feedback_obstacles.clear()
	battle_actions_panel=ScrollContainer.new()
	battle_actions_panel.name="BattleActions"
	battle_actions_panel.custom_minimum_size.y=106
	battle_actions_panel.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	battle_actions_panel.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(battle_actions_panel)
	var row=HBoxContainer.new()
	row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",4)
	battle_actions_panel.add_child(row)
	battle_mini=HBoxContainer.new()
	battle_mini.alignment=BoxContainer.ALIGNMENT_CENTER
	battle_mini.custom_minimum_size.y=40
	left.add_child(battle_mini)
	battle_dock=PanelContainer.new()
	battle_dock.name="BattleDetailDock"
	battle_dock.custom_minimum_size.x=268
	battle_dock.add_theme_stylebox_override("panel",combat_panel(Color("#0d2427"),Color("#789286"),6))
	body.add_child(battle_dock)
	var dock_scroll=ScrollContainer.new()
	dock_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	dock_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	battle_dock.add_child(dock_scroll)
	battle_dock_content=VBoxContainer.new()
	battle_dock_content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	battle_dock_content.add_theme_constant_override("separation",8)
	dock_scroll.add_child(battle_dock_content)
	var dock_title=HBoxContainer.new()
	battle_dock_content.add_child(dock_title)
	var title=label(dock_title,"CHI TIẾT NINJA",16)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color",Color("#f5d39a"))
	combat_button(dock_title,"Thu gọn",func():battle_details=false;scroll_battle_visibility(),68)
	battle_selected_portrait=TextureRect.new()
	battle_selected_portrait.custom_minimum_size=Vector2(0,88)
	battle_selected_portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	battle_selected_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	battle_dock_content.add_child(battle_selected_portrait)
	battle_inspector=combat_wrap(battle_dock_content,"Chạm ninja để xem chi tiết",15)
	battle_actor_auto_toggle=combat_button(battle_dock_content,"Tuyệt kỹ ninja: Thủ công",toggle_actor_ultimate_auto,0)
	label(battle_dock_content,"KỸ NĂNG",15).add_theme_color_override("font_color",Color("#e9c477"))
	battle_skill_info=combat_wrap(battle_dock_content,"",13)
	label(battle_dock_content,"TRẠNG THÁI",15).add_theme_color_override("font_color",Color("#e9c477"))
	battle_state_info=combat_wrap(battle_dock_content,"",13)
	ult_buttons.clear()
	ult_actions.clear()
	battle_cards.clear()
	for a in sim.primary_alive(0):
		var actor_index=sim.actors.find(a)
		var uid=int(a.uid)
		var card=PanelContainer.new()
		card.custom_minimum_size.x=192
		card.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		card.add_theme_stylebox_override("panel",combat_panel(Color("#102b2d"),Color("#59796f"),5))
		row.add_child(card)
		var group=VBoxContainer.new()
		group.add_theme_constant_override("separation",2)
		card.add_child(group)
		var top=HBoxContainer.new()
		top.add_theme_constant_override("separation",4)
		group.add_child(top)
		var portrait=art.texture("portraits/"+str(a.id)+".png")
		var display_name=str(reg.ninjas.get(a.id,{}).get("name_vi","Ninja")).split(" (")[0]
		var mini=combat_button(battle_mini,display_name.left(2),func():select_battle_actor(uid),40)
		mini.custom_minimum_size=Vector2(40,40)
		if portrait!=null:
			mini.icon=portrait
			mini.expand_icon=true
			mini.text=""
			var image=TextureRect.new()
			image.texture=portrait
			image.custom_minimum_size=Vector2(32,34)
			image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			top.add_child(image)
			art.portrait_draws+=1
		var text_col=VBoxContainer.new()
		text_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation",2)
		top.add_child(text_col)
		var short_name=str(reg.ninjas[a.id].name_vi).split(" (")[0]
		mini.tooltip_text=short_name
		var inspect=Button.new()
		inspect.text=short_name
		inspect.flat=true
		inspect.alignment=HORIZONTAL_ALIGNMENT_LEFT
		inspect.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		inspect.tooltip_text=short_name
		inspect.custom_minimum_size=Vector2(0,15)
		inspect.add_theme_font_size_override("font_size",11)
		inspect.pressed.connect(func():select_battle_actor(uid))
		text_col.add_child(inspect)
		var hp=combat_meter(text_col,Color("#87c95c"))
		var cp=combat_meter(text_col,Color("#56b8e4"))
		for meter in [hp,cp]:
			var meter_style=meter.get_theme_stylebox("background").duplicate()
			meter_style.content_margin_top=0
			meter_style.content_margin_bottom=0
			meter.add_theme_stylebox_override("background",meter_style)
			meter.custom_minimum_size.y=5
		var state_label=label(text_col,"",10)
		var skill_line=label(group,"",11)
		skill_line.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		skill_line.custom_minimum_size.y=14
		skill_line.hide()
		skill_line.add_theme_color_override("font_color",Color("#ebd6a4"))
		var skill_row=GridContainer.new()
		# Show every actual unlocked auto skill in ONE row, including advanced loadouts.
		skill_row.columns=1
		skill_row.add_theme_constant_override("h_separation",2)
		skill_row.add_theme_constant_override("v_separation",0)
		group.add_child(skill_row)
		var skill_cells:Array=[]
		for skill_id in a.skills:
			var sk=sim.effective_skill(a,skill_id)
			if str(sk.kind) in ["basic","ultimate"]:continue
			var cell=Label.new()
			cell.custom_minimum_size=Vector2(20,23)
			cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			cell.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			cell.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			cell.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			cell.add_theme_font_size_override("font_size",9)
			cell.tooltip_text=sim.skill_name(str(skill_id))
			skill_row.add_child(cell)
			skill_cells.append({"label":cell,"id":str(skill_id)})
		skill_row.columns=maxi(1,skill_cells.size())
		battle_cards.append({"uid":uid,"label":state_label,"hp":hp,"cp":cp,"panel":card,"mini":mini,"skill_line":skill_line,"skill_cells":skill_cells,"skill_row":skill_row})
		var extra=VBoxContainer.new()
		battle_dock_content.add_child(extra)
		battle_action_groups[uid]=extra
		extra.visible=false
		var first=true
		for skill_id in a.skills:
			if not reg.depth_ultimates.has(skill_id) and reg.skills[skill_id].kind!="ultimate":continue
			var b=combat_button(group if first else extra,str(reg.names[skill_id].name_vi),func():request_manual_ultimate(actor_index,str(skill_id)),0)
			b.custom_minimum_size=Vector2(0,25)
			b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			b.add_theme_font_size_override("font_size",11)
			b.add_theme_stylebox_override("normal",combat_panel(Color("#3b3022"),Color("#b18b4c"),6))
			b.add_theme_stylebox_override("hover",combat_panel(Color("#594329"),Color("#ffd38a"),6))
			ult_actions.append({"button":b,"index":actor_index,"skill":skill_id})
			first=false
		if a.contract!="":combat_button(extra,"Thông linh",func():sim.summon_contract(a),0)
		for form_id in a.forms:
			if reg.form_rules[form_id].activation!="skill_trigger" or reg.p2_forms.get(form_id,{}).get("activation",{}).get("mode","") in ["manual_stance","hp_threshold_or_manual"]:
				var form_name=str(reg.forms.get(form_id,{}).get("name_vi","Hình thái"))
				var fb=combat_button(extra,"Biến thân • "+form_name,func():sim.activate_form(a,form_id,true),0)
				form_actions.append({"button":fb,"uid":uid,"form":form_id})
	label(battle_dock_content,"NHẬT KÝ CHIẾN ĐẤU",15).add_theme_color_override("font_color",Color("#e9c477"))
	log_label=combat_wrap(battle_dock_content,"",12)
	if not battle_cards.is_empty():inspected_uid=int(battle_cards[0].uid)
	scroll_battle_visibility()

func combat_panel(bg:Color,edge:Color,rounding:int=5) -> StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=bg
	s.border_color=edge
	s.set_border_width_all(1)
	s.shadow_color=Color(0.03,0.04,0.06,0.3)
	s.shadow_size=2
	s.set_corner_radius_all(rounding)
	s.content_margin_left=5
	s.content_margin_right=5
	s.content_margin_top=4
	s.content_margin_bottom=4
	return s

func combat_button(parent:Node,caption:String,action:Callable,w:float) -> Button:
	var b=button(parent,caption,action)
	b.custom_minimum_size=Vector2(w,32)
	b.add_theme_font_size_override("font_size",13)
	b.add_theme_stylebox_override("normal",combat_panel(Color("#242c37"),Color("#56616b")))
	b.add_theme_stylebox_override("hover",combat_panel(Color("#3a3c43"),Color("#e7bf76")))
	b.add_theme_stylebox_override("pressed",combat_panel(Color("#685031"),Color("#e7bf76")))
	return b

func toggle_battle_pause() -> void:
	paused=not paused
	if is_instance_valid(battle_pause_button):battle_pause_button.text="Tiếp tục" if paused else "Tạm dừng"

func combat_meter(parent:Node,col:Color) -> ProgressBar:
	var bar=ProgressBar.new()
	bar.max_value=100
	bar.show_percentage=false
	bar.custom_minimum_size.y=6
	bar.add_theme_stylebox_override("background",combat_panel(Color("#08171a"),Color("#405650"),2))
	var fill=StyleBoxFlat.new()
	fill.bg_color=col
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill",fill)
	parent.add_child(bar)
	return bar

func combat_wrap(parent:Node,caption:String,font_size:int) -> Label:
	var l=label(parent,caption,font_size)
	l.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return l

func toggle_team_ultimate_auto()->void:
	if sim==null:return
	sim.auto_player_ultimate=not sim.auto_player_ultimate
	sim.player_ultimate_overrides.clear()
	refresh_battle_toggles()
	hud_clock=1.0

func toggle_actor_ultimate_auto()->void:
	if sim==null:return
	var a=sim.actor_by_uid(inspected_uid)
	if a.is_empty() or int(a.side)!=0 or a.get("summon",false) or a.hp<=0:return
	sim.player_ultimate_overrides[int(a.uid)]=not sim.player_ultimate_auto(a)
	update_battle_inspector()
	hud_clock=1.0

func request_manual_ultimate(index:int,skill_id:String)->void:
	if sim==null or paused or index<0 or index>=sim.actors.size():return
	var a=sim.actors[index]
	if sim.ultimate_skill(index,skill_id):
		sim.player_ultimate_overrides[int(a.uid)]=false
		hud_clock=1.0
		update_battle_inspector()

func refresh_battle_toggles() -> void:
	if is_instance_valid(battle_skill_toggle):
		battle_skill_toggle.text="Ẩn kỹ năng" if battle_show_skills else "Hiện kỹ năng"
		battle_skill_toggle.self_modulate=Color("#d1e9d8") if battle_show_skills else Color.WHITE
	if is_instance_valid(battle_auto_toggle) and sim!=null:
		battle_auto_toggle.text="Tự động tuyệt kỹ: Bật" if sim.auto_player_ultimate else "Tự động tuyệt kỹ: Tắt"
		battle_auto_toggle.self_modulate=Color("#ffd58b") if sim.auto_player_ultimate else Color.WHITE
	for speed in battle_speed_buttons:
		battle_speed_buttons[speed].self_modulate=Color("#f4cc82") if float(speed)==battle_speed else Color.WHITE
	if is_instance_valid(battle_observe_button):battle_observe_button.self_modulate=Color("#f4cc82") if observation_mode else Color.WHITE
	if is_instance_valid(battle_detail_button):battle_detail_button.self_modulate=Color("#f4cc82") if battle_details and not observation_mode else Color.WHITE
	if is_instance_valid(battle_grid_button):battle_grid_button.self_modulate=Color("#f4cc82") if battle_grid else Color.WHITE

func arena_scale() -> float:
	return minf(1.25,BattleCamera.sprite_scale(field.size,Vector2(sim.map_width,sim.map_height))*float(battle_frame.get("zoom",1.0))*1.08)

func iso(p: Vector2) -> Vector2:
	return BattleCamera.project_framed(p,field.size,Vector2(sim.map_width,sim.map_height),battle_frame)

func draw_fallback_actor_labels(entries:Array[Dictionary],obstacles:Array[Dictionary])->void:
	if entries.is_empty():return
	if fallback_label_offsets.is_empty():
		fallback_label_offsets.append(Vector2.ZERO)
		for radius in range(1,12):
			for step in range(-radius,radius+1):
				fallback_label_offsets.append(Vector2(step*8,-radius*8))
				fallback_label_offsets.append(Vector2(step*8,radius*8))
			for step in range(-radius+1,radius):
				fallback_label_offsets.append(Vector2(-radius*8,step*8))
				fallback_label_offsets.append(Vector2(radius*8,step*8))
	var occupied:Array[Rect2]=[]
	for entry in entries:
		var title=str(entry.name)
		var measured=ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
		var size=Vector2(clampf(measured+12,58,196),18)
		var anchor:Vector2=entry.pos
		var preferred=Vector2(anchor.x-size.x*0.5,anchor.y+16)
		var placed=Rect2()
		var found=false
		for offset in fallback_label_offsets:
			var candidate=Rect2(preferred+offset,size)
			if candidate.position.x<2 or candidate.position.y<2 or candidate.end.x>field.size.x-2 or candidate.end.y>field.size.y-2:continue
			var padded=candidate.grow(3)
			var blocked=false
			for obstacle in obstacles:
				if padded.intersects(obstacle.rect):blocked=true;break
			if blocked:continue
			for other in occupied:
				if padded.intersects(other):blocked=true;break
			if blocked:continue
			placed=candidate
			found=true
			break
		if not found:continue
		occupied.append(placed.grow(2))
		var edge:Color=entry.color
		field.draw_rect(placed,Color(0.035,0.065,0.072,0.94))
		field.draw_rect(placed,edge.darkened(0.12),false,1.0,true)
		var baseline=Vector2(placed.position.x,placed.position.y+13)
		field.draw_string_outline(ThemeDB.fallback_font,baseline,title,HORIZONTAL_ALIGNMENT_CENTER,placed.size.x,11,3,Color("#091214"))
		field.draw_string(ThemeDB.fallback_font,baseline,title,HORIZONTAL_ALIGNMENT_CENTER,placed.size.x,11,Color("#f1d398"))


# HUD uses actual actor state, never invented cast times or ready states.
var actor_skill_hud_cache:Dictionary={}
var actor_skill_hud_tick:int=-1
var skill_hud_occupied:Array[Rect2]=[]
func refresh_actor_skill_hud()->void:
	if actor_skill_hud_tick==sim.ticks:return
	if actor_skill_hud_tick>=0 and sim.ticks-actor_skill_hud_tick<4 and sim.ticks>=actor_skill_hud_tick:return
	actor_skill_hud_tick=sim.ticks
	actor_skill_hud_cache.clear()
	var recent:Dictionary={}
	for e in sim.animation_events:
		if sim.ticks-int(e.tick)>18:continue
		if str(e.phase) in ["cast","release","contact"] and not str(e.skill_id).is_empty():recent[int(e.actor_uid)]=str(e.skill_id)
	for a in sim.actors:
		if a.hp<=0 or a.get("summon",false):continue
		var active=str(a.pending.skill.skill_id) if not a.pending.is_empty() else str(recent.get(int(a.uid),""))
		var slots:Array=[]
		var ultimate_text=""
		var ultimate_ready=false
		var ult_name=""
		var active_name=""
		var active_ult=false
		for id in a.skills:
			var s=sim.effective_skill(a,id)
			if str(s.kind)=="basic":continue
			var ult=str(s.kind)=="ultimate"
			if str(id)==active:
				active_name=sim.skill_name(str(id))
				active_ult=ult
			if ult and slots.any(func(x):return x.ult):continue
			var cd=maxf(0.0,float(a.cooldowns.get(id,0.0)))
			var ready=sim.ready(a,s)
			var reason=sim.ultimate_reason(a,id) if ult else ""
			if ult:
				ultimate_ready=reason=="Sẵn sàng"
				ult_name=sim.skill_name(str(id))
				ultimate_text="Sẵn sàng" if ultimate_ready else ("Hồi %.1fs" % battle_seconds(cd) if cd>0 else ("Thiếu CP" if reason=="Chờ CP" else "Chờ"))
				if reason=="Đang thi triển":ultimate_text="Thi triển"
				elif sim.ultimate_requests.get(a.uid,"")==id and not ultimate_ready:ultimate_text="Đã chọn"
			slots.append({"id":id,"ult":ult,"cd":cd,"ready":ultimate_ready if ult else ready,"active":str(id)==active,"cp_ok":sim.cp_affordable(a,float(s.chakra)),"element":str(s.get("element","neutral")),"casting":not a.pending.is_empty() and str(a.pending.skill.skill_id)==str(id),"cast_left":float(a.cast_left) if not a.pending.is_empty() and str(a.pending.skill.skill_id)==str(id) else 0.0})
		actor_skill_hud_cache[int(a.uid)]={"slots":slots,"active":active_name,"active_ult":active_ult,"ultimate":ultimate_text,"ready":ultimate_ready,"ult_name":ult_name}
func draw_actor_skill_hud(a:Dictionary,p:Vector2)->void:
	var d:Dictionary=actor_skill_hud_cache.get(int(a.uid),{})
	if d.is_empty():return
	var slots:Array=d.slots
	if slots.is_empty():return
	var width=14.0*slots.size()
	var loc=Vector2(clampf(p.x-width*0.5,2.0,maxf(2.0,field.size.x-width-2.0)),clampf(p.y+3.0,2.0,maxf(2.0,field.size.y-13.0)))
	var rect=Rect2(loc,Vector2(width,11))
	# No floating panels displaced across the battle. Overlapping strips are omitted;
	# the full allied state remains visible in the bottom cards.
	if skill_hud_occupied.any(func(r):return r.intersects(rect)):return
	skill_hud_occupied.append(rect)
	var i=0
	for item in slots:
		var slot=Rect2(loc+Vector2(i*14,0),Vector2(12,10))
		var fill=Color("#b98232") if item.ult and item.ready else Color("#498474") if item.ready else Color(0.075,0.11,0.15,0.85)
		if item.active:fill=Color("#e4bc62")
		field.draw_rect(slot,fill)
		field.draw_rect(slot,Color("#e7d18b") if item.active or (item.ult and item.ready) else Color(0.52,0.60,0.62,0.7),false,1)
		var value="U" if item.ult else str(i+1)
		if float(item.cd)>0.01:value=str(mini(99,ceili(float(item.cd))))
		field.draw_string(ThemeDB.fallback_font,slot.position+Vector2(1,8),value,HORIZONTAL_ALIGNMENT_CENTER,10,8,Color.WHITE)
		i+=1
	# Only meaningful casts, no basic attacks or repeated labels covering the field.
	if not str(d.active).is_empty() and (a.side==1 or d.active_ult):
		var font_size=12 if d.active_ult else 10
		var name=str(d.active)
		var tw=minf(148.0,ThemeDB.fallback_font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
		var pos=Vector2(clampf(p.x-tw/2,2.0,maxf(2.0,field.size.x-tw-2.0)),loc.y+21)
		var label_rect=Rect2(pos-Vector2(1,font_size),Vector2(tw+2,font_size+3))
		if not skill_hud_occupied.any(func(r):return r.intersects(label_rect)):
			skill_hud_occupied.append(label_rect)
			field.draw_string_outline(ThemeDB.fallback_font,pos,name,HORIZONTAL_ALIGNMENT_LEFT,tw,font_size,3,Color("#14202b"))
			field.draw_string(ThemeDB.fallback_font,pos,name,HORIZONTAL_ALIGNMENT_LEFT,tw,font_size,Color("#ffe4a2") if d.active_ult else Color("#e6edf1"))

func draw_feedback_overlay()->void:
	if sim==null or not is_instance_valid(battle_feedback_overlay):return
	var occupied:Array[Rect2]=draw_vital_bars(feedback_entries,feedback_obstacles,battle_feedback_overlay)
	art.combat_text(battle_feedback_overlay,sim,iso,feedback_obstacles,occupied)

func draw_vital_bars(entries:Array[Dictionary],obstacles:Array[Dictionary],canvas:Control)->Array[Rect2]:
	entries.sort_custom(func(a,b):
		var ap=0 if int(a.actor.uid)==inspected_uid else 1 if int(a.actor.side)==0 else 2
		var bp=0 if int(b.actor.uid)==inspected_uid else 1 if int(b.actor.side)==0 else 2
		if ap!=bp:return ap<bp
		return int(a.actor.uid)<int(b.actor.uid)
	)
	var occupied:Array[Rect2]=[]
	for entry in entries:
		var a:Dictionary=entry.actor
		var w:float=entry.width
		var foot:Vector2=entry.foot
		var base=foot-Vector2(w*0.5,float(entry.top)+12.0)
		var found=false
		var bar=base
		for offset in [Vector2.ZERO,Vector2(0,-12),Vector2(0,-24),Vector2(-w*0.65,-12),Vector2(w*0.65,-12),Vector2(0,-36),Vector2(-w,-24),Vector2(w,-24)]:
			var candidate=base+offset
			var casting=not a.pending.is_empty() and str(a.pending.skill.kind)!="basic"
			var r=Rect2(candidate-Vector2(2,3),Vector2(w+4,19 if casting else 13))
			if r.position.x<2 or r.position.y<2 or r.end.x>field.size.x-2 or r.end.y>field.size.y-2:continue
			var blocked=false
			for o in obstacles:
				if int(o.uid)!=int(a.uid) and r.intersects(o.rect):blocked=true;break
			if blocked:continue
			for o in occupied:
				if o.intersects(r):blocked=true;break
			if blocked:continue
			bar=candidate
			occupied.append(r)
			found=true
			break
		if not a.active_form.is_empty():canvas.draw_arc(foot,22,0,TAU,24,Color("#e1ce72"),2)
		if not found:continue
		var hp_ratio=clampf(float(a.hp)/maxf(1.0,float(a.max_hp)),0,1)
		var cp_ratio=clampf(float(a.chakra)/maxf(1.0,float(a.max_chakra)),0,1)
		var hp_color=Color("#91ce73") if a.side==0 else Color("#d96d5e")
		canvas.draw_rect(Rect2(bar-Vector2(2,2),Vector2(w+4,9)),Color(0.035,0.06,0.065,0.88))
		canvas.draw_rect(Rect2(bar,Vector2(w,5)),Color("#352c2b"))
		canvas.draw_rect(Rect2(bar,Vector2(w*hp_ratio,5)),hp_color)
		canvas.draw_line(bar,bar+Vector2(w*hp_ratio,0),hp_color.lightened(0.30),1)
		if a.side==0 or battle_details or a.uid==inspected_uid:
			canvas.draw_rect(Rect2(bar+Vector2(0,6),Vector2(w,3)),Color(0.04,0.09,0.12,0.9))
			canvas.draw_rect(Rect2(bar+Vector2(0,6),Vector2(w*cp_ratio,3)),Color("#65b8df"))
		if not a.pending.is_empty() and str(a.pending.skill.kind)!="basic":
			var skill:Dictionary=a.pending.skill
			var cast_ratio=clampf(1.0-float(a.cast_left)/maxf(0.05,float(skill.cast_s)),0.0,1.0)
			var cast_color=CombatFeedback.element_color(str(skill.get("element","neutral")))
			var cast_y=bar+Vector2(0,11)
			canvas.draw_rect(Rect2(cast_y-Vector2(1,1),Vector2(w+2,5)),Color("#18202b"))
			canvas.draw_rect(Rect2(cast_y,Vector2(w*cast_ratio,3)),cast_color)
		if a.uid==inspected_uid:
			canvas.draw_rect(Rect2(bar-Vector2(2,2),Vector2(w+4,9)),Color("#f8d58b"),false,1)
		if battle_details or a.uid==inspected_uid:
			var count=0
			for st in a.statuses.values():
				if count>=4:break
				var negative=st.id in ["stun","bind","silence","slow","blind","burn","poison","wet","freeze","shock","mark","chakra_lock","taunt","antiheal","fear","mud","steam","sleep","attack_down","beguile_tactical"]
				canvas.draw_circle(bar+Vector2(4+8*count,-5),3,Color("#ed827b") if negative else Color("#82d5a4"))
				count+=1
			for mod in a.get("passive_mods",{}):
				var v=float(a.passive_mods[mod])
				if absf(v)<0.00001 or count>=6:continue
				canvas.draw_circle(bar+Vector2(4+8*count,-5),3,Color("#82d5a4") if v>0 else Color("#ed827b"))
				count+=1
	return occupied

func battle_visual_pos(actor:Dictionary)->Vector2:
	var current=Vector2(actor.pos)
	var previous=Vector2(battle_previous_positions.get(int(actor.uid),current))
	# Smooth ordinary movement; teleport/knockback jumps remain immediate.
	if previous.distance_to(current)>0.6:return current
	return previous.lerp(current,clampf(accumulator/0.05,0.0,1.0))

func battle_seconds(logical_seconds:float)->float:
	return logical_seconds/BATTLE_TEMPO

func draw_field() -> void:
	if sim==null:return
	# Fixed camera for combat readability. Simulation positions and tactics remain unchanged.
	battle_frame={"zoom":1.0,"shift":Vector2.ZERO}
	var plate=art.background(field,sim.environment)
	field.draw_rect(Rect2(Vector2.ZERO,field.size),Color(0.065,0.085,0.105,0.17))
	refresh_actor_skill_hud()
	skill_hud_occupied.clear()
	var q=arena_scale()
	var edges=PackedVector2Array([iso(Vector2.ZERO),iso(Vector2(sim.map_width,0)),iso(Vector2(sim.map_width,sim.map_height)),iso(Vector2(0,sim.map_height))])
	if not plate:
		field.draw_colored_polygon(edges,Color("#344b43"))
		# Soft lane shading, no checkerboard.
		for y in range(sim.map_height):
			var lane=PackedVector2Array([iso(Vector2(0,y)),iso(Vector2(sim.map_width,y)),iso(Vector2(sim.map_width,y+1)),iso(Vector2(0,y+1))])
			if y%2==0:field.draw_colored_polygon(lane,Color(0.8,0.9,0.7,0.025))
	if battle_grid:
		for x in range(sim.map_width+1):field.draw_line(iso(Vector2(x,0)),iso(Vector2(x,sim.map_height)),Color(0.65,0.8,0.7,0.18),1,true)
		for y in range(sim.map_height+1):field.draw_line(iso(Vector2(0,y)),iso(Vector2(sim.map_width,y)),Color(0.65,0.8,0.7,0.18),1,true)
	for job in sim.p2_jobs:
		if job.dynamic and battle_grid:
			var radius=float(job.skill.radius_m)
			var outline=PackedVector2Array()
			for i in range(33):outline.append(iso(Vector2(job.point)+Vector2.RIGHT.rotated(i*TAU/32.0)*radius))
			field.draw_polyline(outline,Color(0.92,0.65,0.27,0.75),2,true)
	for item in sim.terrain:
		var rect: Rect2=item.rect
		var points=PackedVector2Array([iso(rect.position),iso(Vector2(rect.end.x,rect.position.y)),iso(rect.end),iso(Vector2(rect.position.x,rect.end.y))])
		if item.kind=="obstacle":
			var prop:Texture2D=null # low profile footprint keeps the action unobstructed
			if prop!=null:
				var foot=iso(Vector2(rect.get_center().x,rect.end.y))
				var extent=maxf(24.0,absf(points[1].x-points[0].x))
				var height_value=extent*float(prop.get_height())/maxf(1.0,float(prop.get_width()))
				field.draw_texture_rect(prop,Rect2(foot-Vector2(extent*0.5,height_value),Vector2(extent,height_value)),false)
			else:
				# A subtle footprint communicates the obstacle without an opaque debug square.
				field.draw_colored_polygon(points,Color(0.12,0.18,0.13,0.10))
				field.draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[0]]),Color(0.27,0.33,0.23,0.22),1.0,true)
		elif not plate or battle_grid:field.draw_colored_polygon(points,Color(0.65,0.52,0.27,0.15))
		if battle_grid:field.draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[0]]),Color("#a7b8b7"),1.5,true)
	for pair in sim.formation_pairs(0) if battle_grid else []:
		field.draw_line(iso(pair[0]),iso(pair[1]),Color(0.4,0.85,1.0,0.35),1.5,true)
	for a in sim.primary_alive(0):
		if battle_grid and sim.link_count(a)>0:field.draw_arc(iso(a.pos),14*q,0,TAU,24,Color(0.4,0.85,1.0,0.7),2)
	var render_order=sim.actors.duplicate()
	render_order.sort_custom(func(a,b):
		var ay=iso(battle_visual_pos(a)).y
		var by=iso(battle_visual_pos(b)).y
		if absf(ay-by)<0.001:return int(a.uid)<int(b.uid)
		return ay<by)
	var fallback_labels:Array[Dictionary]=[]
	var actor_label_obstacles:Array[Dictionary]=[]
	var vital_bars:Array[Dictionary]=[]
	var source_fx_geometry:Dictionary={}
	var recent_release:Dictionary={}
	for e in sim.animation_events:
		if str(e.phase)=="release" and sim.ticks-int(e.tick)<=4 and sim.ticks>=int(e.tick):
			recent_release[int(e.actor_uid)]=e
	for a in render_order:
		if a.hp<=0 and sim.ticks-int(a.get("fall_started",a.get("hit_until",0)))>24:continue
		var p=iso(battle_visual_pos(a))
		var c=Color("#e3a33e") if a.side==0 else Color("#b65364")
		field.draw_set_transform(p,0,Vector2(1,0.48))
		var radius=clampf(15*q,8,18)
		field.draw_circle(Vector2.ZERO,radius,Color(0.02,0.04,0.05,0.55))
		field.draw_arc(Vector2.ZERO,radius+1,0,TAU,24,Color(c.r,c.g,c.b,0.52),1.2)
		if a.uid==inspected_uid:field.draw_arc(Vector2.ZERO,radius+4,0,TAU,24,Color("#e9c77b"),1.3)
		field.draw_set_transform(Vector2.ZERO)
		# Orthographic presentation: moving across the arena never changes body size.
		var visual_scale=q*(0.74 if a.get("summon",false) else 0.94 if a.get("clone",false) else 1.0)
		var presentation_state=sim.animation_state(a)
		var release_pose_requested:bool=false
		if str(presentation_state.action)=="Idle" and recent_release.has(int(a.uid)):
			var e:Dictionary=recent_release[int(a.uid)]
			var sid=str(e.skill_id)
			if reg.skills.has(sid) or reg.p2_skills.has(sid) or sim.encounter_skills.has(sid):
				var sk:Dictionary=sim.skill_definition(sid)
				presentation_state.action="Attack" if str(sk.kind)=="basic" else "Cast"
				presentation_state.started_tick=int(e.tick)
				presentation_state["cast_progress"]=1.0
				release_pose_requested=sid in ["NIN-002-S5","NIN-002-S6","NIN-004-S5"]
		presentation_state["fractional_tick"]=float(sim.ticks)+clampf(accumulator/0.05,0.0,0.999)
		if not a.pending.is_empty() and str(presentation_state.action) in ["Attack","Cast"]:
			presentation_state["cast_progress"]=clampf(1.0-maxf(0.0,float(a.cast_left)-accumulator)/maxf(0.05,float(a.pending.skill.cast_s)),0.0,1.0)
		var face=Vector2(a.get("facing",Vector2.RIGHT if a.side==0 else Vector2.LEFT))
		# V3: four move directions, two authored combat-facing directions. Simulation facing is unchanged.
		presentation_state.direction=BattleCamera.sprite_direction(face,int(a.side),str(presentation_state.get("action","Idle")))
		presentation_state.render_id=art.presentation_id(a,sim.actor_by_uid(int(a.get("owner",0))))
		# Use an existing attack strip only during the actual release pose; never move the actor.
		if release_pose_requested and art.release_clip_available(str(presentation_state.render_id),str(presentation_state.direction)):
			presentation_state.action="Attack"
			presentation_state["cast_progress"]=clampf((float(sim.ticks)-float(recent_release[int(a.uid)].tick)+clampf(accumulator/0.05,0.0,0.999))/4.0,0.0,0.999)
		if not a.get("summon",false):
			visual_scale*=art.stable_body_scale(str(presentation_state.render_id))
		var review_id:String=""
		if "--vfx02-video" in OS.get_cmdline_user_args():
			if not a.pending.is_empty():review_id=str(a.pending.skill.skill_id)
			elif recent_release.has(int(a.uid)):review_id=str(recent_release[int(a.uid)].skill_id)
		var review_cast:bool=review_id in VFX_REVIEW_IDS
		var before_anim:int=art.authored_actor_draws
		var before_d2:int=int(art.d2_draws.get(str(presentation_state.render_id),0))
		var sprite_top=art.draw_actor(field,a,p,sim.ticks,visual_scale,presentation_state)
		if review_cast:
			var actor_mode:String="missing" if sprite_top<=0 else "animated" if art.authored_actor_draws>before_anim or int(art.d2_draws.get(str(presentation_state.render_id),0))>before_d2 else "static"
			var record:String="%s %s %s %s %s"%[review_id,str(a.id),str(presentation_state.render_id),str(presentation_state.action),actor_mode]
			if not vfx_review_actor_seen.has(record):
				vfx_review_actor_seen[record]=true
				print("NARU_VFX_ACTOR ",record," tick=",sim.ticks)
		var missing_sprite=sprite_top<=0
		if not missing_sprite:source_fx_geometry[int(a.uid)]=art.frame_geometry(int(a.uid),sprite_top)
		if missing_sprite:
			# Original generic geometric DEV actor, not an approved ninja sprite.
			field.draw_set_transform(p,0,Vector2.ONE*visual_scale)
			field.draw_colored_polygon(PackedVector2Array([Vector2(-12,-3),Vector2(-11,-28),Vector2(11,-28),Vector2(12,-3)]),c.darkened(0.3))
			field.draw_rect(Rect2(-Vector2(7,10),Vector2(5,10)),Color("#15242e"))
			field.draw_rect(Rect2(-Vector2(-2,10),Vector2(5,10)),Color("#15242e"))
			field.draw_circle(-Vector2(0,34),11,Color("#ddbc9a"))
			field.draw_rect(Rect2(-Vector2(12,46),Vector2(24,8)),Color("#26333c"))
			field.draw_rect(Rect2(-Vector2(5,42),Vector2(10,4)),c)
			field.draw_set_transform(Vector2.ZERO)
			sprite_top=48*visual_scale
		if a.hp>0:
			var body_width=maxf(26.0,96.0*visual_scale)
			actor_label_obstacles.append({"uid":int(a.uid),"rect":Rect2(Vector2(p.x-body_width*0.5,p.y-sprite_top-12),Vector2(body_width,sprite_top+24))})
		if a.hp<=0 or (a.get("summon",false) and a.uid!=inspected_uid and not battle_details):continue
		var bar_width=clampf(48*visual_scale,30,50)
		vital_bars.append({"actor":a,"foot":p,"top":sprite_top,"width":bar_width})
		if missing_sprite:
			fallback_labels.append({"uid":int(a.uid),"name":str(reg.ninjas.get(a.id,{}).get("name_vi","Thông linh thú" if a.get("summon",false) else "Ninja")),"pos":p,"color":c})
	draw_fallback_actor_labels(fallback_labels,actor_label_obstacles)
	for projectile in sim.projectiles if bool(store.state.get("settings",{}).get("projectiles",true)) else []:
		var source=sim.actor_by_uid(int(projectile.source))
		var target=sim.actor_by_uid(int(projectile.target))
		if not source.is_empty() and not target.is_empty():
			var total=maxf(0.01,source.pos.distance_to(target.pos)/maxf(0.01,float(projectile.skill.projectile_speed_m_s)))
			var progress=clampf(1-float(projectile.remaining)/total,0,1)
			var at=Vector2(projectile.get("pos",source.pos.lerp(target.pos,progress)))
			var point=iso(at)-Vector2(0,24)
			if not art.pixel_rasengan(field,str(projectile.skill.skill_id),"travel",point,progress,(iso(target.pos)-iso(source.pos)).angle()) and not art.sheet(field,"vfx/VFX-"+str(projectile.skill.skill_id)+"/travel.png",point,progress,78) and not art.external_sheet(field,art.external_travel_family(str(projectile.skill.skill_id)),point,progress,78):
				var element_color=CombatFeedback.element_color(str(projectile.skill.get("element","neutral")))
				if not art.sheet(field,"vfx/families/chakra.png",point,progress,30,element_color):
					field.draw_circle(point,3.5,element_color)
	if bool(store.state.get("settings",{}).get("cutin",true)):art.effects(field,sim,iso)
	# Draw vital bars and combat feedback above source pixel VFX, not beneath it.
	feedback_entries=vital_bars
	feedback_obstacles=actor_label_obstacles
	if is_instance_valid(battle_feedback_overlay):battle_feedback_overlay.queue_redraw()
	if is_instance_valid(source_pixel_vfx):
		source_pixel_vfx.present(sim,iso,battle_visual_pos,clampf(accumulator/0.05,0.0,0.999),bool(store.state.get("settings",{}).get("cutin",true)),bool(store.state.get("settings",{}).get("projectiles",true)),source_fx_geometry)
	# Keep the battlefield clear by default. Full skill timers remain in the allied cards and detail mode.
	# Skill strips are in the HUD; do not obscure the battlefield with cooldown grids.

func _process(delta: float) -> void:
	if not reg.ninjas.is_empty() and not store.state.is_empty():
		clock_accumulator+=delta
		if clock_accumulator>=5.0:
			clock_accumulator=0.0
			store.advance_clock(reg,int(Time.get_unix_time_from_system()))
		update_resources()
	if web_qa:
		qa_clock+=delta
		if qa_clock>=0.25:
			qa_clock=0
			publish_ui_probe()
	if sim==null:return
	if "--private-capture" in OS.get_cmdline_user_args() and review_mode and sim.ticks>=120 and sim.ticks%120==0 and last_private_trace_tick!=sim.ticks:
		last_private_trace_tick=sim.ticks
		print("NARU_PRIVATE_TRACE tick=",sim.ticks," actors=",sim.primary_alive(0).size()+sim.primary_alive(1).size()," draws=",art.actor_draws," fallback=",art.fallback_draws," clone=",art.clone_draws," summon=",art.summon_draws," directional_pose=",art.directional_pose_draws)
		print("NARU_SASUKE_CLIP_DRAWS ",art.character_clip_draws("NIN-002"))
		print("NARU_E3_MOTION ",sim.e3_metrics)
	if "--vfx02-video" in OS.get_cmdline_user_args():
		for e in sim.art_events:
			if not str(e.skill) in VFX_REVIEW_IDS or not str(e.kind) in ["interrupt","miss","release","contact"]:continue
			var trace:String="%s %s %d %s"%[str(e.skill),str(e.kind),int(e.tick),str(e.pos)]
			if vfx_review_actor_seen.has(trace):continue
			vfx_review_actor_seen[trace]=true
			print("NARU_VFX_EVENT ",trace)
	if "--combat-video" in OS.get_cmdline_user_args() and sim.ticks>=60 and sim.ticks%40==0 and last_video_ult_tick!=sim.ticks:
		last_video_ult_tick=sim.ticks
		# Stagger actual manual requests so the sample does not queue every ultimate simultaneously.
		var index=posmod(floori(float(sim.ticks)/40.0),6)
		if "--vfx02-video" in OS.get_cmdline_user_args():
			# Review requests only. Kakashi first, then the two Sasuke versions.
			index=posmod(floori(float(sim.ticks)/40.0)-2,3)
		if index<sim.actors.size():sim.ultimate(index)
	if not paused:
		accumulator+=minf(delta,0.25)*battle_speed*BATTLE_TEMPO
		while accumulator>=0.05:
			battle_previous_positions.clear()
			for actor in sim.actors:battle_previous_positions[int(actor.uid)]=Vector2(actor.pos)
			sim.tick(0.05)
			accumulator-=0.05
			if not sim.outcome.is_empty():
				finish(sim.outcome=="win")
				return
	hud_clock+=delta
	field.queue_redraw()
	if hud_clock<0.12:return
	hud_clock=0.0
	status.text="CHIẾN ĐẤU • "+battle_display_name()+" • %.1fs" % battle_seconds(sim.ticks*0.05)
	battle_team_status.text="%d VS %d" % [sim.primary_alive(0).size(),sim.primary_alive(1).size()]
	refresh_actor_skill_hud()
	for side in [0,1]:
		var headline=""
		var chosen_ultimate=false
		var chosen_left=-1.0
		var chosen_element="neutral"
		for actor in sim.actors:
			if actor.hp<=0 or int(actor.side)!=side or actor.pending.is_empty():continue
			var sk:Dictionary=actor.pending.skill
			if str(sk.kind)=="basic":continue
			var ultimate=str(sk.kind)=="ultimate"
			if chosen_ultimate and not ultimate:continue
			if (ultimate and not chosen_ultimate) or float(actor.cast_left)>chosen_left:
				chosen_ultimate=ultimate
				chosen_left=float(actor.cast_left)
				chosen_element=str(sk.get("element","neutral"))
				headline=("TUYỆT KỸ • " if ultimate else "")+str(reg.ninjas.get(actor.id,{}).get("name_vi","Thông linh thú" if actor.get("summon",false) else "Ninja")).split(" (")[0]+" / "+sim.skill_name(str(sk.skill_id))+" • "+str(sk.get("preparation_label","Tụ lực"))+" %.1fs"%chosen_left
		if side<cast_callouts.size() and is_instance_valid(cast_callouts[side]):
			cast_callouts[side].text=headline
			cast_callouts[side].modulate=CombatFeedback.element_color(chosen_element)

	if sim.deadlock:status.text+=" • Giằng co"
	elif sim.pressure_mode:status.text+=" • Đổi chiến thuật"
	if battle_details:status.tooltip_text=str(reg.formations.get(str(sim.side_formations.get(0,"")),{}).get("name_vi","Đội hình"))
	for card in battle_cards:
		var unit=sim.actor_by_uid(int(card.uid))
		if unit.is_empty():continue
		var marks=[]
		for st in unit.statuses.values():
			var status_name=str(reg.status_catalog.get(str(st.id),{}).get("name_vi","Hiệu ứng"))
			if not status_name in marks:marks.append(status_name)
		if not unit.active_form.is_empty():marks.append(str(reg.forms.get(str(unit.active_form.id),{}).get("name_vi","Hình thái")))
		if unit.shield>0:marks.append("Khiên")
		card.hp.value=100.0*float(unit.hp)/maxf(1.0,float(unit.max_hp))
		card.cp.value=100.0*float(unit.chakra)/maxf(1.0,float(unit.max_chakra))
		card.label.text=("Auto" if sim.player_ultimate_auto(unit) else "Tay")+" • "+("KO" if unit.hp<=0 else "%.0f CP" % float(unit.chakra))
		card.label.tooltip_text=card.label.text+" • "+",".join(marks)
		var hud:Dictionary=actor_skill_hud_cache.get(int(unit.uid),{})
		var active=str(hud.get("active",""))
		card.skill_line.text=active if not active.is_empty() else ("Tuyệt kỹ: "+str(hud.get("ultimate","")) if unit.hp>0 else "Đã gục")
		card.skill_line.tooltip_text=card.skill_line.text
		card.label.tooltip_text+=" • "+card.skill_line.text
		var slots:Array=hud.get("slots",[])
		for k in range(card.skill_cells.size()):
			var info:Dictionary=card.skill_cells[k]
			var cell:Label=info.label
			var slot:Dictionary={}
			for candidate in slots:
				if str(candidate.id)==str(info.id):slot=candidate;break
			var name_text=sim.skill_name(str(info.id))
			var state_text="KO" if unit.hp<=0 else "Chờ"
			var state_key="wait"
			if not slot.is_empty():
				if bool(slot.get("casting",false)):state_text="%.1fs"%float(slot.cast_left);state_key="active"
				elif bool(slot.active):state_text="Ra";state_key="active"
				elif float(slot.cd)>0.01:state_text="%.1fs" % battle_seconds(float(slot.cd));state_key="cd"
				elif not bool(slot.cp_ok):state_text="CP";state_key="wait"
				elif bool(slot.ready):state_text="Sẵn";state_key="ready"
			var words=name_text.split(" ",false)
			var short_text=str(k+1)+" "+str(words[0]).left(3) if not words.is_empty() else str(k+1)
			cell.text=short_text+"\n"+state_text
			cell.tooltip_text=name_text+" • "+state_text+" • AI tự sử dụng"
			if str(cell.get_meta("visual_state",""))!=state_key:
				cell.set_meta("visual_state",state_key)
				var bg=Color("#786238") if state_key=="active" else Color("#264f4b") if state_key=="ready" else Color("#202a32")
				var element_color=CombatFeedback.element_color(str(slot.get("element","neutral")))
				var edge=element_color if state_key in ["active","ready"] else element_color.darkened(0.62)
				var chip=combat_panel(bg,edge,3)
				chip.content_margin_left=1
				chip.content_margin_right=1
				chip.content_margin_top=0
				chip.content_margin_bottom=0
				cell.add_theme_stylebox_override("normal",chip)
				cell.add_theme_color_override("font_color",element_color if state_key in ["active","ready"] else Color("#aebbc2"))
	for action in ult_actions:
		var a=sim.actors[action.index]
		var s=sim.effective_skill(a,action.skill)
		action.button.disabled=paused or a.hp<=0 or (not sim.use_depth and not sim.ready(a,s))
		var requested=sim.ultimate_requests.get(a.uid,"")==action.skill
		var reason=sim.ultimate_reason(a,action.skill)
		if reason.begins_with("Hồi"):reason="Hồi %.1fs" % battle_seconds(float(a.cooldowns.get(action.skill,0)))
		var auto_mode=sim.player_ultimate_auto(a)
		var ready_now=reason=="Sẵn sàng"
		var casting=reason=="Đang thi triển"
		var mode_text="Đã chọn" if requested else "Thi triển" if casting else "Sẵn sàng" if ready_now else reason
		action.button.text=("Hủy • " if requested else "Auto • " if auto_mode else "")+str(reg.names[action.skill].name_vi)+" · "+("Sẵn" if ready_now else "Đang dùng" if casting else "Đã chọn" if requested else "CP" if reason=="Chờ CP" else "Hồi" if reason.begins_with("Hồi") else "Chờ")
		action.button.tooltip_text=str(reg.names[action.skill].name_vi)+" • "+reason+" • Bấm để chuyển ninja sang thủ công và chọn/hủy tuyệt kỹ."
		var state_key="casting" if casting else "queued" if requested else "ready" if ready_now else "wait"
		var pulse=0.5+0.5*sin(float(Time.get_ticks_msec())*0.008)
		var style_key=state_key+str(int(pulse*3.0)) if ready_now else state_key
		if str(action.button.get_meta("visual_state",""))!=style_key:
			action.button.set_meta("visual_state",style_key)
			if not battle_ult_styles.has(style_key):
				var style=combat_panel(Color("#956a25").lerp(Color("#d49b3b"),pulse) if ready_now else Color("#54472d") if requested else Color("#355c66") if casting else Color("#242d36"),Color("#ffe7a5") if ready_now or requested else Color("#7dd9df") if casting else Color("#53626d"),5)
				style.content_margin_top=2
				style.content_margin_bottom=2
				if ready_now:style.set_border_width_all(2);style.shadow_color=Color(1.0,0.70,0.20,0.36);style.shadow_size=4
				battle_ult_styles[style_key]=style
			action.button.add_theme_stylebox_override("normal",battle_ult_styles[style_key])
			action.button.add_theme_color_override("font_color",Color("#fff2c6") if ready_now or requested else Color("#dbe9ee"))
	for action in form_actions:
		var a=sim.actor_by_uid(int(action.uid))
		action.button.disabled=paused or not sim.form_ready(a,action.form,true)
		var cd=float(a.form_cooldowns.get(action.form,0))
		action.button.text="Biến thân "+str(reg.forms.get(str(action.form),{}).get("name_vi","Thức tỉnh"))+(" • %.1fs" % battle_seconds(cd) if cd>0 else "")
	update_battle_inspector()
	if battle_details and not observation_mode:log_label.text="\n".join(sim.log.slice(maxi(0,sim.log.size()-8)))

func ninja_mastery_total(ninja:Dictionary) -> int:
	var total=0
	for mastery in ninja.get("skill_mastery",{}).values():total+=int(mastery)
	return total

func ninja_growth_snapshot(ninja:Dictionary) -> Dictionary:
	return {"level":int(ninja.get("level",1)),"xp":int(ninja.get("xp",0)),"mastery":ninja_mastery_total(ninja),"permanent":ninja.get("permanent",{}).duplicate(true)}

func finish(won: bool) -> void:
	if sim==null:return
	if combat_video_mode:print("NARU_VIDEO_RESULT stage=",selected_stage," won=",won," logical_s=",sim.ticks*0.05," normal_speed_s=",battle_seconds(sim.ticks*0.05)," wall_s=",float(Time.get_ticks_msec()-battle_clock_started_ms)/1000.0," tempo=",BATTLE_TEMPO)
	if review_mode:
		sim=null
		review_mode=false
		settings_screen("Kết thúc trận review mỹ thuật • không lưu thưởng")
		return
	var capture_battle=beast_capture_mode
	var capture_id=beast_capture_id
	var capture_ninja=beast_capture_ninja
	var ok=store.finish_beast_capture(reg,event_id,won) if capture_battle else store.finish_stage(reg,battle_stage,event_id,won,sim.counts,sim.mastery_counts,sim.action_stats,sim.passive_mastery)
	var elapsed=battle_seconds(sim.ticks*0.05)
	var result_team=[capture_ninja] if capture_battle else store.state.team.duplicate()
	var contribution_rows=sim.contribution.duplicate(true)
	var outcome_reason=("Vĩ thú đã được thu phục" if ok else "Trận thắng chưa được lưu") if capture_battle and won else ("Đội bị hạ toàn bộ" if sim.outcome=="loss" else "Người chơi rút lui") if capture_battle else ("Địch bị hạ toàn bộ" if won else ("Đội bị hạ toàn bộ" if sim.outcome=="loss" else "Người chơi rút lui"))
	var combos=sim.combo_receipts.duplicate()
	var forms=sim.form_receipts.duplicate()
	for a in sim.actors:
		if not a.summon and a.side==0 and not contribution_rows.has(a.uid):contribution_rows[a.uid]={"id":a.id,"side":a.side,"damage":0,"heal":0,"taken":0,"absorbed":0,"control_applied_s":0}
	sim=null
	beast_capture_mode=false
	open_screen("results")
	var result_title="KẾT QUẢ CHƯA LƯU" if capture_battle and not ok else "THU PHỤC THÀNH CÔNG" if capture_battle and won else "PHONG ẤN THẤT BẠI" if capture_battle else "CHIẾN THẮNG" if won else "THẤT BẠI / RÚT LUI"
	var banner=PanelContainer.new()
	banner.custom_minimum_size.y=106
	banner.add_theme_stylebox_override("panel",combat_panel(Color(0.025,0.055,0.075,0.86),Color("#d8b46d") if won else Color("#b87878"),12))
	root.add_child(banner)
	var banner_row=HBoxContainer.new()
	banner_row.add_theme_constant_override("separation",16)
	banner.add_child(banner_row)
	var outcome=VBoxContainer.new()
	outcome.alignment=BoxContainer.ALIGNMENT_CENTER
	outcome.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	banner_row.add_child(outcome)
	var outcome_label=label(outcome,result_title,32)
	outcome_label.modulate=Color("#ffd28a") if won else Color("#e7a6a6")
	var battle_name=label(outcome,battle_display_name(),20)
	battle_name.modulate=Color("#e3e8e9")
	label(outcome,"%.1f giây  •  %s" % [elapsed,"Đã lưu kết quả" if ok else "Lỗi lưu kết quả"],16)
	e4_metric_grid(banner_row,[["Thời gian","%.1fs"%elapsed],["Combo",combos.size()],["Hình thái",forms.size()]],3)
	var team_strip=PanelContainer.new()
	team_strip.custom_minimum_size.y=84
	team_strip.add_theme_stylebox_override("panel",combat_panel(Color(0.04,0.075,0.09,0.74),Color("#687e7b"),10))
	root.add_child(team_strip)
	var team_row=HBoxContainer.new()
	team_row.add_theme_constant_override("separation",8)
	team_strip.add_child(team_row)
	for id in result_team:
		if not reg.ninjas.has(id):continue
		var member=VBoxContainer.new()
		member.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		member.alignment=BoxContainer.ALIGNMENT_CENTER
		team_row.add_child(member)
		var portrait=TextureRect.new()
		portrait.texture=art.texture("portraits/"+str(id)+".png")
		if portrait.texture==null:portrait.texture=art.texture("characters/"+str(id)+".png")
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size=Vector2(54,50)
		portrait.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		member.add_child(portrait)
		var short_name=str(reg.ninjas[id].name_vi).split(" (")[0]
		var member_name=label(member,short_name,12)
		member_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		member_name.modulate=quality_color(int(store.state.owned.get(id,{}).get("quality",1)))
	var rows=scroll_rows(root)
	label(rows,outcome_reason,18)
	if capture_battle and not won:label(rows,"Ấn phong ấn đã tiêu cho trận này.",16)
	label(rows,"ĐÓNG GÓP TRONG TRẬN",20).modulate=Color("#ffd28a")
	for entry in contribution_rows.values():
		if int(entry.side)!=0:continue
		var result_row=ui_card_row(rows,Color("#65748a"))
		var result_name=label(result_row,str(reg.ninjas.get(entry.id,{}).get("name_vi","Thông linh thú" if entry.get("summon",false) else "Ninja")),16)
		result_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label(result_row,"ST %.0f • Hồi %.0f • Nhận %.0f • Chặn %.0f • CC %.1fs" % [entry.damage,entry.heal,entry.taken,entry.absorbed,entry.control_applied_s],16)
	if won and ok:
		var reward_lines=[]
		for reward in last_reward:reward_lines.append("%s +%d" % [reg.resources[reward.resource_id].name_vi,int(reward.qty)])
		label(rows,"Phần thưởng • "+(", ".join(reward_lines) if not reward_lines.is_empty() else "Đã nhận"),18)
		if not store.state.reward_inbox.is_empty():label(rows,"Tài nguyên vượt sức chứa được giữ trong Kho. Nhận tại Thưởng chờ.",16)
	if won and ok and not capture_battle:
		label(rows,"Tăng trưởng ninja",19)
		for id in last_growth:
			if not store.state.owned.has(id):continue
			var before:Dictionary=last_growth[id]
			var after:Dictionary=store.state.owned[id]
			var changes=[]
			var full_changes=[]
			var old_level=int(before.get("level",1))
			var new_level=int(after.get("level",old_level))
			if new_level>old_level:
				changes.append("Cấp %d lên %d" % [old_level,new_level])
				var xp_need=WorldQuotes.xp_need(new_level,int(after.get("realm",0)))
				full_changes.append("XP còn %d/%d" % [int(after.get("xp",0)),xp_need])
			else:
				var xp_delta=int(after.get("xp",0))-int(before.get("xp",0))
				if xp_delta>0:changes.append("XP +%d" % xp_delta)
			var mastery_delta=ninja_mastery_total(after)-int(before.get("mastery",0))
			if mastery_delta>0:changes.append("Thành thạo +%d" % mastery_delta)
			var stat_changes=[]
			for stat in after.get("permanent",{}):
				var delta=float(after.permanent[stat])-float(before.get("permanent",{}).get(stat,0))
				if delta>0.00001:stat_changes.append("%s +%.3f" % [stat_title(stat),delta])
			if not stat_changes.is_empty():
				changes.append_array(stat_changes.slice(0,2))
				if stat_changes.size()>2:changes.append("+%d chỉ số" % (stat_changes.size()-2))
				full_changes.append_array(stat_changes)
			if changes.is_empty():changes.append("Không có tiến trình mới")
			var result_row=ui_card_row(rows,Color("#65748a"))
			var result_name=label(result_row,str(reg.ninjas[id].name_vi),15)
			result_name.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.20,135,230)
			result_name.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
			var progress=label(result_row," • ".join(PackedStringArray(changes)),14)
			progress.custom_minimum_size.x=0
			progress.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			progress.tooltip_text=" • ".join(PackedStringArray(changes+full_changes))
	var row=HBoxContainer.new()
	root.add_child(row)
	if capture_battle:
		if not ok:
			button(row,"Thử lưu kết quả",func():beast_detail(capture_id,"Thu phục thành công" if store.finish_beast_capture(reg,event_id,won) and won else "Đã lưu kết quả trận đấu" if store.state.ledger.get(event_id,{}).get("status","") in ["win","loss"] else "Chưa thể lưu kết quả"))
		else:
			button(row,"Về vĩ thú",func():beast_detail(capture_id,"Thu phục thành công" if won else "Trận thu phục kết thúc"))
			if not won and store.beast_capture_reason(reg,capture_ninja,capture_id)=="":button(row,"Thử lại",func():start_beast_capture_battle(capture_id,capture_ninja))
	else:
		button(row,"Việc tiếp theo",journey_screen)
		button(row,"Về làng",menu)
		button(row,"Cốt truyện",campaign)
		var expedition=str(store.state.ledger.get(event_id,{}).get("expedition",""))
		var tower_floor=int(store.state.ledger.get(event_id,{}).get("tower_floor",0))
		if tower_floor>0:button(row,"Về tháp",tower_screen)
		elif expedition.is_empty():button(row,"Đánh lại",func():start_battle(reg.stages[battle_stage.id]))
		else:button(row,"Về phó bản",expedition_screen)
		var next_id="STG-%03d" % (int(battle_stage.id.right(3))+1)
		if tower_floor==0 and expedition.is_empty() and won and ok and reg.stages.has(next_id):button(row,"Ải tiếp theo",func():start_battle(reg.stages[next_id]))

func skill_screen(id: String,message: String="") -> void:
	open_screen("skill_tree")
	var layout=ninja_feature_layout(id,"NHẪN THUẬT","Phát triển kỹ năng của ninja.")
	var content:VBoxContainer=layout.content
	var skill_nav=HBoxContainer.new()
	content.add_child(skill_nav)
	button(skill_nav,"Trở về",func():growth_detail(id))
	button(skill_nav,"Nội tại",func():passive_screen(id))
	button(skill_nav,"Trang bị",func():ninja_gear_screen(id))
	if not message.is_empty():label(content,message,16)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for skill_id in reg.ninjas[id].skills+reg.ninjas[id].additional_skill_ids:
		var sk=store.skill_progress(store.state.owned[id],skill_id)
		var row=ui_card_row(rows,Color("#65748a"))
		row.custom_minimum_size.y=56
		var overlay=reg.p2_skills.get(skill_id,{})
		var shown=str(reg.p2_design[skill_id].name_vi) if not overlay.is_empty() else str(reg.names[skill_id].name_vi)
		var name_label=label(row,"%s | Giai %d • Cấp %d • Thành thạo %d" % [shown,int(sk.grade),int(sk.level),int(store.state.owned[id].skill_mastery.get(skill_id,0))],16)
		name_label.tooltip_text=shown
		name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		if not store.skill_allowed(reg,id,skill_id):
			var trial_id=str(reg.names[skill_id].unlock_require.challenge_id)
			var req=reg.names[skill_id].unlock_require
			var p=store.state.owned[id]
			var prereq=store.skill_progress(p,str(req.prior_skill_id))
			var detail="Cảnh %d/%d · Giai %d/%d · Thành thạo %d/%d"%[int(p.realm),int(reg.trials[trial_id].requires_realm),int(prereq.grade),int(req.grade),int(p.skill_mastery.get(req.prior_skill_id,0)),int(req.mastery)]
			name_label.text+="\n"+detail
			name_label.tooltip_text=detail
			var trial_button=button(row,"Thử thách mở khóa",func():skill_screen(id,"Đã mở" if store.run_trial(reg,id,trial_id) else "Chưa thắng hoặc chưa đủ điều kiện"))
			trial_button.disabled=not store.trial_ready(reg,id,trial_id)
		elif reg.skill_policies.has(skill_id):
			var book=store.skill_book(reg,skill_id)
			var quote=WorldQuotes.skill_batch(int(sk.level),int(sk.grade),int(store.state.inventory.get(book,0)),20)
			var single=button(row,"+1 (%d)" % WorldQuotes.level_cost(int(sk.level),int(sk.grade)),func():skill_screen(id,"Đã tăng cấp" if store.upgrade_skill(reg,id,skill_id) else "Thiếu sách hoặc đủ cấp"))
			single.disabled=int(quote.count)==0
			single.tooltip_text=reg.resources[book].name_vi
			var bulk=button(row,"+%d (%d)" % [int(quote.count),int(quote.cost)],func():skill_screen(id,"Đã tăng cấp" if store.upgrade_skill(reg,id,skill_id,20) else "Thiếu sách"))
			bulk.disabled=int(quote.count)<2
			bulk.tooltip_text=reg.resources[book].name_vi
			var grade_cost=WorldQuotes.advance_cost(int(sk.grade))
			var grade=button(row,"Giai %d • %.0f%%" % [grade_cost,100*WorldQuotes.grade_chance(int(sk.grade),int(sk.fails))],func():skill_screen(id,{"success":"Thành công","failure":"Thất bại, tăng bảo hiểm","locked":"Chưa đủ điều kiện","error":"Lỗi lưu"}[store.advance_skill(reg,id,skill_id)]))
			grade.disabled=int(sk.level)<20 or int(store.state.inventory.get("RES-130",0))<grade_cost
			grade.tooltip_text=reg.resources["RES-130"].name_vi+" • bảo hiểm "+str(sk.fails)+"/4"
			for branch in reg.skill_policies[skill_id].branches:
				if int(sk.grade)>=int(branch.unlock_grade) and str(sk.branch).is_empty():
					button(row,str(branch.name_vi),func():skill_screen(id,"Đã chọn nhánh" if store.choose_skill_branch(reg,id,skill_id,branch.id) else "Không thể chọn"))

func gear_screen(message: String="") -> void:
	gear_detail_return_ninja_id=""
	open_screen("gear")
	label(root,"TRANG BỊ • kho cá nhân",30)
	label(root,message,18)
	var nav=HBoxContainer.new()
	root.add_child(nav)
	button(nav,"Trở về kho",inventory_screen)
	button(nav,"Công thức chế tạo",gear_craft_screen)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	if store.state.gear_instances.is_empty():label(rows,"Chưa có trang bị. Cần mở Xưởng chế tạo và đủ nguyên liệu.",18)
	for id in store.state.gear_instances:
		var g=store.state.gear_instances[id]
		button(rows,"%s +%d | Tinh luyện %d | %s" % [reg.gear_templates[g.template_id].name_vi,int(g.enhance),int(g.refine),reg.ninjas[g.owner].name_vi if not str(g.owner).is_empty() else "Chưa mặc"],func():gear_detail(id))

func gear_craft_screen() -> void:
	open_screen("craft")
	label(root,"CÔNG THỨC TRANG BỊ",30)
	label(root,"Chọn phẩm chất, tìm nhẫn cụ, kiểm tra nguyên liệu và đặt sản xuất từ chuỗi chế tạo.",16)
	var filters=HBoxContainer.new()
	root.add_child(filters)
	button(filters,"Trở về",func():gear_screen())
	var query=LineEdit.new()
	query.placeholder_text="Tìm tên nhẫn cụ"
	query.text=gear_filter_query
	query.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	filters.add_child(query)
	var quality=OptionButton.new()
	quality.add_item("Mọi phẩm chất")
	for tier in range(1,9):quality.add_item("Giai "+str(tier))
	quality.select(gear_filter_quality)
	filters.add_child(quality)
	var ready=CheckButton.new()
	ready.text="Đủ nguyên liệu"
	ready.button_pressed=gear_filter_ready
	filters.add_child(ready)
	button(filters,"Lọc",func():gear_filter_query=query.text;gear_filter_quality=quality.selected;gear_filter_ready=ready.button_pressed;gear_craft_screen())
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for id in reg.gear_templates:
		var def=reg.gear_templates[id]
		if gear_filter_quality>0 and int(def.quality)!=gear_filter_quality:continue
		if not gear_filter_query.is_empty() and not (str(def.name_vi)+" "+id).to_lower().contains(gear_filter_query.to_lower()):continue
		if gear_filter_ready:
			var needed={}
			for item in def.craft.inputs:needed[item.resource_id]=int(needed.get(item.resource_id,0))+int(item.qty)
			if Village.level(store.state,str(def.craft.building_id))<=0 or not store.has_cost(needed):continue
		var row=HBoxContainer.new()
		rows.add_child(row)
		var b=button(row,"%s | %s" % [def.name_vi,cost_text(def.craft.inputs)],func():gear_screen("Đã chế tạo" if not store.craft_gear(reg,id).is_empty() else "Chưa đủ nguyên liệu"))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var material_cost={}
		for item in def.craft.inputs:material_cost[item.resource_id]=int(material_cost.get(item.resource_id,0))+int(item.qty)
		b.disabled=int(store.state.building_states.get(def.craft.building_id,{}).get("level",0))<=0 or not store.has_cost(material_cost)
		button(row,"Nguồn nguyên liệu",func():gear_material_screen(id))
		if int(def.quality)==1:
			var q=store.starter_gear_cost(reg,id)
			var early=button(row,"Gói trang bị khởi đầu • 180 Ryo",func():gear_screen("Đã chế trang bị khởi đầu" if not store.craft_gear(reg,id,true).is_empty() else "Chưa đủ điều kiện"))
			early.tooltip_text="Tổng bộ cấp 2, Học viện; "+("3 gỗ + 2 quặng sắt" if def.craft.building_id=="BLD-017" else "3 gỗ + 2 chakra")
			early.disabled=Village.level(store.state,"BLD-001")<2 or Village.level(store.state,"BLD-002")==0 or not store.has_cost(q)

func gear_detail(id: String,message: String="") -> void:
	open_screen("gear_detail")
	var g=store.state.gear_instances[id]
	var def=reg.gear_templates[g.template_id]
	label(root,"%s +%d" % [def.name_vi,int(g.enhance)],30)
	label(root,"Phẩm %d | Tinh luyện %d | Tiến hóa %d | Bảo hiểm %d/20" % [int(g.quality),int(g.refine),int(g.evolution),int(g.fails)],18)
	button(root,"Thuộc tính / bộ trang bị",func():affix_screen(id))
	label(root,message,18)
	var row=HBoxContainer.new()
	root.add_child(row)
	var quote=WorldQuotes.enhancement_cost(int(g.enhance))
	label(root,"Cường hóa: %d Ryo + %d đá • %.1f%% thành công" % [int(quote["RES-001"]),int(quote["RES-113"]),100*WorldQuotes.enhancement_chance(int(g.enhance),int(g.fails))],16)
	var enhance=button(row,"Cường hóa",func():gear_detail(id,store.enhance_gear(id)))
	enhance.disabled=not store.has_cost(quote)
	var protected_button=button(row,"Bảo hộ +1 bùa",func():gear_detail(id,store.enhance_gear(id,true)))
	protected_button.disabled=not store.has_cost(WorldQuotes.enhancement_cost(int(g.enhance),true))
	button(row,"Tinh luyện",func():gear_detail(id,"Đã tinh luyện" if store.refine_gear(id) else "Thiếu nguyên liệu"))
	button(row,"Tiến hóa",func():gear_detail(id,"Đã tiến hóa" if store.refine_gear(id,true) else "Thiếu nguyên liệu"))
	var refunds=Activities.salvage_quote(reg,store.state,id)
	if not refunds.is_empty():
		var salvage_cost=[]
		for resource in refunds:salvage_cost.append(str(reg.resources[resource].name_vi)+" ×"+str(refunds[resource]))
		button(root,"Tháo dỡ (mất trang bị): "+", ".join(PackedStringArray(salvage_cost)),func():salvage_confirm_screen(id))
	var return_ninja=gear_detail_return_ninja_id if not gear_detail_return_ninja_id.is_empty() else str(g.owner)
	button(root,"Trở về",func():ninja_gear_screen(return_ninja) if not return_ninja.is_empty() else gear_screen())
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for ninja in store.state.owned:
		var b=button(rows,("Tháo khỏi " if g.owner==ninja else "Mặc cho ")+str(reg.ninjas[ninja].name_vi),func():gear_detail(id,"Đã cập nhật" if store.equip_gear(reg,ninja,id) else "Hãy tháo khỏi chủ cũ"))
		b.disabled=not str(g.owner).is_empty() and g.owner!=ninja
	for gem in reg.gear_rules.socket.gems:
		var resource=str(gem.resource_id)
		var gems=HBoxContainer.new()
		rows.add_child(gems)
		var resource_name=str(reg.resources[resource].name_vi)
		button(gems,"Khảm "+resource_name+" ("+str(store.state.inventory.get(resource,0))+")",func():gear_detail(id,"Đã khảm" if store.socket_gear(reg,id,resource) else "Thiếu đá hoặc ô trống"))
		if resource in g.gems:button(gems,"Tháo "+resource_name,func():gear_detail(id,"Đã tháo" if store.socket_gear(reg,id,resource,true) else "Lỗi"))

func salvage_confirm_screen(id:String) -> void:
	open_screen("gear_detail")
	var refunds=Activities.salvage_quote(reg,store.state,id)
	label(root,"THÁO DỠ TRANG BỊ",26)
	if refunds.is_empty():label(root,"Trang bị không thể tháo dỡ.",18)
	else:
		label(root,"Thao tác không thể hoàn tác. Chỉ thu hồi 50% nguyên liệu, làm tròn xuống.",18)
		for resource in refunds:label(root,str(reg.resources[resource].name_vi)+" ×"+str(refunds[resource]),18)
		button(root,"Xác nhận tháo dỡ",func():gear_screen("Đã tháo dỡ" if store.salvage_gear(reg,id) else "Không đủ điều kiện"))
	button(root,"Hủy",func():gear_detail(id))

func awakening_screen(id: String,message: String="") -> void:
	open_screen("awakening")
	var p=store.state.owned[id]
	var layout=ninja_feature_layout(id,"THỨC TỈNH","Thành thạo %d • Thiên phú %s" % [store.total_mastery(p),talent_display_name(str(p.get("talent","")))])
	var content:VBoxContainer=layout.content
	var nav=HBoxContainer.new()
	content.add_child(nav)
	button(nav,"Hình thái",func():forms_screen(id))
	button(nav,"Về phát triển ninja",func():growth_detail(id))
	if not message.is_empty():label(content,message,16)
	if int(p.quality)<8:
		var rule=reg.growth.quality_upgrade_steps[int(p.quality)-1]
		var quality=PanelContainer.new()
		quality.add_theme_stylebox_override("panel",combat_panel(Color("#26342f"),Color("#ba9b63"),8))
		content.add_child(quality)
		var quality_body=VBoxContainer.new()
		quality.add_child(quality_body)
		label(quality_body,"TIẾN HÓA PHẨM CHẤT",19).modulate=Color("#f5d39a")
		label(quality_body,"Cảnh %d • thành thạo %d • mảnh %d/%d • %s" % [int(rule.min_realm),int(rule.min_mastery),int(p.shards),int(rule.shards),cost_text(rule.resources)],15)
		var resources={}
		for item in rule.resources:resources[str(item.resource_id)]=int(item.qty)
		var quality_actions=HBoxContainer.new()
		quality_body.add_child(quality_actions)
		var trial=button(quality_actions,"Thử thách",func():awakening_screen(id,"Thắng thử thách" if store.quality_trial(reg,id) else "Chưa đủ điều kiện hoặc chưa thắng"))
		trial.disabled=int(p.realm)<int(rule.min_realm) or store.total_mastery(p)<int(rule.min_mastery) or p.quality_trials.has(str(p.quality))
		var evolve=button(quality_actions,"Tiến hóa phẩm chất",func():awakening_screen(id,"Đã tiến hóa" if store.evolve_quality(reg,id) else "Chưa đủ điều kiện"))
		evolve.disabled=int(p.realm)<int(rule.min_realm) or store.total_mastery(p)<int(rule.min_mastery) or not p.quality_trials.has(str(p.quality)) or int(p.shards)<int(rule.shards) or not store.has_cost(resources)

func forms_screen(id: String,message: String="") -> void:
	open_screen("forms")
	var p=store.state.owned[id]
	var layout=ninja_feature_layout(id,"HÌNH THÁI","Kích hoạt hình thái trong chiến đấu.")
	var content:VBoxContainer=layout.content
	var nav=HBoxContainer.new()
	content.add_child(nav)
	button(nav,"Về thức tỉnh",func():awakening_screen(id))
	button(nav,"Về phát triển ninja",func():growth_detail(id))
	if not message.is_empty():label(content,message,16)
	var form_rows=scroll_rows(content)
	if reg.ninjas[id].form_ids.is_empty():label(form_rows,"Chưa có hình thái riêng cho ninja này.",17)
	for form_id in reg.ninjas[id].form_ids:
		var form=reg.forms[form_id]
		var card=ui_card_row(form_rows,Color("#b29461"))
		var details=VBoxContainer.new()
		details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.add_child(details)
		label(details,str(form.name_vi),18).modulate=Color("#ffdda5")
		var runtime=reg.p2_forms.get(form_id,{})
		var mode=str(runtime.get("activation",{}).get("mode",reg.form_rules.get(form_id,{}).get("activation","skill_trigger")))
		var mode_text="Tự kích hoạt theo kỹ năng" if mode=="skill_trigger" else "Có thể kích hoạt trong trận" if mode in ["manual_stance","hp_threshold_or_manual"] else "Kích hoạt theo điều kiện chiến đấu"
		label(details,"Cảnh %d • %d %s • %s" % [int(form.unlock_realm),int(form.resource_count),reg.resources[form.require_resource].name_vi,mode_text],15)
		if form_id in p.forms:
			label(card,"ĐÃ MỞ",15).modulate=Color("#9fd38e")
		else:
			var cost={str(form.require_resource):int(form.resource_count)}
			var unlock=button(card,"Mở hình thái",func():forms_screen(id,"Đã mở hình thái" if store.unlock_form(reg,id,form_id) else "Chưa đủ cảnh giới hoặc tinh hoa"))
			unlock.disabled=int(p.realm)<int(form.unlock_realm) or not store.has_cost(cost)
			unlock.tooltip_text="Cần cảnh %d và %d %s" % [int(form.unlock_realm),int(form.resource_count),reg.resources[form.require_resource].name_vi]

func village_screen(message: String="") -> void:
	home_screen(message)

func world_food_screen(message:String="") -> void:
	open_screen("inventory")
	label(root,"LƯƠNG THỰC • "+str(store.state.stamina)+"/120 thể lực",26)
	label(root,"Mật ong +4, Cơm nắm +6, Ramen +12; tối đa 36 thể lực từ thức ăn mỗi ngày. "+message,16)
	var rows=scroll_rows(root)
	for id in Activities.FOOD:
		var q=Activities.food_quote(store.state,id)
		var line=HBoxContainer.new()
		rows.add_child(line)
		var l=label(line,str(reg.resources[id].name_vi)+" • kho "+str(store.state.inventory.get(id,0))+" • còn "+str(q.remaining)+" hạn mức",17)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var eat=button(line,"Ăn +"+str(q.gain),func():world_food_screen("Đã hồi thể lực" if store.use_world_food(id) else "Chưa đủ điều kiện"))
		eat.disabled=not q.ready
		button(line,"Nguồn / chế biến",func():resource_detail(id))
	button(root,"Kho tài nguyên",inventory_screen)

func inventory_screen() -> void:
	open_screen("inventory")
	var resources=reg.resources.values()
	var groups=[
		{"id":"all","title":"Tất cả","categories":[]},
		{"id":"currency","title":"Tiền tệ","categories":["currency"]},
		{"id":"materials","title":"Nguyên liệu","categories":["raw","processed","craft"]},
		{"id":"living","title":"Sinh hoạt","categories":["food","herb"]},
		{"id":"ninja","title":"Phát triển ninja","categories":["training","evolution","bloodline"]},
		{"id":"chakra","title":"Chakra & phong ấn","categories":["chakra","seal","special"]}
	]
	var current_group:Dictionary=groups[0]
	for group in groups:
		if str(group.id)==inventory_group:current_group=group
	if not groups.any(func(group):return str(group.id)==inventory_group):inventory_group="all"
	var visible_count=0
	for r in resources:
		var matches_category=inventory_group=="all" or str(r.category) in current_group.categories
		var matches_query=inventory_query=="" or str(r.name_vi).to_lower().contains(inventory_query.to_lower())
		if matches_category and matches_query:visible_count+=1
	label(root,"KHO ĐỒ  •  %d vật phẩm" % visible_count,26)
	var row=HBoxContainer.new()
	root.add_child(row)
	var search=LineEdit.new()
	search.placeholder_text="Tìm vật phẩm"
	search.text=inventory_query
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(search)
	button(row,"Lọc",func():inventory_query=search.text;inventory_screen())
	button(row,"Trang bị sở hữu",gear_screen)
	button(row,"Thức ăn",world_food_screen)
	button(row,"Chế tạo",craft_screen)
	button(row,"Thưởng chờ nhận ("+str(store.state.reward_inbox.size())+")",reward_inbox_screen)
	var category_row=HBoxContainer.new()
	category_row.add_theme_constant_override("separation",5)
	root.add_child(category_row)
	for group in groups:
		var group_id=str(group.id)
		var tab=button(category_row,str(group.title),func():inventory_group=group_id;inventory_screen())
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.x=104
		tab.self_modulate=Color("#f4cc82") if inventory_group==group_id else Color.WHITE
	var group_caption=label(root,str(current_group.title).to_upper(),14)
	group_caption.modulate=Color("#e2c27f")
	var rows=scroll_rows(root)
	var grid=GridContainer.new()
	grid.columns=3
	rows.add_child(grid)
	for r in resources:
		var id=str(r.id)
		if inventory_group!="all" and not str(r.category) in current_group.categories:continue
		if inventory_query!="" and not str(r.name_vi).to_lower().contains(inventory_query.to_lower()):continue
		var amount=int(store.state.inventory.get(id,0))
		var cap=int(Village.capacity(store.state,id))
		var quantity_text=str(amount)
		if cap<1000000000000:quantity_text+=" / "+str(cap)
		var tile=button(grid,"%s\n%s" % [r.name_vi,quantity_text],func():resource_detail(id))
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size.y=68
		tile.tooltip_text=str(r.name_vi)+" • Nguồn / công dụng"
	if grid.get_child_count()==0:label(rows,"Không tìm thấy tài nguyên.",18)

func building_actions(rows:Control,id:String) -> void:
	match id:
		"BLD-001":button(rows,"Bản đồ nhẫn giới",world_screen)
		"BLD-002","BLD-003","BLD-004","BLD-005","BLD-006":button(rows,"Huấn luyện ninja",growth_screen)
		"BLD-007":button(rows,"Thử thách và bí quyển",resource_trials_screen)
		"BLD-008":button(rows,"Huyết kế",bloodline_screen)
		"BLD-009":button(rows,"Thức tỉnh ninja",growth_screen)
		"BLD-010":button(rows,"Chiêu mộ",recruit_screen)
		"BLD-011","BLD-013","BLD-014","BLD-015","BLD-016","BLD-018","BLD-019":
			button(rows,"Nguồn khai thác / chế tạo",craft_screen)
		"BLD-012":button(rows,"Lương thực",world_food_screen)
		"BLD-017":button(rows,"Rèn nhẫn cụ",gear_craft_screen)
		"BLD-020":button(rows,"Kho tài nguyên",inventory_screen)
		"BLD-021":button(rows,"Lệnh thương mại",trade_orders_screen)
		"BLD-022":button(rows,"Nhiệm vụ tuần",weekly_screen)
		"BLD-023":button(rows,"Tình báo",world_intelligence_screen)
		"BLD-024":button(rows,"Thử thách Boss",expedition_screen)
		"BLD-025":button(rows,"Tháp nhẫn thuật",tower_screen)
		"BLD-026":button(rows,"Thông linh thú",contract_screen)
		"BLD-027":button(rows,"Vĩ thú",beast_screen)
		"BLD-029":button(rows,"Ngoại giao",diplomacy_screen)

func return_from_building() -> void:
	match building_return_screen:
		"village_hub":village_hub()
		"resource_detail":resource_detail(building_return_resource)
		"craft":craft_screen()
		"production":world_projects_screen() if production_screen_mode=="projects" else production_center()
		"journey":journey_screen()
		"world":world_screen()
		"world_intelligence":world_intelligence_screen()
		"diplomacy":diplomacy_screen()
		"trade_orders":trade_orders_screen()
		"inventory":inventory_screen()
		"activities":activities_screen()
		"quest":quest_screen()
		"weekly":weekly_screen()
		"beasts":beast_screen()
		"beast_detail":beast_detail(building_return_beast)
		"gear_material":gear_material_screen(building_return_gear_material)
		_:home_screen()

func building_screen(id: String,message: String="") -> void:
	# Preserve the scene that led to this building across its tabs and operations.
	# Profession is a child detail that returns to this building, so keep its origin.
	if screen_id!="building" and screen_id!="profession":
		building_return_screen=screen_id
		building_return_resource=resource_detail_selected_id if screen_id=="resource_detail" else ""
		building_return_beast=beast_detail_selected_id if screen_id=="beast_detail" else ""
		building_return_gear_material=gear_material_selected_id if screen_id=="gear_material" else ""
	if building_worker_id!=id:
		building_worker_id=id
		building_tab=0
		building_worker_page=0
		building_worker_filter=""
	open_screen("building")
	store.advance_clock(reg,int(Time.get_unix_time_from_system()))
	var b=store.state.building_states[id]
	var def=reg.buildings[id]
	var heading=HBoxContainer.new()
	heading.add_theme_constant_override("separation",16)
	root.add_child(heading)
	var info=VBoxContainer.new()
	info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	info.alignment=BoxContainer.ALIGNMENT_CENTER
	heading.add_child(info)
	label(info,str(def.name_vi),30).modulate=Color("#ffdb9d")
	var status_text="Đang xây / nâng cấp" if not b.upgrade.is_empty() else "Đã xây" if int(b.level)>0 else "Chưa xây"
	label(info,status_text+" • Tình trạng %.0f%%" % (float(b.condition)*100),15)
	label(info,"Tổng bộ cấp %d • Chuyên môn %s%s" % [int(def.unlock_hq),str(reg.professions[Village.specialty(id)].name_vi)," • "+message if not message.is_empty() else ""],15)
	var cost=preload("res://game/village_service.gd").upgrade_cost(reg,store.state,id)
	var nav=HBoxContainer.new()
	nav.add_theme_constant_override("separation",8)
	root.add_child(nav)
	var upgrade=button(nav,"Xây / nâng cấp",func():building_screen(id,"Đã đặt lịch" if store.construct(reg,id) else "Chưa đủ điều kiện"))
	label(info,"Chi phí: %d Ryo • %d gỗ • %d đá" % [cost["RES-001"],cost["RES-006"],cost["RES-009"]],16)
	var construction=Village.construction_quote(reg,store.state,id)
	upgrade.disabled=not construction.ready
	upgrade.tooltip_text=str(construction.reason)
	var reason=label(info,str(construction.reason),15)
	reason.modulate=Color("#b9c5d4")
	reason.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if b.upgrade.is_empty():journey_shortages(root,Journey.missing(store.state,cost))
	if not b.upgrade.is_empty():label(root,"Còn %d giây" % int(b.upgrade.remaining),18)
	button(nav,"Làm mới",func():building_screen(id))
	if float(b.condition)<1:button(nav,"Sửa chữa",func():building_screen(id,"Đã sửa" if store.repair_building(reg,id) else "Thiếu Ryo"))
	button(nav,"‹ Quay lại",return_from_building)
	var tabs=HBoxContainer.new()
	root.add_child(tabs)
	var body=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",14)
	root.add_child(body)
	var visual=PanelContainer.new()
	visual.custom_minimum_size.x=330
	visual.add_theme_stylebox_override("panel",combat_panel(Color("#283742"),Color("#697d87"),8))
	body.add_child(visual)
	var display=VBoxContainer.new()
	visual.add_child(display)
	var tex=art.texture("environment/buildings/"+id+".png")
	if tex!=null:
		var img=TextureRect.new()
		img.texture=tex
		img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.custom_minimum_size.y=160
		img.size_flags_vertical=Control.SIZE_EXPAND_FILL
		display.add_child(img)
	var caption=label(display,str(def.name_vi),22)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var state_caption=label(display,status_text+" • "+str(int(b.level))+"/100",16)
	state_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	if int(b.level)==0:
		tabs.hide()
		label(rows,"CHƯA XÂY DỰNG",24).modulate=Color("#ffd39a")
		label(rows,"Xây công trình để mở các chức năng.",18)
		e4_metric_grid(rows,[["Tổng bộ yêu cầu",int(def.unlock_hq)],["Công thức",def.recipe_ids.size()]],2)
		label(rows,"Chuyên môn: "+str(reg.professions[Village.specialty(id)].name_vi),18)
		return
	for i in range(3):
		var tab=button(tabs,["Tổng quan","Chức năng" if def.recipe_ids.is_empty() else "Sản xuất","Nhân lực"][i],func():building_tab=i;building_screen(id))
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.disabled=building_tab==i
	if building_tab==0:
		label(rows,"Chuyên môn: "+str(reg.professions[Village.specialty(id)].name_vi),18)
		e4_metric_grid(rows,[["Cấp công trình",str(b.level)+"/100"],["Nhân lực",Village.workers(store.state,id).size()],["Công thức",def.recipe_ids.size()],["Tình trạng","%.0f%%"%(float(b.condition)*100)]],4)
		var actions=GridContainer.new()
		actions.columns=2
		rows.add_child(actions)
		building_actions(actions,id)
		for child in actions.get_children():
			if child is Button:child.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		if id=="BLD-028":button(rows,"Nghiên cứu công nghệ",world_projects_screen)
		button(rows,"Điều phối tất cả công trình",production_center)
		if id=="BLD-030":button(rows,"Gia cố phòng thủ",fortification_screen)
		return
	if building_tab==1:
		var waiting=b.get("waiting_orders",[])
		if not waiting.is_empty():
			label(rows,"HÀNG ĐỢI • "+str(waiting.size())+"/5 (chưa trừ nguyên liệu)",18)
			for index in range(waiting.size()):
				var order=waiting[index]
				var recipe=reg.recipes[order.recipe]
				var line=HBoxContainer.new()
				rows.add_child(line)
				var desc=label(line,str(reg.resources[recipe.output.resource_id].name_vi)+" × "+str(order.batches)+" mẻ",16)
				desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				button(line,"Bỏ lệnh",func():building_screen(id,"Đã bỏ" if store.remove_waiting_recipe(id,index) else "Lỗi"))
			label(rows,"Lệnh sau chỉ chạy khi xưởng rảnh. Nếu đang tự lặp, dừng lệnh hiện tại để xử lý hàng đợi.",15)
		label(rows,"SẢN XUẤT & CÔNG THỨC",20)
		if not b.production.is_empty():
			label(rows,"Đang sản xuất %s • còn %ds • %s" % [reg.resources[reg.recipes[b.production.recipe].output.resource_id].name_vi,int(b.production.remaining),"Tự lặp" if b.production.repeat else str(b.production.get("batches_left",1))+" mẻ"],18)
			if Village.target_reached(store.state,b.production,reg.recipes[b.production.recipe]) and b.production.reserved.is_empty():label(rows,"Đủ tồn kho mục tiêu • sẽ tự tiếp tục khi thiếu",16)
			elif b.production.reserved.is_empty():label(rows,"Đang chờ nguyên liệu",16)
			elif int(b.production.remaining)==0:label(rows,"Đang chờ chỗ trống trong kho",16)
			button(rows,"Dừng và hoàn nguyên liệu",func():building_screen(id,"Đã dừng; phần vượt kho ở Hộp thưởng" if store.cancel_production(id) else "Không thể dừng"))
		else:
			for recipe_id in def.recipe_ids:
				var recipe=reg.recipes[recipe_id]
				var card=PanelContainer.new()
				card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				rows.add_child(card)
				var recipe_body=VBoxContainer.new()
				card.add_child(recipe_body)
				var output=str(reg.resources[recipe.output.resource_id].name_vi)
				label(recipe_body,"%s ×%d (cấp %d)" % [output,int(recipe.output.qty),int(recipe.min_building_level)],18).modulate=Color("#ffdb9d")
				var q=Village.recipe_quote(store.state,recipe)
				var quote_text=[]
				for key in q.cost:quote_text.append("%s %d/%d" % [reg.resources[key].name_vi,int(store.state.inventory.get(key,0)),int(q.cost[key])])
				var materials=label(recipe_body,", ".join(PackedStringArray(quote_text)),15)
				materials.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				var row=HFlowContainer.new()
				recipe_body.add_child(row)
				materials.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				materials.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
				materials.tooltip_text=materials.text+" • "+str(q["yield"])+" sản phẩm / "+str(q.seconds)+"s • "+str(q.reason)
				var single=button(row,"Sản xuất",func():building_screen(id,"Đã đặt" if store.production(reg,id,recipe_id,false) else "Thiếu nguyên liệu hoặc nhân lực"))
				single.disabled=not q.ready
				button(row,"Nguồn",func():resource_detail(str(recipe.output.resource_id)))
				var batch=button(row,"5 mẻ",func():building_screen(id,"Đã đặt 5 mẻ" if store.production(reg,id,recipe_id,false,5) else "Chưa đủ điều kiện"))
				batch.disabled=not q.ready
				batch.tooltip_text="Đủ nguyên liệu ngay: "+str(q.affordable)+" mẻ. Mỗi mẻ trừ riêng; thiếu sẽ chờ."
				var auto=button(row,"Tự động",func():building_screen(id,"Đã bật" if store.production(reg,id,recipe_id,true) else "Chưa đủ điều kiện"))
				auto.disabled=not q.setup_ready
				var target=mini(Village.capacity(store.state,str(recipe.output.resource_id)),int(q["yield"])*20)
				var reserve_button=button(row,"Duy trì "+str(target),func():building_screen(id,"Đã đặt tồn kho mục tiêu" if store.production(reg,id,recipe_id,true,1,target) else "Chưa đủ điều kiện"))
				reserve_button.disabled=not q.setup_ready
				reserve_button.tooltip_text="Tự sản xuất đến mục tiêu, tự dừng khi đủ; không tự mua. "+str(q["yield"])+" / "+str(q.seconds)+"s"

		if def.recipe_ids.is_empty():
			label(rows,"Công trình chuyên chức năng, không có công thức sản xuất.",16)
			building_actions(rows,id)
			if id=="BLD-028":button(rows,"Nghiên cứu công nghệ",world_projects_screen)
			if id=="BLD-030":button(rows,"Gia cố phòng thủ",fortification_screen)
		return
	label(rows,"Chuyên môn: "+str(reg.professions[Village.specialty(id)].name_vi)+" • Nhân lực "+str(Village.workers(store.state,id).size())+"/"+str(1+floori(float(int(b.level)-1)/10.0)),16)
	label(rows,"Nhân lực (không ảnh hưởng đội chiến đấu)",20)
	var controls=HBoxContainer.new()
	rows.add_child(controls)
	var search=LineEdit.new()
	search.placeholder_text="Tìm ninja theo tên"
	search.text=building_worker_filter
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	controls.add_child(search)
	button(controls,"Tìm",func():building_worker_filter=search.text;building_worker_page=0;building_screen(id))
	var candidates=[]
	for ninja in Village.workers(store.state,id):
		if building_worker_filter.is_empty() or str(reg.ninjas[ninja].name_vi).to_lower().contains(building_worker_filter.to_lower()):candidates.append(ninja)
	for ninja in store.state.owned:
		if candidates.has(ninja):continue
		if not building_worker_filter.is_empty() and not str(reg.ninjas[ninja].name_vi).to_lower().contains(building_worker_filter.to_lower()):continue
		candidates.append(ninja)
	var last_page=maxi(0,ceili(float(candidates.size())/12.0)-1)
	building_worker_page=clampi(building_worker_page,0,last_page)
	var previous=button(controls,"Trước",func():building_worker_page-=1;building_screen(id))
	previous.disabled=building_worker_page==0
	label(controls,"%d/%d" % [building_worker_page+1,last_page+1],16)
	var next=button(controls,"Sau",func():building_worker_page+=1;building_screen(id))
	next.disabled=building_worker_page>=last_page
	for ninja in candidates.slice(building_worker_page*12,(building_worker_page+1)*12):
		var job=store.state.jobs.get(ninja,{})
		var card=PanelContainer.new()
		rows.add_child(card)
		var worker_body=VBoxContainer.new()
		card.add_child(worker_body)
		var worker_name=label(worker_body,str(reg.ninjas[ninja].name_vi)+(" • "+str(reg.buildings[job.building].name_vi) if reg.buildings.has(job.get("building","")) else " • Rảnh"),16)
		worker_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var row=HFlowContainer.new()
		worker_body.add_child(row)
		var options=OptionButton.new()
		for profession in reg.professions:
			options.add_item(str(reg.professions[profession].name_vi))
			options.set_item_metadata(options.item_count-1,profession)
			if profession==job.get("profession",Village.specialty(id)):options.select(options.item_count-1)
		row.add_child(options)
		button(row,"Phân công",func():building_screen(id,"Đã phân công" if store.assign_job(reg,ninja,id,str(options.get_selected_metadata())) else "Hết chỗ"))
		if job.get("building","")==id:
			button(row,"Thiên phú nghề",func():profession_screen(ninja,id))
			button(row,"Rút",func():building_screen(id,"Đã rút" if store.assign_job(reg,ninja,"","") else "Lỗi"))

func world_screen(message: String="") -> void:
	open_screen("world")
	label(root,"NHẪN GIỚI • 60 lãnh địa / 71 đường",26)
	var row=HBoxContainer.new()
	root.add_child(row)
	var map_tab=button(row,"Bản đồ",func():world_tab=0;world_screen())
	map_tab.disabled=world_tab==0
	var list_tab=button(row,"Lãnh địa",func():world_tab=1;world_screen())
	list_tab.disabled=world_tab==1
	var command_tab=button(row,"Điều phối",func():world_tab=2;world_screen())
	command_tab.disabled=world_tab==2
	var loc=label(row,"Hiện tại: "+str(reg.territories[store.state.world_location].name_vi)+" • "+message,16)
	loc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if world_tab==2:
		var grid=GridContainer.new()
		grid.columns=2
		grid.size_flags_vertical=Control.SIZE_EXPAND_FILL
		root.add_child(grid)
		activity_tile(grid,"Ngoại giao","Quan hệ giữa các làng.",diplomacy_screen, "environment/buildings/BLD-029.png")
		activity_tile(grid,"Đội viễn chinh / phòng thủ","Điều phối đội ninja.",squad_menu, "environment/buildings/BLD-003.png")
		activity_tile(grid,"Biên giới","Tình hình vùng biên.",frontier_screen, "environment/buildings/BLD-030.png")
		activity_tile(grid,"Tình báo","Thông tin nhẫn giới.",world_intelligence_screen, "environment/buildings/BLD-023.png")
		activity_tile(grid,"Phòng thủ","Bảo vệ làng.",fortification_screen, "environment/buildings/BLD-030.png")
		return
	if world_tab==1:
		var rows=scroll_rows(root)
		for id in reg.territories:
			var path=World.path(reg,store.state,store.state.world_location,id)
			if store.state.territory_states[id].discovered or not path.is_empty():
				var territory_state=store.state.territory_states[id]
				var owner_name="Trung lập" if territory_state.owner==null else str(reg.factions[territory_state.owner].name_vi)
				button(rows,str(reg.territories[id].name_vi)+" • "+owner_name,func():selected_territory=id;world_tab=0;world_screen())
		return
	var content=HBoxContainer.new()
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(content)
	var compact_world_map=get_viewport_rect().size.x<1040
	var map=Control.new()
	map.custom_minimum_size.x=500 if compact_world_map else 620
	map.custom_minimum_size.y=220 if compact_world_map else 320
	map.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	map.clip_contents=true
	content.add_child(map)
	var side_shell=ScrollContainer.new()
	side_shell.custom_minimum_size.x=280 if compact_world_map else 360
	side_shell.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(side_shell)
	var side=VBoxContainer.new()
	side.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	side_shell.add_child(side)
	var draw_map=func():
		map.draw_rect(Rect2(Vector2.ZERO,map.size),Color("#20353d"))
		for route in reg.routes:
			var a=world_point(map,route.from)
			var b=world_point(map,route.to)
			var known=store.state.territory_states[route.from].discovered and store.state.territory_states[route.to].discovered
			map.draw_line(a,b,Color("#c4a679") if known else Color("#43555b"),2.0 if known else 0.8,true)
		var map_labels:Array[String]=[]
		for id in reg.territories:
			var point=world_point(map,id)
			var t=store.state.territory_states[id]
			var color=Color("#62717a") if not t.discovered else Color("#e6b36b") if t.owner=="FAC-009" else Color("#7ba8a3")
			map.draw_circle(point,8 if id==selected_territory else 5,color)
			if id==store.state.world_location:map.draw_arc(point,12,0,TAU,32,Color.WHITE,2)
			if id==selected_territory:map.draw_arc(point,15,0,TAU,32,Color("#f6ca77"),2)
			var territory=reg.territories[id]
			if t.discovered and (id==selected_territory or id==store.state.world_location or str(territory.kind)=="village"):
				map_labels.append(id)
		map_labels.sort_custom(func(a:String,b:String)->bool:
			var a_priority=0 if a==store.state.world_location else 1 if a==selected_territory else 2
			var b_priority=0 if b==store.state.world_location else 1 if b==selected_territory else 2
			if a_priority!=b_priority:return a_priority<b_priority
			return a<b
		)
		var occupied_label_rects:Array[Rect2]=[]
		var label_size=11 if compact_world_map else 14
		for id in map_labels:
			var point=world_point(map,id)
			var name_text=str(reg.territories[id].name_vi)
			var label_width=ThemeDB.fallback_font.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size).x
			var baselines:Array[Vector2]=[
				Vector2(point.x+9,point.y-7),
				Vector2(point.x-label_width-9,point.y-7),
				Vector2(point.x+9,point.y+label_size+9),
				Vector2(point.x-label_width-9,point.y+label_size+9),
				Vector2(point.x-label_width*0.5,point.y-label_size-10),
				Vector2(point.x-label_width*0.5,point.y+label_size+10)
			]
			for baseline in baselines:
				var rect=Rect2(Vector2(baseline.x,baseline.y-label_size),Vector2(label_width+4,label_size+4))
				if rect.position.x<4 or rect.end.x>map.size.x-4 or rect.position.y<4 or rect.end.y>map.size.y-4:continue
				var overlaps=false
				for occupied in occupied_label_rects:
					if occupied.intersects(rect):overlaps=true;break
				if overlaps:continue
				occupied_label_rects.append(rect)
				map.draw_string(ThemeDB.fallback_font,baseline,name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size,Color("#f5e7c8"))
				break
	map.draw.connect(draw_map)
	map.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			var best=""
			var distance=22.0
			for id in reg.territories:
				var dist=event.position.distance_to(world_point(map,id))
				if dist<distance:distance=dist;best=id
			if best!="":selected_territory=best;world_screen())
	var t=store.state.territory_states[selected_territory]
	var d=reg.territories[selected_territory]
	var route=World.path(reg,store.state,store.state.world_location,selected_territory)
	label(side,str(d.name_vi) if t.discovered or not route.is_empty() else "Lãnh địa chưa khám phá",23)
	if t.discovered:
		label(side,"Sở hữu: "+("Trung lập" if t.owner==null else str(reg.factions[t.owner].name_vi)),17)
		label(side,"Phòng thủ: "+str(d.defense_rating),16)
	else:
		label(side,"Chưa khám phá",16)
	if t.discovered:label(side,"Đã thăm "+str(t.visits)+" lần • "+str(d.country),16)
	if t.discovered and t.owner=="FAC-009":
		var development=Projects.territory_quote(reg,store.state,selected_territory)
		var costs=[]
		for resource in development.cost:costs.append(str(reg.resources[resource].name_vi)+" "+str(development.cost[resource]))
		var upgrade=button(side,"Phát triển khai thác • %d/5 • +%.0f%%" % [int(development.level),100*float(development.bonus)],func():world_screen("Đã đầu tư" if store.develop_territory(reg,selected_territory) else "Chưa đủ điều kiện"))
		upgrade.disabled=not development.ready
		upgrade.tooltip_text=", ".join(PackedStringArray(costs))+" • Tốc độ khai thác +%.0f%% • %s" % [100*float(development.bonus),str(development.reason)]
		button(side,"Thuế khai thác "+str(t.get("tax_rate",0))+"%",func():territory_tax_screen(selected_territory))
	if not store.state.travel.is_empty():label(side,"Đang đi • "+str(store.state.travel.remaining)+" giây",16)
	elif selected_territory!=store.state.world_location and not route.is_empty():button(side,"Đi "+str(route.seconds)+" giây",func():world_screen("Đã xuất phát" if store.travel_to(reg,selected_territory) else "Không thể đi"))
	if selected_territory==store.state.world_location and t.owner!="FAC-009":
		var reason=World.capture_reason(reg,store.state,selected_territory,store.state.team,store.state.world_location,store.state.travel)
		var capture=button(side,"Chiếm lĩnh" if reason=="" else reason,func():world_screen(("Đã chiếm" if store.state.territory_states[selected_territory].owner=="FAC-009" else "Thất bại") if store.capture_territory(reg,selected_territory) else "Chưa đủ điều kiện"))
		capture.disabled=reason!=""
	label(side,"Bảo hộ làng: %d giây" % int(store.state.raid_protection),16)
	if t.discovered:
		for resource in d.resources:
			var key=str(resource.resource_id)
			label(side,str(reg.resources[key].name_vi)+" • sản lượng bản đồ "+str(resource.yield_per_tick),16)
			var q=World.harvest_quote(reg,store.state,selected_territory,key)
			if not q.is_empty():
				var b=button(side,"Thu hoạch ×1 • "+str(q.remaining)+"s",func():world_screen("Đã thu" if store.harvest_territory(reg,selected_territory,key) else "Thiếu điều kiện"))
				b.disabled=not q.ready
				b.tooltip_text=str(reg.buildings[q.building].name_vi)+" cấp "+str(q.level)+" và nhân lực"

func territory_tax_screen(id:String,message:String="") -> void:
	open_screen("world")
	var t=store.state.territory_states[id]
	label(root,"THUẾ KHAI THÁC • "+str(reg.territories[id].name_vi),26)
	label(root,"Đổi một phần sản lượng khai thác thực tế thành Ryo theo giá thanh lý. Không tạo thêm tài nguyên. "+message,16)
	var row=HBoxContainer.new()
	root.add_child(row)
	for rate in [0,10,20,30]:
		var choice=button(row,str(rate)+"%",func():territory_tax_screen(id,"Đã áp dụng" if store.set_territory_tax(id,rate) else "Không sở hữu vùng"))
		choice.disabled=t.owner!="FAC-009" or rate==int(t.get("tax_rate",0))
	label(root,"Thuế hiện tại "+str(t.get("tax_rate",0))+"% • Tổng Ryo thuế đã nhận "+str(store.state.get("tax_revenue",0)),18)
	var rows=scroll_rows(root)
	for source in reg.supply:
		if source.source_type!="territory":continue
		var resource_id=str(source.resource_id)
		var active=Projects.source_region(reg,store.state,resource_id)
		if active!=id:continue
		var q=Projects.levy_quote(reg,store.state,id,resource_id,int(source.base_yield))
		label(rows,str(reg.resources[resource_id].name_vi)+" • sản lượng nền "+str(source.base_yield)+" • nhận "+str(q.qty)+" vật phẩm + "+str(q.ryo)+" Ryo",16)
	label(rows,"Chỉ vùng có cấp phát triển cao nhất cung ứng mỗi loại tài nguyên. Số thực nhận phụ thuộc công trình và nhân lực; làm tròn thuế xuống.",15)
	button(root,"Nhẫn giới",world_screen)

func diplomacy_screen(message: String="") -> void:
	var rows=activity_rows("NGOẠI GIAO • 9 thế lực",message,func():world_screen(),"diplomacy","Ngoại giao","Nhẫn giới")
	screen_id="diplomacy"
	button(rows,"Lệnh thương mại tự động",trade_orders_screen)
	for id in reg.factions:
		if id=="FAC-009":continue
		var r=World.relation(store.state,"FAC-009",id)
		button(rows,"%s | %s | %d" % [reg.factions[id].name_vi,relation_label(str(r.state)),int(r.score)],func():faction_screen(id))

func trade_orders_screen(message:String="") -> void:
	open_screen("trade_orders")
	label(root,"THƯƠNG HỘI • LỆNH TỰ ĐỘNG",26)
	label(root,"Mỗi 6 giờ mô phỏng, tối đa 10 đơn vị/lệnh. Mua đến mục tiêu, bán phần dư. Giữ ít nhất 500 Ryo. "+message,16)
	var rows=scroll_rows(root)
	for slot_number in range(1,4):
		var slot=str(slot_number)
		var order=store.state.get("trade_orders",{}).get(slot,{})
		label(rows,"Lệnh "+slot+(" • chưa mở" if slot_number>World.order_limit(store.state) else " • "+("trống" if order.is_empty() else str(reg.factions[order.faction].name_vi)+" • "+str(reg.resources[order.resource].name_vi)+" • "+("mua" if order.buy else "bán")+" • mục tiêu "+str(order.target)+" • "+str(maxi(0,int(order.due)-int(store.state.simulation_seconds)))+"s")),18)
		if slot_number>World.order_limit(store.state):continue
		var line=HBoxContainer.new()
		rows.add_child(line)
		var faction=OptionButton.new()
		for faction_id in reg.factions:
			if faction_id=="FAC-009" or not World.relation(store.state,"FAC-009",faction_id).state in ["trade","allied"]:continue
			faction.add_item(str(reg.factions[faction_id].name_vi))
			faction.set_item_metadata(faction.item_count-1,faction_id)
		line.add_child(faction)
		var resource=OptionButton.new()
		for resource_id in reg.resources:
			if not reg.resources[resource_id].tradable or resource_id in ["RES-001","RES-002","RES-003","RES-004","RES-005"]:continue
			resource.add_item(str(reg.resources[resource_id].name_vi))
			resource.set_item_metadata(resource.item_count-1,resource_id)
		line.add_child(resource)
		var mode=OptionButton.new()
		mode.add_item("Mua đến")
		mode.add_item("Bán dư trên")
		line.add_child(mode)
		var target=SpinBox.new()
		target.min_value=1
		target.max_value=10000
		target.value=100
		line.add_child(target)
		var set_order=button(line,"Đặt lệnh",func():trade_orders_screen("Đã đặt" if store.set_trade_order(reg,slot,str(faction.get_selected_metadata()),str(resource.get_selected_metadata()),mode.selected==0,int(target.value)) else "Chưa đủ điều kiện"))
		set_order.disabled=faction.item_count==0
		if not order.is_empty():button(line,"Hủy",func():trade_orders_screen("Đã hủy" if store.remove_trade_order(slot) else "Lỗi"))
	button(root,"Thương hội",func():building_screen("BLD-021"))
	button(root,"Ngoại giao",diplomacy_screen)

func faction_screen(id: String,message: String="") -> void:
	open_screen("diplomacy")
	var r=preload("res://game/world_service.gd").relation(store.state,"FAC-009",id)
	label(root,"%s | Quan hệ %d | %s" % [reg.factions[id].name_vi,int(r.score),relation_label(str(r.state))],28)
	label(root,message,18)
	var row=HBoxContainer.new()
	root.add_child(row)
	var actions={"gift":"Tặng 200 Ryo","trade":"Hiệp định thương mại","ally":"Đồng minh","war":"Tuyên chiến","peace":"Đình chiến","break":"Hủy hiệp định"}
	for action in actions:button(row,actions[action],func():faction_screen(id,"Đã xử lý" if store.diplomatic_action(reg,id,action) else "Không đủ điều kiện"))
	button(root,"Trở về",func():diplomacy_screen())
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for resource in reg.resources:
		if not reg.resources[resource].tradable or resource in ["RES-001","RES-002","RES-003","RES-004","RES-005"]:continue
		var stock=int(store.state.faction_states[id].stock.get(resource,0))
		if stock==0 and int(store.state.inventory.get(resource,0))==0:continue
		var line=HBoxContainer.new()
		rows.add_child(line)
		label(line,"%s | NPC %d | Bạn %d" % [reg.resources[resource].name_vi,stock,int(store.state.inventory.get(resource,0))],16)
		var buy=preload("res://game/world_service.gd").price(reg,store.state,id,resource,true)
		var sell=preload("res://game/world_service.gd").price(reg,store.state,id,resource,false)
		button(line,"Mua 1 (%d)" % buy,func():faction_screen(id,"Đã mua" if store.trade_resource(reg,id,resource,1,true) else "Thiếu điều kiện giao thương"))
		button(line,"Bán 1 (%d)" % sell,func():faction_screen(id,"Đã bán" if store.trade_resource(reg,id,resource,1,false) else "Thiếu điều kiện giao thương"))
		var bulk_buy_cost=World.quote_trade(reg,store.state,id,resource,10,true)
		var bulk_sell_value=World.quote_trade(reg,store.state,id,resource,10,false)
		var buy_bulk=button(line,"Mua 10 (%d)" % bulk_buy_cost,func():faction_screen(id,"Đã mua" if store.trade_resource(reg,id,resource,10,true) else "Thiếu điều kiện giao thương"))
		buy_bulk.disabled=stock<10 or int(store.state.inventory.get("RES-001",0))<bulk_buy_cost
		var sell_bulk=button(line,"Bán 10 (%d)" % bulk_sell_value,func():faction_screen(id,"Đã bán" if store.trade_resource(reg,id,resource,10,false) else "Thiếu điều kiện giao thương"))
		sell_bulk.disabled=int(store.state.inventory.get(resource,0))<10

func activity_rows(title: String,message: String,back: Callable,screen_key:String="subscreen",page_title:String="Hoạt động",section_title:String="Phiêu lưu") -> VBoxContainer:
	open_screen(screen_key)
	scene_title.text=page_title
	e4_section_caption.text=section_title.to_upper()
	label(root,title,28)
	if not message.is_empty():label(root,message,18)
	var local_nav=HBoxContainer.new()
	root.add_child(local_nav)
	button(local_nav,"Trở về",back)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	return rows

func activity_tile(parent:Node,title_text:String,description:String,action:Callable,art_path:String="") -> void:
	var panel=PanelContainer.new()
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",combat_panel(Color(0.06,0.10,0.14,0.65),Color("#8e7954"),6))
	parent.add_child(panel)
	var content=VBoxContainer.new()
	content.add_theme_constant_override("separation",4)
	panel.add_child(content)
	var enter=button(content,title_text,action)
	enter.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	enter.add_theme_color_override("font_color",Color("#f5d39a"))
	if not art_path.is_empty():
		enter.size_flags_vertical=Control.SIZE_EXPAND_FILL
		enter.custom_minimum_size.y=84
		enter.add_theme_font_size_override("font_size",22)
		enter.add_theme_stylebox_override("normal",combat_panel(Color(0.08,0.12,0.17,0.30),Color("#7b6a50"),6))
		enter.add_theme_stylebox_override("hover",combat_panel(Color(0.20,0.24,0.28,0.65),Color("#e6c17f"),6))
		enter.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		enter.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		var tex=art.texture(art_path)
		if tex!=null:
			enter.icon=tex
			enter.expand_icon=true
			enter.add_theme_constant_override("icon_max_width",200)
	var description_label=label(content,description,14)
	description_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	description_label.size_flags_vertical=Control.SIZE_SHRINK_CENTER if not art_path.is_empty() else Control.SIZE_EXPAND_FILL

func activities_screen() -> void:
	open_screen("activities")
	label(root,"HOẠT ĐỘNG NINJA",28)
	label(root,"Thể lực "+str(store.state.stamina)+"/120 • Tháp "+str(store.state.get("tower_best",0))+"/30 • Chọn mục tiêu để phát triển đội ninja.",16)
	var grid=GridContainer.new()
	grid.columns=3
	grid.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(grid)
	activity_tile(grid,"Phó bản • 30","Tái chiến, biến thể địa hình và Boss tinh anh.",expedition_screen, "environment/buildings/BLD-024.png")
	activity_tile(grid,"Tháp nhẫn thuật • 30 tầng","Vượt tầng, nhận thưởng mốc một lần.",tower_screen, "environment/buildings/BLD-025.png")
	activity_tile(grid,"Thử thách tài nguyên","Đấu tay đôi để lấy tài nguyên chuyên biệt.",resource_trials_screen, "environment/buildings/BLD-014.png")
	activity_tile(grid,"Nhiệm vụ","Cốt truyện, tiến trình và thưởng hằng ngày.",quest_screen, "environment/buildings/BLD-022.png")
	activity_tile(grid,"Nhiệm vụ tuần","Sáu mục tiêu theo hoạt động thực tế.",weekly_screen, "environment/buildings/BLD-023.png")
	activity_tile(grid,"Phái ninja làm nhiệm vụ / thử thách tài nguyên","Phân công ninja thu thập nguyên liệu.",mission_screen, "environment/buildings/BLD-022.png")
	button(root,"Trở về",adventure_hub)

func tower_screen() -> void:
	open_screen("tower")
	label(root,"THÁP NHẪN THUẬT • "+str(store.state.get("tower_best",0))+"/30 tầng",26)
	label(root,"Vượt lần lượt các tầng. Thưởng lần đầu, không mở khóa cốt truyện và không nhận thưởng cốt truyện trùng.",16)
	var rows=scroll_rows(root)
	for floor_number in range(1,Activities.TOWER_MAX+1):
		var q=Activities.tower_quote(reg,store.state,floor_number)
		var line=HBoxContainer.new()
		rows.add_child(line)
		var enemy_level=0
		for npc in q.stage.enemy_ids:enemy_level=maxi(enemy_level,int(reg.npcs[npc].level))
		var l=label(line,"Tầng %02d • Địch cấp %d • %d thể lực • %s" % [floor_number,enemy_level,int(q.stage.stamina_cost),q.reason if not q.ready else "Sẵn sàng"],16)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		var enter=button(line,"Vào tầng",func():start_battle(q.stage,"",floor_number))
		enter.disabled=not q.ready
		enter.tooltip_text="Thưởng: "+cost_text(q.rewards)
	button(root,"Phó bản",expedition_screen)
	button(root,"Hoạt động",activities_screen)

func expedition_screen() -> void:
	open_screen("expeditions")
	label(root,"PHÓ BẢN",26)
	e4_metric_grid(root,[["Tái chiến",12],["Biến thể",12],["Thử thách Boss",6],["Thể lực",str(store.state.stamina)+"/120"]],4)
	var filter_row=HBoxContainer.new()
	root.add_child(filter_row)
	var filter=OptionButton.new()
	for name_text in ["Tất cả","Sẵn sàng","Tái chiến","Biến thể","Boss thường","Boss tinh anh"]:filter.add_item(name_text)
	filter.select(expedition_filter)
	filter_row.add_child(filter)
	var query=LineEdit.new()
	query.placeholder_text="Tên phó bản / vật phẩm"
	query.text=expedition_query
	query.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	filter_row.add_child(query)
	button(filter_row,"Lọc",func():expedition_filter=filter.selected;expedition_query=query.text;expedition_screen())
	var rows=scroll_rows(root)
	for item in WorldCatalog.all():
		var id=str(item.id)
		var q=WorldCatalog.quote(reg,store.state,id)
		if q.is_empty():continue
		if expedition_filter==1 and not q.ready:continue
		if expedition_filter==2 and item.has("base_id"):continue
		if expedition_filter==3 and (not item.has("base_id") or item.get("challenge",false)):continue
		if expedition_filter==4 and item.get("tier","")!="normal":continue
		if expedition_filter==5 and item.get("tier","")!="elite":continue
		if not expedition_query.is_empty() and not (str(item.name)+" "+str(reg.resources[item.resource].name_vi)).to_lower().contains(expedition_query.to_lower()):continue
		var panel=PanelContainer.new()
		panel.add_theme_stylebox_override("panel",combat_panel(Color("#202b32"),Color("#657b64") if q.ready else Color("#4b555b"),6))
		rows.add_child(panel)
		var line=HBoxContainer.new()
		panel.add_child(line)
		var desc=label(line,"%s • %s ×%d • %d thể lực | %s" % [item.name,reg.resources[item.resource].name_vi,int(item.qty),int(q.stamina),q.reason if not q.ready else "Sẵn sàng"],16)
		desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		desc.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		var encounter=WorldCatalog.battle_stage(reg,id)
		var enemies=[]
		for npc_id in encounter.enemy_ids:enemies.append(str(reg.ninjas[reg.npcs[npc_id].template_ninja_id].name_vi))
		desc.tooltip_text=desc.text+" • "+", ".join(PackedStringArray(enemies))+" • "+str(encounter.get("map_profile","standard"))
		button(line,"Chi tiết",func():expedition_detail(id))
		var enter=button(line,"Vào phó bản",func():start_battle(reg.stages[item.stage],id))
		enter.disabled=not q.ready
		button(line,"Vật phẩm",func():resource_detail(str(item.resource)))
	button(root,"Cốt truyện",campaign)
	button(root,"Tháp nhẫn thuật",tower_screen)

func expedition_detail(id:String) -> void:
	open_screen("expeditions")
	var q=WorldCatalog.quote(reg,store.state,id)
	var encounter=WorldCatalog.battle_stage(reg,id)
	if q.is_empty() or encounter.is_empty():expedition_screen();return
	label(root,str(q.row.name),28)
	label(root,"Thể lực "+str(q.stamina)+" • "+str(q.reason if not q.ready else "Sẵn sàng")+" • Địa hình "+str(encounter.get("map_profile","standard")),17)
	var rows=scroll_rows(root)
	label(rows,"ĐỘI HÌNH ĐỊCH",20)
	for npc_id in encounter.enemy_ids:
		var npc=reg.npcs[npc_id]
		var ninja=reg.ninjas[npc.template_ninja_id]
		label(rows,str(ninja.name_vi)+" • Cấp "+str(npc.level)+" • Phẩm "+str(clampi(int(ninja.initial_quality)+int(npc.quality_bonus),1,8))+" • Hệ số "+str(npc.stat_multiplier),17)
	label(rows,"PHẦN THƯỞNG",20)
	label(rows,"Thưởng tái chiến: "+cost_text(reg.stages[q.row.stage].repeat_rewards),16)
	label(rows,"Thưởng riêng: "+str(reg.resources[q.row.resource].name_vi)+" ×"+str(q.row.qty),17)
	label(rows,"Hồi sau quyết toán: "+str(int(q.row.cooldown)/3600)+" giờ mô phỏng",16)
	var enter=button(root,"Vào phó bản",func():start_battle(reg.stages[q.row.stage],id))
	enter.disabled=not q.ready
	button(root,"Danh sách phó bản",expedition_screen)

func resource_trials_screen() -> void:
	open_screen("resource_trials")
	label(root,"THÍ LUYỆN TÀI NGUYÊN",26)
	label(root,"Đấu tay đôi thực tế; chọn nguồn cần thu thập. Mỗi ninja có hồi chiêu riêng.",16)
	var rows=scroll_rows(root)
	for source in reg.supply:
		if not source.source_type in ["trial","bloodline_trial"]:continue
		var id=str(source.resource_id)
		var roster=store.trial_roster(reg,id)
		var line=HBoxContainer.new()
		rows.add_child(line)
		var desc=label(line,"%s • Tổng bộ %d • thưởng %d • %d ninja sẵn sàng" % [reg.resources[id].name_vi,int(source.source_min_hq),int(source.base_yield),roster.size()],16)
		desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button(line,"Chọn / đấu",func():resource_detail(id))
	button(root,"Hoạt động",activities_screen)

func world_projects_screen(message:String="") -> void:
	production_screen_mode="projects"
	open_screen("production")
	label(root,"PHÒNG NGHIÊN CỨU • 4 công nghệ",26)
	label(root,"Mỗi công nghệ 5 cấp; tốn nguyên liệu và yêu cầu cấp phòng nghiên cứu. "+message,16)
	var rows=scroll_rows(root)
	for project in Projects.PROJECTS:
		var id=str(project.id)
		var q=Projects.quote(store.state,id)
		var line=HBoxContainer.new()
		rows.add_child(line)
		var l=label(line,"%s • %d/5 • +%.0f%% | %s" % [project.name,int(q.level),100*float(q.bonus),project.description],16)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		var cost=[]
		for resource in q.cost:cost.append(str(reg.resources[resource].name_vi)+" "+str(q.cost[resource]))
		var upgrade=button(line,"Nghiên cứu",func():world_projects_screen("Đã nâng cấp" if store.upgrade_world_project(id) else "Chưa đủ điều kiện"))
		upgrade.disabled=not q.ready
		upgrade.tooltip_text=", ".join(PackedStringArray(cost))+" • "+str(q.reason)
	button(root,"Phòng nghiên cứu",func():building_screen("BLD-028"))
	button(root,"Điều phối sản xuất",production_center)

func production_center(message:String="") -> void:
	production_screen_mode="center"
	open_screen("production")
	label(root,"ĐIỀU PHỐI SẢN XUẤT",26)
	var built=0
	var active=0
	var stalled=0
	var waiting_total=0
	for b in store.state.building_states.values():
		if int(b.level)>0:built+=1
		if not b.production.is_empty():
			active+=1
			if b.production.reserved.is_empty() and not Village.target_reached(store.state,b.production,reg.recipes[b.production.recipe]):stalled+=1
		waiting_total+=b.get("waiting_orders",[]).size()
	label(root,"Đã xây %d/30   •   Đang sản xuất %d   •   Thiếu nguyên liệu %d   •   Chờ %d lệnh   %s" % [built,active,stalled,waiting_total,message],16)
	var nav=HBoxContainer.new()
	root.add_child(nav)
	button(nav,"Tất cả công thức",craft_screen)
	button(nav,"Nghiên cứu",world_projects_screen)
	button(nav,"Kho tài nguyên",inventory_screen)
	button(nav,"Làm mới",production_center)
	var filter=OptionButton.new()
	for name_text in ["Tất cả","Đã xây","Đang sản xuất","Cần xử lý","Chưa xây"]:filter.add_item(name_text)
	filter.select(production_filter)
	nav.add_child(filter)
	filter.item_selected.connect(func(index):production_filter=index;production_center())
	var rows=scroll_rows(root)
	for id in reg.buildings:
		var b=store.state.building_states[id]
		var def=reg.buildings[id]
		var needs_attention=int(b.level)>0 and (float(b.condition)<1 or (not def.recipe_ids.is_empty() and Village.worker_level(store.state,id)==0) or (not b.production.is_empty() and b.production.reserved.is_empty() and not Village.target_reached(store.state,b.production,reg.recipes[b.production.recipe])))
		if production_filter==1 and int(b.level)<=0:continue
		if production_filter==2 and b.production.is_empty():continue
		if production_filter==3 and not needs_attention:continue
		if production_filter==4 and int(b.level)>0:continue
		var panel=PanelContainer.new()
		panel.add_theme_stylebox_override("panel",combat_panel(Color("#202b32"),Color("#9c7752") if needs_attention else Color("#4b555b"),6))
		rows.add_child(panel)
		var line=HBoxContainer.new()
		panel.add_child(line)
		var status_text="Chưa xây • HQ "+str(def.unlock_hq) if int(b.level)==0 else "Cấp "+str(int(b.level))+" • "+str(Village.workers(store.state,id).size())+"/"+str(1+floori(float(int(b.level)-1)/10.0))+" nhân lực"
		if not b.upgrade.is_empty():status_text+=" • xây "+str(b.upgrade.remaining)+"s"
		if not b.get("waiting_orders",[]).is_empty():status_text+=" • Chờ "+str(b.waiting_orders.size())+" lệnh"
		if not b.production.is_empty():
			var job=b.production
			var recipe=reg.recipes[job.recipe]
			status_text+=" • "+str(reg.resources[recipe.output.resource_id].name_vi)
			if Village.target_reached(store.state,job,recipe) and job.reserved.is_empty():status_text+=" • Đủ tồn kho mục tiêu"
			elif job.reserved.is_empty():status_text+=" • Thiếu nguyên liệu"
			else:status_text+=" • "+str(job.remaining)+"s"
		var desc=label(line,str(def.name_vi)+" | "+status_text,16)
		desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		desc.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		desc.tooltip_text=desc.text
		if needs_attention:desc.add_theme_color_override("font_color",Color("#f1c88f"))
		button(line,"Quản lý",func():building_screen(id))
	button(root,"Về làng",menu)

func weekly_screen(message:String="") -> void:
	open_screen("weekly")
	label(root,"NHIỆM VỤ TUẦN • 6",26)
	label(root,"Tính theo hành động thực tế trong tuần, đổi tuần vào thứ Hai. "+message,16)
	var rows=scroll_rows(root)
	for item in Activities.WEEKLY:
		var id=str(item.id)
		var q=Activities.weekly_quote(store.state,id)
		var line=HBoxContainer.new()
		rows.add_child(line)
		var desc=label(line,"%s • %d/%d" % [item.name,int(q.count),int(item.count)],18)
		desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var claim=button(line,"Đã nhận" if q.claimed else "Nhận thưởng",func():weekly_screen("Đã nhận" if store.claim_weekly(id) else "Chưa đủ điều kiện"))
		claim.disabled=not q.ready
		claim.tooltip_text=cost_text(item.reward)
	button(root,"Nhiệm vụ",quest_screen)
	button(root,"Hoạt động",activities_screen)

func quest_screen(message: String="",focus_id: String="",return_resource_id: String="") -> void:
	quest_focus_id=focus_id
	if not focus_id.is_empty():quest_filter=0
	open_screen("quest")
	label(root,"NHIỆM VỤ",26)
	if not message.is_empty():label(root,message,16)
	var quest_nav=HBoxContainer.new()
	root.add_child(quest_nav)
	button(quest_nav,"Hoạt động",activities_screen)
	button(quest_nav,"Phái ninja / tài nguyên",mission_screen)
	button(quest_nav,"Nhiệm vụ tuần",weekly_screen)
	if not return_resource_id.is_empty():button(quest_nav,"Về nguồn tài nguyên",func():resource_detail(return_resource_id))
	var filter=OptionButton.new()
	for title_text in ["Tất cả","Có thể nhận","Chưa hoàn thành","Hằng ngày","Đã nhận"]:filter.add_item(title_text)
	filter.select(quest_filter)
	quest_nav.add_child(filter)
	var rows=scroll_rows(root)
	filter.item_selected.connect(func(index):quest_filter=index;quest_screen("","",return_resource_id))
	preload("res://game/content_service.gd").sync_day(store.state)
	for id in reg.quests:
		var q=reg.quests[id]
		if not quest_focus_id.is_empty() and str(id)!=quest_focus_id:continue
		var count=preload("res://game/content_service.gd").objective(reg,store.state,q)
		var done=store.state.quest_claimed.has(preload("res://game/content_service.gd").claim_key(store.state,q))
		if quest_filter==1 and (done or count<int(q.objective.count)):continue
		if quest_filter==2 and (done or count>=int(q.objective.count)):continue
		if quest_filter==3 and not q.repeatable:continue
		if quest_filter==4 and not done:continue
		var card=ui_card_row(rows,Color("#b7a16b") if not done and count>=int(q.objective.count) else Color("#45594f"))
		var desc=label(card,str(q.name_vi),16)
		desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var progress=ProgressBar.new()
		progress.max_value=maxi(1,int(q.objective.count))
		progress.value=minf(float(count),progress.max_value)
		progress.custom_minimum_size=Vector2(125,14)
		progress.show_percentage=false
		progress.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		var progress_track=StyleBoxFlat.new()
		progress_track.bg_color=Color("#45564e")
		progress_track.set_corner_radius_all(4)
		var progress_fill=StyleBoxFlat.new()
		progress_fill.bg_color=Color("#e1b76b") if count>=int(q.objective.count) else Color("#79bd8c")
		progress_fill.set_corner_radius_all(4)
		progress.add_theme_stylebox_override("background",progress_track)
		progress.add_theme_stylebox_override("fill",progress_fill)
		card.add_child(progress)
		var progress_label=label(card,"%d/%d" % [count,int(q.objective.count)],14)
		progress_label.modulate=Color("#f2dfbd")
		var b=button(card,"Đã nhận" if done else "Nhận thưởng" if count>=int(q.objective.count) else "Chưa đạt",func():quest_screen("Đã nhận" if store.claim_quest(reg,id) else "Chưa hoàn thành",quest_focus_id,return_resource_id))
		b.disabled=done or count<int(q.objective.count)
		b.tooltip_text="Thưởng: "+cost_text(q.reward)

func mission_screen(message: String="") -> void:
	var rows=activity_rows("NHIỆM VỤ VÀ THỬ THÁCH TÀI NGUYÊN",message,activities_screen,"mission","Nhiệm vụ ninja","Phiêu lưu")
	for ninja in store.state.owned:
		button(rows,str(reg.ninjas[ninja].name_vi),func():mission_detail(ninja))

func mission_detail(ninja: String,message: String="") -> void:
	var rows=activity_rows("PHÁI ĐI • "+str(reg.ninjas[ninja].name_vi),message,func():mission_screen(),"mission_detail","Phái ninja","Phiêu lưu")
	var job=store.state.missions.get(ninja,{})
	if not job.is_empty():
		label(rows,"Đang làm nhiệm vụ "+str(job.resource)+" • còn "+str(job.remaining)+"s",18)
		button(rows,"Dừng nhiệm vụ",func():mission_detail(ninja,"Đã dừng" if store.stop_mission(ninja) else "Lỗi"))
	for source in reg.supply:
		if not source.source_type in ["mission","mission_or_library","trial","bloodline_trial"]:continue
		var resource=str(source.resource_id)
		var text_value="%s ×%d | Tổng bộ %d" % [reg.resources[resource].name_vi,int(source.base_yield),int(source.source_min_hq)]
		if source.source_type in ["mission","mission_or_library"]:
			button(rows,text_value,func():mission_detail(ninja,"Đã phái đi" if store.start_mission(reg,ninja,resource) else "Chưa đủ điều kiện"))
			button(rows,"Tự lặp: "+str(reg.resources[resource].name_vi),func():mission_detail(ninja,"Đã bật" if store.start_mission(reg,ninja,resource,true) else "Chưa đủ điều kiện"))
		else:
			var cooldown=maxi(0,int(store.state.source_cooldowns.get(ninja+":"+resource,0))-int(store.state.simulation_seconds))
			var trial=button(rows,text_value+" • đấu thử thách • hồi "+str(cooldown)+"s",func():mission_detail(ninja,"Đã thắng" if store.resource_trial(reg,ninja,resource) else "Chưa thắng / chưa đủ điều kiện"))
			trial.disabled=not store.resource_trial_ready(reg,ninja,resource)

func beast_detail(id: String,message: String="") -> void:
	beast_detail_selected_id=id
	var rows=activity_rows("VĨ THÚ • "+str(reg.beasts[id].name),message,func():beast_screen(),"beast_detail","Vĩ thú","Ninja")
	var def=reg.beasts[id]
	var req=def.capture_requires
	var beast=store.state.beasts.get(id,{})
	var bound_host_id=str(beast.get("host",""))
	var host_name=str(reg.ninjas.get(bound_host_id,{}).get("name_vi","")) if not bound_host_id.is_empty() else ""
	label(rows,"Trạng thái • "+("Đã thu phục" if not beast.is_empty() else "Chưa thu phục")+(" • Đã liên kết với "+host_name if not host_name.is_empty() else (" • Chưa liên kết" if not beast.is_empty() else "")),18)
	label(rows,"Thu phục: cảnh %d • %d %s • công trình %s" % [int(req.realm),int(req.seal_qty),reg.resources[req.seal_resource].name_vi,reg.buildings["BLD-027"].name_vi],17)
	label(rows,"Trận thu phục tiêu %d ấn dù thắng hay thua. Liên kết thành công cần thêm %d ấn." % [int(req.seal_qty),int(req.seal_qty)],15)
	button(rows,"Nguồn ấn thu phục",func():resource_detail(str(req.seal_resource)))
	button(rows,"Điện Vĩ Thú",func():building_screen("BLD-027"))
	var preferred=[]
	for host in def.compatibility.preferred_host_ids:
		var host_id=str(host)
		preferred.append(host_id)
		if not store.state.owned.has(host_id):
			button(rows,"Chiêu mộ chủ thể phù hợp • "+str(reg.ninjas[host_id].name_vi),func():fragment_recruit_target(host_id))
	if not beast.is_empty():
		label(rows,"Cấp %d • XP %d/%d • Chủ thể %s" % [int(beast.level),int(beast.xp),ceili(100*pow(float(beast.level),1.6)),host_name if not host_name.is_empty() else "Chưa liên kết"],17)
		button(rows,"Tu luyện • 1 "+str(reg.resources[def.training_resource].name_vi),func():beast_detail(id,"Đã tu luyện" if store.train_beast(reg,id) else "Thiếu tài nguyên"))
		var qty=mini(100,int(store.state.inventory.get(def.training_resource,0)))
		var bulk=button(rows,"Tu luyện ×"+str(qty),func():beast_detail(id,"Đã tu luyện" if store.train_beast(reg,id,qty) else "Thiếu tài nguyên"))
		bulk.disabled=qty<=0
		button(rows,"Nguồn tinh hoa",func():resource_detail(str(def.training_resource)))
		if str(beast.get("host","" )).is_empty():
			var bindable=[]
			for host_id in preferred:
				if store.state.owned.has(host_id) and str(store.state.owned[host_id].get("beast_id","" )).is_empty():bindable.append(host_id)
			if bindable.is_empty():
				label(rows,"Chưa có chủ thể tương thích tự do. Các chủ thể phù hợp hiển thị phía trên.",16)
			else:
				var host_picker=OptionButton.new()
				host_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				for host_id in bindable:
					host_picker.add_item("%s • cảnh %d" % [reg.ninjas[host_id].name_vi,int(store.state.owned[host_id].realm)])
					host_picker.set_item_metadata(host_picker.item_count-1,host_id)
				var bind_index=bindable.find(str(beast_bind_host_id))
				if bind_index<0:bind_index=0
				host_picker.select(bind_index)
				rows.add_child(host_picker)
				var host_id=str(host_picker.get_selected_metadata())
				var bind=button(rows,"LIÊN KẾT VỚI "+str(reg.ninjas[host_id].name_vi),func():beast_detail(id,"Đã liên kết" if store.bind_beast(reg,host_id,id) else store.beast_bind_reason(reg,host_id,id)))
				bind.disabled=not store.beast_bind_ready(reg,host_id,id)
				bind.tooltip_text=store.beast_bind_reason(reg,host_id,id)
				host_picker.item_selected.connect(func(index):beast_bind_host_id=str(host_picker.get_item_metadata(index));beast_detail(id))
	else:
		var candidates=[]
		for ninja in store.state.owned:
			if store.beast_capture_ready(reg,str(ninja),id):candidates.append(str(ninja))
		candidates.sort_custom(func(a,b):
			var pa=store.state.owned[a]
			var pb=store.state.owned[b]
			if int(pa.realm)!=int(pb.realm):return int(pa.realm)>int(pb.realm)
			if int(pa.level)!=int(pb.level):return int(pa.level)>int(pb.level)
			return a<b)
		if candidates.is_empty():
			var reason="Chưa sở hữu ninja"
			if not store.state.owned.is_empty():
				var best=str(store.state.owned.keys()[0])
				for ninja in store.state.owned:
					if int(store.state.owned[ninja].realm)>int(store.state.owned[best].realm):best=str(ninja)
				reason=store.beast_capture_reason(reg,best,id)
			label(rows,"Chưa thể vào trận thu phục • "+reason,17)
		else:
			label(rows,"Ninja đủ điều kiện: %d • Chọn người tham chiến." % candidates.size(),16)
			var capture_picker=OptionButton.new()
			capture_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			for ninja in candidates:
				capture_picker.add_item("%s • cấp %d • cảnh %d" % [reg.ninjas[ninja].name_vi,int(store.state.owned[ninja].level),int(store.state.owned[ninja].realm)])
				capture_picker.set_item_metadata(capture_picker.item_count-1,ninja)
			var candidate_index=candidates.find(str(beast_capture_candidate_id))
			if candidate_index<0:candidate_index=0
			capture_picker.select(candidate_index)
			rows.add_child(capture_picker)
			var ninja=str(capture_picker.get_selected_metadata())
			var capture=button(rows,"BẮT ĐẦU TRẬN THU PHỤC",func():start_beast_capture_battle(id,ninja))
			capture.custom_minimum_size.y=52
			capture_picker.item_selected.connect(func(index):beast_capture_candidate_id=str(capture_picker.get_item_metadata(index));beast_detail(id))

func beast_screen(message: String="") -> void:
	var captured=store.state.beasts.size()
	var rows=activity_rows("CỬU VĨ • "+str(captured)+" / 9 đã thu phục",message,activities_screen,"beasts","Vĩ thú","Ninja")
	screen_id="beasts"
	var linked=0
	for id in store.state.beasts:
		if not str(store.state.beasts[id].get("host","" )).is_empty():linked+=1
	label(rows,"Liên kết "+str(linked)+" / 9 • Mỗi vĩ thú có chủ thể phù hợp riêng.",17)
	label(rows,"Rèn đủ ấn, đưa ninja đạt cảnh giới yêu cầu vào trận thu phục, rồi phong ấn vào chủ thể tương thích.",16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(rows,"Thông linh thú",contract_screen)
	button(rows,"Huyết kế",bloodline_screen)
	var grid=GridContainer.new()
	grid.columns=3
	rows.add_child(grid)
	for id in reg.beasts:
		var b=store.state.beasts.get(id,{})
		var def=reg.beasts[id]
		var linked_host=str(b.get("host",""))
		var is_linked=not linked_host.is_empty()
		var state_text="Chưa thu phục" if b.is_empty() else "Đã liên kết • "+str(reg.ninjas.get(linked_host,{}).get("name_vi","")) if is_linked else "Đã thu phục • Chưa liên kết"
		var req=def.capture_requires
		var detail_text="Cần cảnh %d • Ấn ×%d" % [int(req.realm),int(req.seal_qty)] if b.is_empty() else "Cấp %d • Cảnh giới đã đạt" % int(b.level)
		var tile=button(grid,"%s • %d đuôi\n%s\n%s" % [def.name,int(def.tails),state_text,detail_text],func():beast_detail(id))
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size.y=112
		tile.add_theme_stylebox_override("normal",combat_panel(Color("#2b4137") if is_linked else Color("#3b3325") if not b.is_empty() else Color("#26333b"),Color("#93c89b") if is_linked else Color("#d5ad66") if not b.is_empty() else Color("#61757e"),8))
		tile.tooltip_text=state_text+" • Thu phục: cảnh "+str(req.realm)+" • "+str(req.seal_qty)+" "+str(reg.resources[req.seal_resource].name_vi)

func contract_screen(message: String="") -> void:
	var rows=activity_rows("THÔNG LINH THÚ • 11",message,activities_screen,"contracts","Thông linh thú","Ninja")
	for id in reg.contracts:
		var c=store.state.summon_contracts.get(id,{})
		button(rows,"%s | %s" % [reg.contracts[id].name,"Chưa ký" if c.is_empty() else "Cấp "+str(c.level)],func():contract_detail(id))

func contract_detail(id: String,message: String="") -> void:
	var rows=activity_rows(str(reg.contracts[id].name),message,func():contract_screen(),"contract_detail","Khế ước","Ninja")
	var def=reg.contracts[id]
	if not store.state.summon_contracts.has(id):
		label(rows,"Cần %d %s • %s" % [int(def.contract_qty),reg.resources[def.contract_resource].name_vi,reg.buildings["BLD-026"].name_vi],17)
	else:
		var contract=store.state.summon_contracts[id]
		var owner_id=str(contract.owner)
		var owner_name=str(reg.ninjas.get(owner_id,{}).get("name_vi","Chưa gán")) if not owner_id.is_empty() else "Chưa gán"
		label(rows,"Cấp %d • Chủ: %s" % [int(contract.level),owner_name],17)
		if str(contract.owner)!="":
			button(rows,"Thu hồi chủ thể",func():contract_detail(id,"Đã thu hồi" if store.unassign_contract(id) else "Không thể thu hồi"))
		var training=button(rows,"Tăng cấp • %d Ryo" % store.contract_training_cost(id),func():contract_detail(id,"Đã tăng cấp" if store.train_contract(id) else "Thiếu Ryo"))
		training.disabled=str(contract.owner)==""
		var bulk=button(rows,"Tăng 5 cấp • %d Ryo" % store.contract_training_cost(id,5),func():contract_detail(id,"Đã tăng cấp" if store.train_contract(id,5) else "Thiếu Ryo"))
		bulk.disabled=str(contract.owner)==""
	var eligible=[]
	for ninja in store.state.owned:
		if str(store.state.owned[ninja].get("summon_contract",""))!="":continue
		eligible.append(str(ninja))
	if eligible.is_empty():
		label(rows,"Chưa có ninja khả dụng để làm chủ khế ước.",17)
		button(rows,"Chiêu mộ ninja",recruit_screen)
	else:
		var picker=OptionButton.new()
		picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for ninja in eligible:
			picker.add_item("%s • cấp %d" % [reg.ninjas[ninja].name_vi,int(store.state.owned[ninja].level)])
			picker.set_item_metadata(picker.item_count-1,ninja)
		var selected=eligible.find(contract_owner_selected_id)
		if selected<0:selected=0
		picker.select(selected)
		rows.add_child(picker)
		var owner_id=str(picker.get_selected_metadata())
		var assign=button(rows,"GÁN VÀO "+str(reg.ninjas[owner_id].name_vi),func():
			if store.state.summon_contracts.has(id):
				contract_detail(id,"Đã gán" if store.assign_contract(id,owner_id) else "Đã có chủ / đã gán khế ước")
			else:
				var made=store.make_contract(reg,id)
				var assigned=made and store.assign_contract(id,owner_id)
				contract_detail(id,"Đã ký và gán" if assigned else "Thiếu vật liệu / công trình hoặc chủ thể đã có khế ước")
		)
		assign.disabled=not store.state.summon_contracts.has(id) and (Village.level(store.state,"BLD-026")==0 or int(store.state.inventory.get(str(def.contract_resource),0))<int(def.contract_qty))
		picker.item_selected.connect(func(index):contract_owner_selected_id=str(picker.get_item_metadata(index));contract_detail(id))

func bloodline_screen(message: String="") -> void:
	var rows=activity_rows("HUYẾT KẾ VÀ ĐỒNG THUẬT",message,activities_screen,"bloodline","Huyết kế","Ninja")
	for ninja in store.state.owned:
		for id in reg.bloodlines:
			var def=reg.bloodlines[id]
			var q=store.native_bloodline_quote(reg,ninja,id)
			if q.is_empty():continue
			var row=HBoxContainer.new()
			rows.add_child(row)
			var b=button(row,"%s | %s | Bậc %d/%d • cảnh %d • %d %s" % [reg.ninjas[ninja].name_vi,def.name_vi,int(q.current),int(q.max),int(q.realm),int(q.qty),reg.resources[q.resource].name_vi],func():bloodline_screen("Đã thức tỉnh / nâng cấp" if store.native_bloodline(reg,ninja,id) else "Thiếu điều kiện"))
			b.disabled=not q.ready
			b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			button(row,"Nguồn",func():resource_detail(str(q.resource)))

func save_screen(message: String="") -> void:
	open_screen("save")
	label(root,"SAO LƯU TIẾN TRÌNH",28)
	label(root,"Bản sao lưu giữ nguyên đội hình, tài nguyên và tiến trình của bạn.",16)
	var notice=label(root,message,16)
	var exported=store.export_save()
	var edit=TextEdit.new()
	edit.placeholder_text="Dán tệp sao lưu vào đây"
	edit.size_flags_vertical=Control.SIZE_EXPAND_FILL
	edit.custom_minimum_size.y=240
	edit.visible=false
	root.add_child(edit)
	var row=HBoxContainer.new()
	root.add_child(row)
	button(row,"Sao chép bản sao lưu",func():DisplayServer.clipboard_set(exported))
	if OS.has_feature("web"):button(row,"Tải tệp sao lưu",func():JavaScriptBridge.download_buffer(exported.to_utf8_buffer(),"naru-save.json","application/json"))
	button(row,"Chọn tệp sao lưu",choose_save_file)
	var import_button:Button
	import_button=button(row,"Khôi phục",func():
		if store.import_save(reg,edit.text):
			apply_settings()
			update_resources()
			notice.text="Đã khôi phục tiến trình."
			edit.hide()
			import_button.hide()
		else:
			notice.text="Tệp không hợp lệ hoặc cũ hơn thời điểm lưu hiện tại."
	)
	import_button.hide()
	button(row,"Dán bản sao lưu",func():edit.show();edit.grab_focus();import_button.show())
	button(row,"Trở về",func():menu())

func choose_save_file() -> void:
	if OS.has_feature("web"):
		save_file_callback=JavaScriptBridge.create_callback(_receive_save_file_web)
		JavaScriptBridge.get_interface("window").naruSaveFileCallback=save_file_callback
		JavaScriptBridge.eval("(function(){const input=document.createElement('input');input.type='file';input.accept='.json,application/json';input.id='naru-save-file';input.style.position='fixed';input.style.left='-9999px';document.body.appendChild(input);input.onchange=async()=>{const f=input.files[0];if(f&&f.size<=8000000)window.naruSaveFileCallback(await f.text());input.remove();};input.click();})()")
		return
	var dialog=FileDialog.new()
	dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	dialog.access=FileDialog.ACCESS_FILESYSTEM
	dialog.add_filter("*.json","Tệp sao lưu Naruto RPG")
	add_child(dialog)
	dialog.file_selected.connect(func(path):restore_save_text(FileAccess.get_file_as_string(path));dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered_ratio(0.8)

func _receive_save_file_web(args:Array) -> void:
	if args.size()==1:restore_save_text(str(args[0]))

func restore_save_text(raw:String) -> void:
	var restored=store.import_save(reg,raw)
	if restored:
		apply_settings()
		update_resources()
	save_screen("Đã khôi phục tiến trình." if restored else "Tệp không hợp lệ hoặc cũ hơn thời điểm lưu hiện tại.")

func affix_screen(id: String,message: String="") -> void:
	var rows=activity_rows("THUỘC TÍNH TRANG BỊ",message,func():gear_detail(id),"gear_affix","Trang bị","Kho")
	var item=store.state.gear_instances[id]
	var pending=item.get("pending_affix",{})
	if not pending.is_empty():
		label(rows,"Đề xuất mới: %s +%s" % [pending.stat,pending.value],18)
		button(rows,"Chấp nhận",func():affix_screen(id,"Đã nhận" if store.settle_affix(id,true) else "Lỗi"))
		button(rows,"Giữ cũ",func():affix_screen(id,"Đã giữ" if store.settle_affix(id,false) else "Lỗi"))
	var affixes=item.get("affixes",[])
	for i in range(affixes.size()):
		var a=affixes[i]
		button(rows,"%s +%s • Tẩy luyện (5 vật liệu)" % [a.stat,a.value],func():affix_screen(id,"Đã tạo đề xuất" if store.reroll_affix(reg,id,i) else "Thiếu nguyên liệu / cần xử lý đề xuất"))
	var set_id=str(item.get("set_id",""))
	var set_name="Chưa gắn bộ"
	for rule in reg.gear_rules.sets:
		if str(rule.id)==set_id:set_name=str(rule.name_vi);break
	label(rows,"Bộ trang bị: "+set_name,18)
	if set_id=="":
		for rule in reg.gear_rules.sets:
			if reg.gear_templates[item.template_id].slot_id in rule.eligible_slots:button(rows,"Gắn bộ "+str(rule.name_vi)+" (5 vật liệu)",func():affix_screen(id,"Đã gắn bộ" if store.set_gear_set(reg,id,rule.id) else "Thiếu điều kiện"))

func web_probe() -> void:
	# Browser integration uses a separate temporary save, never the normal player save.
	var test=SaveStore.new()
	test.save_path="user://naru_browser_qa.json"
	test.new_game(reg)
	test.rng.seed=42
	var recruited=test.draw(reg)
	var team=test.state.owned.keys()
	var ok=not recruited.is_empty() and test.set_team(team)
	var stage=reg.stages["STG-001"]
	var event=test.begin_stage(stage)
	var battle=Combat.new()
	battle.setup(reg,test.state,stage,42)
	for i in range(24000):
		battle.tick(0.05)
		if not battle.outcome.is_empty():break
	ok=ok and battle.outcome=="win" and test.finish_stage(reg,stage,event,true,battle.counts,battle.mastery_counts,battle.action_stats)
	ok=ok and test.train("NIN-001")
	var reloaded=SaveStore.new()
	reloaded.save_path=test.save_path
	reloaded.load_or_new(reg)
	ok=ok and reloaded.state.cleared.has("STG-001") and not reloaded.finish_stage(reg,stage,event,true,{})
	ok=ok and reloaded.assign_job(reg,"NIN-001","BLD-015","JOB-10") and reloaded.choose_job_talent("NIN-001","JOB-10","yield")
	ok=ok and reloaded.start_mission(reg,"NIN-001","RES-001",true)
	var before_wood=int(reloaded.state.inventory["RES-006"])
	ok=ok and reloaded.advance_clock(reg,int(reloaded.state.high_water_timestamp)+600) and int(reloaded.state.inventory["RES-006"])>before_wood
	ok=ok and reloaded.stop_mission("NIN-001")
	ok=ok and reloaded.set_team(["NIN-001","NIN-003"]) and reloaded.set_world_squad("SQUAD-2",["NIN-005"]) and reloaded.squad_travel(reg,"SQUAD-2","TER-059")
	ok=ok and reloaded.advance_clock(reg,int(reloaded.state.high_water_timestamp)+200) and reloaded.state.world_squads["SQUAD-2"].location=="TER-059"
	JavaScriptBridge.eval("window.naruProbe="+("true" if ok else "false"))
	print("NARU_WEB_PROBE_"+("PASS" if ok else "FAIL"))

func profession_screen(ninja: String,building_id: String,message: String="") -> void:
	var rows=activity_rows("THIÊN PHÚ NGHỀ • "+str(reg.ninjas[ninja].name_vi),message,func():building_screen(building_id),"profession","Nghề nghiệp","Làng")
	var job=store.state.jobs[ninja]
	var study=Village.profession_training_quote(store.state,ninja)
	var train_job=button(rows,"Học nghề đang phân công +"+str(study.xp)+" XP • 100 Ryo + 1 giấy",func():profession_screen(ninja,building_id,"Đã học" if store.train_profession(reg,ninja) else "Chưa đủ điều kiện"))
	train_job.disabled=not study.ready
	train_job.tooltip_text="Học viện cấp 2, một lượt mỗi 24 giờ mô phỏng. Còn "+str(study.remaining)+"s"
	for profession in job.careers:
		var career=job.careers[profession]
		label(rows,"%s • Cấp %d • XP %d/%d" % [reg.professions[profession].name_vi,int(career.level),int(career.xp),ceili(50*pow(float(career.level),1.4))],18)
		var titles={"yield":"Năng suất","economy":"Tiết kiệm nguyên liệu","quality":"Chất lượng","speed":"Tốc độ"}
		var matching=profession==Village.specialty(building_id) or (building_id=="BLD-017" and profession=="JOB-15")
		var focus=Village.profession_focus(profession)
		label(rows,"Chuyên môn: "+str(titles.get(focus,""))+" • bonus mốc "+str(roundi(100*Village.profession_bonus(profession,focus,int(career.level),matching)))+"% • "+("Đúng công trình" if matching else "Trái chuyên môn"),16)
		var spent=0
		for value in career.get("talents",{}).values():spent+=int(value)
		label(rows,"Điểm nghề còn lại: "+str(maxi(0,Village.talent_points(int(career.level))-spent)),16)
		for talent in titles:
			var talent_button=button(rows,"%s (+%d điểm)" % [titles[talent],int(career.get("talents",{}).get(talent,0))],func():profession_screen(ninja,building_id,"Đã nâng" if store.choose_job_talent(ninja,profession,talent) else "Chưa có điểm"))
			talent_button.disabled=spent>=Village.talent_points(int(career.level))

func squad_menu(message: String="") -> void:
	var rows=activity_rows("ĐỘI VIỄN CHINH / PHÒNG THỦ",message,func():world_screen(),"squad","Đội ngũ","Ninja")
	label(rows,"Mỗi đội tối đa 6 ninja, không dùng chung thành viên.",17)
	button(rows,"Tạo đội mới",func():
		var id=store.create_world_squad()
		squad_menu("Đã tạo "+id if id!="" else "Hãy sử dụng ô đội trống hoặc tuyển thêm ninja"))
	button(rows,"Đội phòng thủ • "+str(store.state.home_defense.size())+"/6",func():squad_detail("defense"))
	for key in store.state.world_squads:
		var squad=store.state.world_squads[key]
		button(rows,"%s • %s • %d/6" % [squad_display_name(key),reg.territories[squad.location].name_vi,squad.team.size()],func():squad_detail(key))
	for id in store.state.faction_states:
		if id=="FAC-009":continue
		var npc=store.state.faction_states[id]
		label(rows,"%s • Sản xuất %d | Phòng thủ %d | Huấn luyện %d" % [reg.factions[id].name_vi,int(npc.infrastructure.production),int(npc.infrastructure.defense),int(npc.infrastructure.training)],17)

func squad_detail(key: String,message: String="") -> void:
	var rows=activity_rows(squad_display_name(key),message,func():squad_menu(),"squad_detail",squad_display_name(key),"Ninja")
	var roster=store.state.home_defense if key=="defense" else store.state.world_squads[key].team
	button(rows,"Bố trận 3×3",func():squad_formation_screen(key))
	var filter=HBoxContainer.new()
	rows.add_child(filter)
	var search=LineEdit.new()
	search.placeholder_text="Tìm ninja cho đội"
	search.text=squad_filter_query
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	filter.add_child(search)
	button(filter,"Tìm",func():squad_filter_query=search.text;squad_detail(key))
	var found=0
	for id in store.state.owned:
		if not squad_filter_query.is_empty() and not str(reg.ninjas[id].name_vi).to_lower().contains(squad_filter_query.to_lower()):continue
		found+=1
		button(rows,("✓ " if id in roster else "+ ")+str(reg.ninjas[id].name_vi),func():
			var next=roster.duplicate()
			if id in next:next.erase(id)
			elif next.size()<6:next.append(id)
			squad_detail(key,"Đã lưu đội" if store.set_world_squad(key,next) else "Ninja đã ở đội khác hoặc đội đang triển khai"))
	if found==0:label(rows,"Không tìm thấy ninja theo tên này.",16)
	if key=="defense":return
	var squad=store.state.world_squads[key]
	if not squad.travel.is_empty():
		label(rows,"Đang đi • "+str(squad.travel.remaining)+"s",18)
		button(rows,"Làm mới",func():squad_detail(key))
		return
	if store.state.territory_states[squad.location].owner!="FAC-009":button(rows,"Chiếm lĩnh",func():squad_detail(key,("Đã chiếm" if store.state.territory_states[squad.location].owner=="FAC-009" else "Thất bại") if store.squad_capture(reg,key) else "Chưa đủ điều kiện"))
	for id in reg.territories:
		if id==squad.location:continue
		var route=preload("res://game/world_service.gd").path(reg,store.state,squad.location,id)
		if not route.is_empty():button(rows,"Đi "+str(reg.territories[id].name_vi)+" • "+str(route.seconds)+"s",func():squad_detail(key,"Đã phái đi" if store.squad_travel(reg,key,id) else "Chưa đủ điều kiện"))

func make_theme() -> Theme:
	var t=Theme.new()
	t.default_font_size=17
	t.set_color("font_color","Label",Color("#f0e9dc"))
	t.set_constant("separation","VBoxContainer",7)
	t.set_constant("separation","HBoxContainer",7)
	t.set_constant("h_separation","GridContainer",8)
	t.set_constant("v_separation","GridContainer",8)
	t.set_color("font_color","LineEdit",Color("#f0eee8"))
	t.set_color("font_placeholder_color","LineEdit",Color("#9ca7aa"))
	for control_type in ["LineEdit","PanelContainer"]:
		var panel=StyleBoxFlat.new()
		panel.bg_color=Color("#263341")
		panel.border_color=Color("#526177")
		panel.set_border_width_all(1)
		panel.set_corner_radius_all(7)
		panel.content_margin_left=8
		panel.content_margin_right=8
		panel.content_margin_top=6
		panel.content_margin_bottom=6
		t.set_stylebox("normal" if control_type=="LineEdit" else "panel",control_type,panel)
	for state_key in ["normal","hover","pressed","disabled","focus"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("#303e4e") if state_key=="normal" else Color("#45566a") if state_key=="hover" else Color("#946637") if state_key=="pressed" else Color("#242c36") if state_key=="disabled" else Color(0,0,0,0)
		style.border_color=Color("#5c6b7d") if state_key!="focus" else Color("#f1bb69")
		style.set_border_width_all(1)
		style.set_corner_radius_all(7)
		style.content_margin_left=10
		style.content_margin_right=10
		style.content_margin_top=6
		style.content_margin_bottom=6
		t.set_stylebox(state_key,"Button",style)
	t.set_color("font_color","Button",Color("#ecf1f1"))
	t.set_color("font_disabled_color","Button",Color("#83918a"))
	t.set_color("font_hover_color","Button",Color("#fff1d0"))
	t.set_color("font_pressed_color","Button",Color("#ffe8bf"))
	for control_type in ["OptionButton","MenuButton"]:
		for state_key in ["normal","hover","pressed","disabled","focus"]:
			t.set_stylebox(state_key,control_type,t.get_stylebox(state_key,"Button"))
		t.set_color("font_color",control_type,Color("#f0e9dc"))
	var rail=StyleBoxFlat.new()
	rail.bg_color=Color("#182522")
	rail.set_corner_radius_all(5)
	var thumb=StyleBoxFlat.new()
	thumb.bg_color=Color("#667e6f")
	thumb.set_corner_radius_all(5)
	thumb.content_margin_left=5
	thumb.content_margin_right=5
	for control_type in ["VScrollBar","HScrollBar"]:
		t.set_stylebox("scroll",control_type,rail)
		t.set_stylebox("grabber",control_type,thumb)
		t.set_stylebox("grabber_highlight",control_type,thumb)
		t.set_stylebox("grabber_pressed",control_type,thumb)
	return t

func open_screen(id: String) -> void:
	screen_id=id
	if private_backdrop!=null:
		private_backdrop.texture=art.texture("environment/village_plate.png") if id=="home" else null
	header.visible=id!="battle"
	navigation.visible=id=="home"
	scene_back.visible=id!="battle" and id!="home"
	var landscape={"home":"environment/village_plate.png","building":"environment/village_plate.png","village_hub":"environment/village_plate.png","ninja_hub":"environment/arena_open_r3.png","ninja_roster":"environment/arena_open_r3.png","ninja_detail":"environment/arena_open_r3.png","ninja_gear":"environment/arena_open_r3.png","awakening":"environment/arena_open_r3.png","forms":"environment/arena_open_r3.png","skill_tree":"environment/arena_open_r3.png","passive":"environment/arena_open_r3.png","formation":"environment/arena_open_r3.png","recruit":"environment/village_plate.png","fragment_recruit":"environment/arena_open_r3.png","campaign":"environment/arena_open_r3.png","adventure_hub":"environment/arena_open_r3.png","activities":"environment/arena_open_r3.png","expeditions":"environment/arena_open_r3.png","beasts":"environment/arena_open_r3.png","beast_detail":"environment/arena_open_r3.png","contracts":"environment/arena_open_r3.png","contract_detail":"environment/arena_open_r3.png","bloodline":"environment/arena_open_r3.png","squad":"environment/arena_open_r3.png","squad_detail":"environment/arena_open_r3.png","squad_formation":"environment/arena_open_r3.png","training":"environment/arena_open_r3.png","mission":"environment/arena_open_r3.png","mission_detail":"environment/arena_open_r3.png","frontier":"environment/arena_open_r3.png","results":"environment/arena_open_r3.png","resource_detail":"environment/village_plate.png","gear":"environment/village_plate.png","gear_detail":"environment/village_plate.png","gear_affix":"environment/village_plate.png","gear_material":"environment/village_plate.png","profession":"environment/village_plate.png","reward_inbox":"environment/village_plate.png","craft":"environment/village_plate.png","diplomacy":"environment/arena_open_r3.png","save":"environment/village_plate.png"}
	if private_backdrop!=null:
		private_backdrop.texture=art.texture(str(landscape.get(id,"")))
		private_backdrop.modulate=Color(0.52,0.54,0.58,0.90) if id=="results" else Color(0.38,0.40,0.45,0.85) if id!="home" else Color(0.85,0.85,0.85,1.0)
	var titles={"journey":"Hành trình của bạn","building":"Công trình","village_hub":"Quản lý làng","ninja_hub":"Nhẫn giả","ninja_roster":"Đội ngũ ninja","ninja_detail":"Phát triển ninja","ninja_gear":"Trang bị ninja","training":"Tu luyện ninja","awakening":"Thức tỉnh","forms":"Hình thái","skill_tree":"Nhẫn thuật","passive":"Nội tại","formation":"Trận pháp","recruit":"Chiêu mộ","fragment_recruit":"Thu thập ninja","campaign":"Cốt truyện","adventure_hub":"Phiêu lưu","activities":"Hoạt động","expeditions":"Phó bản","world":"Nhẫn giới","inventory":"Kho đồ","gear":"Trang bị","gear_detail":"Chi tiết trang bị","settings":"Cài đặt","save":"Sao lưu tiến trình","quest":"Nhiệm vụ","results":"Kết quả giao chiến"}
	scene_title.text="NARUTO" if id=="home" else str(titles.get(id,"Nhẫn giới"))
	var section={"journey":"Hành trình","wiki":"Cài đặt","home":"Làng","building":"Làng","village_hub":"Làng","craft":"Làng","production":"Làng","adventure_hub":"Phiêu lưu","activities":"Phiêu lưu","expeditions":"Phiêu lưu","tower":"Phiêu lưu","resource_trials":"Phiêu lưu","weekly":"Phiêu lưu","quest":"Phiêu lưu","campaign":"Phiêu lưu","world_intelligence":"Nhẫn giới","trade_orders":"Nhẫn giới","world":"Nhẫn giới","diplomacy":"Nhẫn giới","ninja_hub":"Ninja","ninja_roster":"Ninja","ninja_detail":"Ninja","ninja_gear":"Ninja","skill_tree":"Ninja","formation":"Ninja","recruit":"Ninja","beasts":"Ninja","inventory":"Kho","settings":"Cài đặt"}
	section.merge({"skill":"Ninja","passive":"Ninja","awakening":"Ninja","forms":"Ninja","gear":"Kho","gear_detail":"Kho","gear_craft":"Kho","resource_detail":"Kho","recruit_history":"Ninja","recruit_rates":"Ninja","fragment_recruit":"Ninja","mission":"Phiêu lưu","contract":"Ninja","bloodline":"Ninja","squad":"Ninja","results":"Phiêu lưu","save":"Cài đặt"},false)
	if is_instance_valid(e4_section_caption):e4_section_caption.text=str(section.get(id,"Nhẫn giới")).to_upper()
	for item in navigation.get_children():
		if item is Button:
			var active=item.text==section.get(id,"")
			item.self_modulate=Color.WHITE
			item.add_theme_stylebox_override("normal",combat_panel(Color("#544735") if active else Color("#243530"),Color("#c6a16a") if active else Color("#4e6256"),6))
			item.add_theme_color_override("font_color",Color("#ffe4ac") if active else Color("#e4e9df"))
	clear()
	update_resources()

func _on_viewport_size_changed() -> void:
	if screen_id=="home":call_deferred("home_screen")

func update_resources() -> void:
	if resource_bar==null or store.state.is_empty():return
	var values=[store.state.inventory.get("RES-001",0),store.state.inventory.get("RES-002",0),store.state.inventory.get("RES-006",0),store.state.inventory.get("RES-009",0),int(store.state.stamina)]
	resource_bar.text="Ryo %d • Ngọc %d • Gỗ %d • Đá %d • Thể lực %d/120" % values
	for i in range(e4_resource_values.size()):
		e4_resource_values[i].text=str(int(values[i]))+("/120" if i==4 else "")

func scroll_rows(parent: Node) -> VBoxContainer:
	var sc=ScrollContainer.new()
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(sc)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation",5)
	sc.add_child(rows)
	return rows

func home_screen(message: String="") -> void:
	open_screen("home")
	var title_row=HBoxContainer.new()
	root.add_child(title_row)
	var village_title=label(title_row,"LÀNG LÁ  •  Tổng bộ cấp "+str(Village.level(store.state,"BLD-001")),25)
	village_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var built=0
	for state_row in store.state.building_states.values():
		if int(state_row.level)>0:built+=1
	label(title_row,str(built)+" công trình đã dựng",15)
	var controls=HBoxContainer.new()
	root.add_child(controls)
	var notice=label(controls,message if not message.is_empty() else "Chọn một khu vực trong làng để vào công trình.",15)
	notice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button(controls,"Việc tiếp theo",journey_screen)
	button(controls,"Tổng bộ",func():building_screen("BLD-001"))
	button(controls,"Quản lý làng",village_hub)
	village_map.apply_hub(self)

func hub_grid(title_text:String,subtitle:String,id:String) -> GridContainer:
	open_screen(id)
	label(root,title_text,28)
	label(root,subtitle,16)
	var grid=GridContainer.new()
	grid.columns=2
	grid.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(grid)
	return grid

func ninja_hub() -> void:
	open_screen("ninja_hub")
	label(root,"ĐỒNG ĐỘI CỦA BẠN",27)
	var content=HBoxContainer.new()
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",16)
	root.add_child(content)
	var featured=PanelContainer.new()
	featured.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.32,245,380)
	featured.size_flags_vertical=Control.SIZE_EXPAND_FILL
	featured.add_theme_stylebox_override("panel",combat_panel(Color(0.06,0.10,0.14,0.78),Color("#c5a56c"),12))
	content.add_child(featured)
	var hero=VBoxContainer.new()
	hero.alignment=BoxContainer.ALIGNMENT_CENTER
	hero.add_theme_constant_override("separation",6)
	featured.add_child(hero)
	var lead=str(store.state.team[0]) if not store.state.team.is_empty() else "NIN-001"
	var portrait=TextureRect.new()
	portrait.texture=art.texture("portraits/"+lead+".png")
	if portrait.texture==null:portrait.texture=art.texture("characters/"+lead+".png")
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size.y=240
	portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL
	hero.add_child(portrait)
	var lead_name=label(hero,str(reg.ninjas[lead].name_vi),24)
	lead_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	lead_name.modulate=quality_color(int(store.state.owned[lead].quality))
	var status_line=label(hero,"%d / 144 đồng đội  •  Đội hình %d / 6" % [store.state.owned.size(),store.state.team.size()],15)
	status_line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var primary=button(hero,"Danh sách ninja",growth_screen)
	primary.custom_minimum_size.y=52
	primary.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	primary.add_theme_font_size_override("font_size",20)
	button(hero,"Bố trận",roster).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var locations=GridContainer.new()
	locations.columns=2
	locations.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	locations.size_flags_vertical=Control.SIZE_EXPAND_FILL
	locations.add_theme_constant_override("h_separation",10)
	locations.add_theme_constant_override("v_separation",10)
	content.add_child(locations)
	activity_tile(locations,"Chiêu mộ","Tìm kiếm đồng đội mới.",recruit_screen,"environment/buildings/BLD-010.png")
	activity_tile(locations,"Vĩ Thú","Thu phục và phát triển chín vĩ thú.",beast_screen,"environment/buildings/BLD-027.png")
	activity_tile(locations,"Huyết kế","Phát triển sức mạnh đặc trưng.",bloodline_screen,"environment/buildings/BLD-008.png")
	activity_tile(locations,"Thông linh thú","Quản lý các khế ước triệu hồi.",contract_screen,"environment/buildings/BLD-026.png")

func adventure_hub() -> void:
	open_screen("adventure_hub")
	label(root,"HÀNH TRÌNH NHẪN GIẢ",27)
	var content=HBoxContainer.new()
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",16)
	root.add_child(content)
	var story=PanelContainer.new()
	story.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	story.size_flags_vertical=Control.SIZE_EXPAND_FILL
	story.add_theme_stylebox_override("panel",combat_panel(Color(0.06,0.10,0.14,0.78),Color("#c5a56c"),12))
	content.add_child(story)
	var feature=HBoxContainer.new()
	feature.add_theme_constant_override("separation",12)
	story.add_child(feature)
	var portrait=TextureRect.new()
	portrait.texture=art.texture("portraits/NIN-002.png")
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.18,135,230)
	portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL
	feature.add_child(portrait)
	var story_info=VBoxContainer.new()
	story_info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	story_info.alignment=BoxContainer.ALIGNMENT_CENTER
	feature.add_child(story_info)
	label(story_info,"CỐT TRUYỆN",16).modulate=Color("#e9c477")
	label(story_info,"Tiến về phía trước",27)
	label(story_info,"Chọn ải, đưa đội hình ra trận và nhận thưởng lần đầu.",17).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var story_button=button(story_info,"Cốt truyện",campaign)
	story_button.custom_minimum_size.y=54
	story_button.add_theme_font_size_override("font_size",20)
	var side=VBoxContainer.new()
	side.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.27,230,340)
	side.size_flags_vertical=Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation",8)
	content.add_child(side)
	activity_tile(side,"Hoạt động","Phó bản, tháp và thử thách.",activities_screen,"environment/buildings/BLD-024.png")
	activity_tile(side,"Nhiệm vụ","Mục tiêu và phần thưởng.",quest_screen,"environment/buildings/BLD-022.png")
	activity_tile(side,"Nhiệm vụ tuần","Theo dõi phần thưởng tuần.",weekly_screen,"environment/buildings/BLD-023.png")

func village_district(index:int) -> void:
	village_district_index=clampi(index,0,VillageMap.DISTRICTS.size()-1)
	village_hub()

func village_hub(message:String="") -> void:
	open_screen("village_hub")
	var districts=VillageMap.DISTRICTS
	var district=districts[village_district_index]
	var title_row=HBoxContainer.new()
	root.add_child(title_row)
	var heading=label(title_row,str(district[0]).to_upper(),27)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var built=0
	for id in district[1]:
		if int(store.state.building_states[id].level)>0:built+=1
	label(title_row,str(built)+" / "+str(district[1].size())+" công trình",15)
	if not message.is_empty():label(root,message,16)
	var districts_row=HBoxContainer.new()
	districts_row.add_theme_constant_override("separation",5)
	root.add_child(districts_row)
	for i in range(districts.size()):
		var tab=button(districts_row,str(districts[i][0]),func():village_district(i))
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y=36
		tab.add_theme_font_size_override("font_size",14)
		tab.disabled=i==village_district_index
	var scene=Control.new()
	scene.name="VillageDistrictScene"
	scene.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scene.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var viewport_size=get_viewport_rect().size
	var compact=viewport_size.y<620.0
	scene.custom_minimum_size.y=clampf(viewport_size.y*0.38,138.0,250.0)
	scene.clip_contents=true
	root.add_child(scene)
	var ground=TextureRect.new()
	ground.texture=art.texture("environment/village_ground_p3.png")
	if ground.texture==null:ground.texture=art.texture("environment/village_plate.png")
	ground.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	ground.stretch_mode=TextureRect.STRETCH_SCALE
	ground.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scene.add_child(ground)
	# Building entrances sit on the village scene as individual destinations; the
	# building screen owns all production, upgrade, and staffing actions.
	var slots=[Vector2(0.015,0.16),Vector2(0.211,0.04),Vector2(0.407,0.16),Vector2(0.603,0.04),Vector2(0.799,0.16)]
	for index in range(district[1].size()):
		var id=str(district[1][index])
		var state_row=store.state.building_states[id]
		var place_state="Cấp "+str(int(state_row.level)) if int(state_row.level)>0 else "Chưa dựng • Tổng bộ "+str(int(reg.buildings[id].unlock_hq))
		if not state_row.upgrade.is_empty():place_state="Đang thi công"
		var place=button(scene,str(reg.buildings[id].name_vi)+"\n"+place_state,func():building_screen(id))
		place.name="BuildingEntrance_"+id
		place.anchor_left=slots[index].x
		place.anchor_right=slots[index].x+0.185
		place.anchor_top=slots[index].y
		place.anchor_bottom=0.91
		place.offset_left=2
		place.offset_right=-2
		place.offset_top=1
		place.offset_bottom=-1
		place.icon=art.texture("environment/buildings/"+id+".png")
		place.expand_icon=true
		place.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		place.add_theme_constant_override("icon_max_width",50 if compact else 68)
		place.add_theme_font_size_override("font_size",12 if compact else 15)
		var locked=int(state_row.level)==0
		place.self_modulate=Color(0.82,0.84,0.78,0.96) if locked else Color.WHITE
		place.add_theme_stylebox_override("normal",combat_panel(Color(0.055,0.075,0.065,0.38),Color(0.82,0.72,0.52,0.48),14))
		place.add_theme_stylebox_override("hover",combat_panel(Color(0.10,0.15,0.10,0.82),Color("#f2d08d"),14))
		place.add_theme_stylebox_override("pressed",combat_panel(Color(0.16,0.20,0.12,0.92),Color("#f2d08d"),14))
		place.tooltip_text=str(reg.buildings[id].name_vi)+" • "+place_state
	var actions=HBoxContainer.new()
	actions.add_theme_constant_override("separation",6)
	root.add_child(actions)
	button(actions,"Sản xuất",production_center)
	button(actions,"Chế tạo",craft_screen)
	button(actions,"Thưởng chờ · "+str(store.state.reward_inbox.size()),reward_inbox_screen)
	if store.state.jobs.is_empty():button(actions,"Phân công khởi đầu",func():village_hub("Đã phân công" if store.setup_starter_jobs(reg) else "Chưa đủ nhân lực"))


func talent_display_name(id:String) -> String:
	if id.is_empty():return "Chưa khai mở"
	for row in reg.growth.get("talents",[]):
		if str(row.get("id",""))==id:return str(row.get("name_vi",row.get("name","Thiên phú")))
	return "Thiên phú riêng"

func quality_color(q: int) -> Color:
	return [Color("#c9d1d2"),Color("#99d7ae"),Color("#9fc9ef"),Color("#d0afea"),Color("#efc479"),Color("#eaa495"),Color("#f2dc8e"),Color("#ffdbb5")][clampi(q,1,8)-1]

func stat_title(key: String) -> String:
	if reg.stat_catalog.has(key):return str(reg.stat_catalog[key].name_vi).capitalize()
	var titles={"vitality":"Thể chất","strength":"Sức mạnh","spirit":"Tinh thần","agility":"Nhanh nhẹn","intellect":"Trí tuệ","potential":"Tiềm năng","hp":"Sinh lực","armor":"Giáp","nres":"Kháng nhẫn","hp_regen":"Hồi máu","damage_reduction":"Giảm sát thương","crit_resist":"Kháng chí mạng","patk":"Công thể","armor_pen":"Xuyên giáp","attack_speed":"Tốc đánh","accuracy":"Chính xác","evasion":"Né tránh","counter":"Phản kích","natk":"Công nhẫn","magic_pen":"Xuyên kháng","ncrit":"Chí mạng nhẫn","element_power":"Công nguyên tố","area":"Phạm vi","cast_speed":"Tốc niệm","genjutsu_power":"Công ảo","control_chance":"Khống chế","control_duration":"Thời gian CC","control_resist":"Kháng CC","genjutsu_resist":"Kháng ảo","cleanse":"Giải hiệu ứng","chakra_max":"Chakra tối đa","chakra_regen":"Hồi chakra","chakra_efficiency":"Tiết kiệm chakra","chakra_drain":"Hút chakra","chakra_drain_resist":"Kháng hút","chakra_conversion":"Chuyển chakra","move_speed":"Tốc chạy","pcrit":"Chí mạng thể","crit_damage":"Sát thương chí mạng","lifesteal":"Hút máu","healing":"Trị liệu","cdr":"Giảm hồi chiêu","insight":"Lĩnh ngộ","training_speed":"Tốc tu luyện","comprehension":"Thông hiểu","xp_efficiency":"Hiệu suất EXP","mastery_speed":"Thành thạo","absorption":"Hấp thu"}
	return str(titles.get(key,key))

func ninja_gear_screen(id: String) -> void:
	gear_detail_return_ninja_id=id
	open_screen("ninja_gear")
	var equipped_count=store.state.owned[id].gear.size()
	var layout=ninja_feature_layout(id,"TRANG BỊ","%d / 16 ô đã sử dụng" % equipped_count)
	var content:VBoxContainer=layout.content
	var nav=HBoxContainer.new()
	content.add_child(nav)
	button(nav,"Phát triển ninja",func():growth_detail(id))
	button(nav,"Chế tạo trang bị",gear_craft_screen)
	var rows=scroll_rows(content)
	var grid=GridContainer.new()
	grid.columns=4
	rows.add_child(grid)
	for i in range(1,17):
		var slot="EQ-%03d" % i
		var slot_name=str(reg.gear_templates.get(slot+"-Q1",{}).get("name_vi","Trang bị"))
		var slot_label="Ô "+str(i)+" • "+slot_name
		var equipped=store.state.owned[id].gear.get(slot,"")
		var panel=PanelContainer.new()
		panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		grid.add_child(panel)
		var cell=VBoxContainer.new()
		panel.add_child(cell)
		if equipped!="":button(cell,slot_label+" • "+str(reg.gear_templates[store.state.gear_instances[equipped].template_id].name_vi),func():gear_detail(equipped))
		else:
			label(cell,slot_label+" • Trống",15)
		for gear_id in store.state.gear_instances:
			var g=store.state.gear_instances[gear_id]
			if g.owner=="" and reg.gear_templates[g.template_id].slot_id==slot:
				button(cell,("Thay bằng " if equipped!="" else "Mặc ")+str(reg.gear_templates[g.template_id].name_vi),func():store.equip_gear(reg,id,gear_id);ninja_gear_screen(id))
	button(rows,"Chế tạo trang bị",gear_craft_screen)

func perform_recruit(count:int) -> void:
	var results=store.draw_batch(reg,count)
	if results.is_empty():recruit_screen("Không đủ ngọc hoặc lỗi lưu. Chưa hoàn tất chiêu mộ.");return
	open_screen("recruit")
	var new_count=0
	var fragments=0
	for item in results:
		if item.new:new_count+=1
		else:fragments+=int(item.shards)
	label(root,"KẾT QUẢ CHIÊU MỘ",30)
	label(root,"%d lượt • %d ninja mới • %d mảnh trùng • Đã lưu"%[results.size(),new_count,fragments],18)
	if results.size()==1:
		var item=results[0]
		var id=str(item.id)
		var q=int(item.quality)
		var reveal=HBoxContainer.new()
		reveal.name="NaruRecruitReveal"
		reveal.size_flags_vertical=Control.SIZE_EXPAND_FILL
		reveal.add_theme_constant_override("separation",20)
		root.add_child(reveal)
		var portrait_stage=PanelContainer.new()
		portrait_stage.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.4,320,500)
		portrait_stage.size_flags_vertical=Control.SIZE_EXPAND_FILL
		portrait_stage.add_theme_stylebox_override("panel",combat_panel(Color(0.055,0.085,0.12,0.82),quality_color(q),14))
		reveal.add_child(portrait_stage)
		var hero=VBoxContainer.new()
		hero.alignment=BoxContainer.ALIGNMENT_CENTER
		hero.add_theme_constant_override("separation",10)
		portrait_stage.add_child(hero)
		var tex=art.texture("portraits/"+id+".png")
		if tex==null:tex=art.texture("characters/"+id+".png")
		if tex!=null:
			var img=TextureRect.new()
			img.texture=tex
			img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			img.custom_minimum_size.y=380
			img.size_flags_vertical=Control.SIZE_EXPAND_FILL
			hero.add_child(img)
		var info=VBoxContainer.new()
		info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		info.alignment=BoxContainer.ALIGNMENT_CENTER
		info.add_theme_constant_override("separation",14)
		reveal.add_child(info)
		var rarity=label(info,"PHẨM "+str(reg.recruit.pool[q-1].label),18)
		rarity.modulate=quality_color(q)
		label(info,str(reg.ninjas[id].name_vi),34).modulate=Color("#ffdda5")
		var result_label=label(info,"NINJA MỚI" if item.new else "TRÙNG • MẢNH NINJA",22)
		result_label.modulate=Color("#f3d18b") if item.new else Color("#c6dbe4")
		if not item.new:label(info,"Nhận %d mảnh ninja" % int(item.shards),17)
		var develop=button(info,"PHÁT TRIỂN NINJA",func():growth_detail(id))
		develop.custom_minimum_size.y=56
		develop.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	else:
		var rows=scroll_rows(root)
		var grid=GridContainer.new()
		grid.columns=5
		rows.add_child(grid)
		for item in results:
			var id=str(item.id)
			var q=int(item.quality)
			var panel=PanelContainer.new()
			panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			panel.add_theme_stylebox_override("panel",combat_panel(Color("#22323e"),quality_color(q),9))
			grid.add_child(panel)
			var col=VBoxContainer.new()
			panel.add_child(col)
			var rarity=label(col,str(reg.recruit.pool[q-1].label),21)
			rarity.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			rarity.modulate=quality_color(q)
			var tex=art.texture("portraits/"+id+".png")
			if tex==null:tex=art.texture("characters/"+id+".png")
			if tex!=null:
				var img=TextureRect.new()
				img.texture=tex
				img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				img.custom_minimum_size=Vector2(0,104)
				col.add_child(img)
			var title=label(col,str(reg.ninjas[id].name_vi),14)
			title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			var reward=label(col,"NINJA MỚI" if item.new else "+%d mảnh ninja"%int(item.shards),15)
			reward.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			reward.modulate=Color("#f3d18b") if item.new else Color("#c6dbe4")
			button(col,"Phát triển",func():growth_detail(id))
	var nav=HBoxContainer.new()
	root.add_child(nav)
	button(nav,"Chiêu mộ tiếp",recruit_screen)
	button(nav,"Bố trận",roster)
	button(nav,"Danh sách ninja",growth_screen)

func recruit_history_screen() -> void:
	open_screen("recruit")
	label(root,"LỊCH SỬ CHIÊU MỘ • 100 lượt gần nhất",25)
	var rows=scroll_rows(root)
	var records=store.state.recruit_history.duplicate()
	records.reverse()
	for item in records:
		label(rows,"#%d • %s • %s • %s"%[int(item.draw),reg.recruit.pool[int(item.quality)-1].label,reg.ninjas[item.id].name_vi,"Mới" if item.new else "+%d mảnh"%int(item.shards)],16)
	if records.is_empty():label(rows,"Chưa có lịch sử mới. Tổng lượt cũ vẫn được giữ.",16)
	button(root,"Trở về",recruit_screen)

func recruit_rates_screen() -> void:
	open_screen("recruit")
	label(root,"TỶ LỆ VÀ BẢO HIỂM",27)
	label(root,"Tỷ lệ cơ bản / tỷ lệ thực tế của lượt kế tiếp",17)
	var rows=scroll_rows(root)
	var odds=store.draw_odds(reg)
	for tier in reg.recruit.pool:
		var q=int(tier.quality)
		label(rows,"%s • %.1f%% cơ bản / %.2f%% lượt tới • %d ninja"%[tier.label,float(tier.weight),float(odds[q-1]),tier.ninja_ids.size()],18).modulate=quality_color(q)
		var names=[]
		for id in tier.ninja_ids:names.append(str(reg.ninjas[id].name_vi))
		var line=label(rows,", ".join(names),14)
		line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
	label(rows,"Lượt đầu SR+; bảo hiểm SSR+ 20 lượt và UR+ 80 lượt. Phẩm cao hơn cũng đặt lại bộ đếm tương ứng.",15)
	button(root,"Trở về",recruit_screen)

var fragment_query=""
var fragment_filter=0
var fragment_selected_id=""
func fragment_recruit_target(id:String) -> void:
	fragment_query=""
	fragment_filter=0
	fragment_selected_id=id
	fragment_recruit_screen()

func fragment_recruit_screen(message:String="") -> void:
	open_screen("fragment_recruit")
	var collected=store.state.owned.size()
	label(root,"TÌM ĐỒNG ĐỘI",28)
	label(root,"Chọn một ninja còn thiếu để xem tiến độ chiêu mộ mục tiêu • "+str(collected)+" / 144 đã sở hữu",16)
	if not message.is_empty():label(root,message,16)
	var filter=HBoxContainer.new()
	root.add_child(filter)
	var query=LineEdit.new()
	query.placeholder_text="Tìm tên ninja"
	query.text=fragment_query
	query.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	filter.add_child(query)
	var tiers=OptionButton.new()
	tiers.add_item("Mọi phẩm chất")
	for q in range(1,9):tiers.add_item("Phẩm "+str(reg.recruit.pool[q-1].label))
	tiers.select(fragment_filter)
	filter.add_child(tiers)
	var options=OptionButton.new()
	options.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	filter.add_child(options)
	var candidates=[]
	for id in reg.ninjas:
		if store.state.owned.has(id):continue
		var n=reg.ninjas[id]
		if fragment_filter>0 and int(n.initial_quality)!=fragment_filter:continue
		if not fragment_query.is_empty() and not str(n.name_vi).to_lower().contains(fragment_query.to_lower()):continue
		candidates.append(id)
		var index=options.item_count
		options.add_item(str(n.name_vi)+" • "+str(reg.recruit.pool[int(n.initial_quality)-1].label))
		options.set_item_metadata(index,id)
	if candidates.is_empty():
		label(root,"Không còn ninja phù hợp với bộ lọc này.",19)
		button(root,"Chiêu mộ",recruit_screen)
		return
	if not fragment_selected_id in candidates:fragment_selected_id=str(candidates[0])
	options.select(candidates.find(fragment_selected_id))
	query.text_submitted.connect(func(value):fragment_query=value;fragment_filter=tiers.selected;fragment_recruit_screen())
	button(filter,"Lọc",func():fragment_query=query.text;fragment_filter=tiers.selected;fragment_selected_id="";fragment_recruit_screen())
	options.item_selected.connect(func(index):fragment_selected_id=str(options.get_item_metadata(index));fragment_recruit_screen())
	var detail=HBoxContainer.new()
	detail.size_flags_vertical=Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation",16)
	root.add_child(detail)
	var portrait_stage=PanelContainer.new()
	portrait_stage.custom_minimum_size.x=clampf(get_viewport_rect().size.x*0.31,240,390)
	portrait_stage.size_flags_vertical=Control.SIZE_EXPAND_FILL
	portrait_stage.add_theme_stylebox_override("panel",combat_panel(Color(0.06,0.10,0.14,0.78),Color("#bd9d64"),12))
	detail.add_child(portrait_stage)
	var hero=VBoxContainer.new()
	hero.alignment=BoxContainer.ALIGNMENT_CENTER
	hero.add_theme_constant_override("separation",8)
	portrait_stage.add_child(hero)
	var portrait=TextureRect.new()
	portrait.texture=art.texture("portraits/"+fragment_selected_id+".png")
	if portrait.texture==null:portrait.texture=art.texture("characters/"+fragment_selected_id+".png")
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size.y=300
	portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL
	hero.add_child(portrait)
	var ninja=reg.ninjas[fragment_selected_id]
	var quote=store.fragment_unlock_quote(reg,fragment_selected_id)
	var name_label=label(hero,str(ninja.name_vi),24)
	name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	name_label.modulate=quality_color(int(quote.quality))
	var shards=ProgressBar.new()
	shards.max_value=int(quote.need)
	shards.value=int(quote.stock)
	shards.show_percentage=false
	hero.add_child(shards)
	label(hero,"Mảnh mục tiêu %d / %d" % [int(quote.stock),int(quote.need)],16).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var actions=VBoxContainer.new()
	actions.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	actions.alignment=BoxContainer.ALIGNMENT_CENTER
	detail.add_child(actions)
	if quote.ready and quote.gate:
		var unlock=button(actions,"CHIÊU MỘ %s" % str(ninja.name_vi),func():fragment_recruit_screen("Đã chiêu mộ" if store.unlock_by_fragments(reg,fragment_selected_id) else "Chưa đủ điều kiện"))
		unlock.custom_minimum_size.y=56
		unlock.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	else:
		var purchase=store.target_fragment_purchase_quote(reg,fragment_selected_id)
		var qty=int(purchase.get("quantity",0))
		var cost:Dictionary=purchase.get("cost",{})
		var ryo=button(actions,"ĐỔI %d MẢNH • %d SAO • %d RYO" % [qty,int(cost.get("RES-134",0)),int(cost.get("RES-001",0))],func():fragment_recruit_screen("Đã đổi %d mảnh" % qty if store.buy_target_fragments(reg,fragment_selected_id,qty) else "Chưa đủ điều kiện"))
		ryo.custom_minimum_size.y=56
		ryo.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		ryo.disabled=not bool(purchase.get("ready",false))
		if not quote.gate:label(actions,"Cần Tổng bộ cấp 5 và Điện thức tỉnh.",16)
		elif qty==0:journey_shortages(actions,Journey.missing(store.state,quote.cost))
		else:label(actions,"Đổi %d / %d mảnh còn thiếu trong một giao dịch." % [qty,int(purchase.remaining)],16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button(actions,"Nguồn mảnh sao",func():resource_detail("RES-134"))
		label(actions,"Mỗi ninja cần %d mảnh để gia nhập. Thưởng ải, thí luyện và nhiệm vụ cung cấp nguyên liệu." % int(quote.need),17).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(actions,"Chiêu mộ thông thường",recruit_screen)
	button(actions,"Trở về danh sách ninja",growth_screen)

func recruit_screen(message: String="") -> void:
	open_screen("recruit")
	label(root,"CHIÊU MỘ NINJA",30)
	label(root,"Thu thập đồng đội • Phát triển từ mảnh • Lập đội hình",17)
	if not message.is_empty():label(root,message,16)
	var panel=PanelContainer.new()
	panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",combat_panel(Color(0.08,0.12,0.18,0.65),Color("#b79a62"),10))
	root.add_child(panel)
	var content=VBoxContainer.new()
	content.alignment=BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation",12)
	panel.add_child(content)
	var display=HBoxContainer.new()
	display.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_child(display)
	for id in ["NIN-041","NIN-042","NIN-060","NIN-093"]:
		var tile=VBoxContainer.new()
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		display.add_child(tile)
		var tex=art.texture("portraits/"+id+".png")
		if tex==null:tex=art.texture("characters/"+id+".png")
		if tex!=null:
			var img=TextureRect.new()
			img.texture=tex
			img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			img.custom_minimum_size=Vector2(0,140)
			img.size_flags_vertical=Control.SIZE_EXPAND_FILL
			tile.add_child(img)
		var title=label(tile,str(reg.ninjas[id].name_vi),14)
		title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		title.modulate=quality_color(int(reg.ninjas[id].initial_quality))
	label(content,"BỘ SƯU TẬP • %d / 144 ninja" % store.state.owned.size(),22).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(content,"Ngọc: %d • Tổng lượt: %d • Lượt kế tiếp tối thiểu %s"%[int(store.state.inventory.get("RES-002",0)),int(store.state.draws),reg.recruit.pool[store.next_draw_floor()-1].label],18).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var pity=HBoxContainer.new()
	content.add_child(pity)
	for item in [["SSR+",int(store.state.pity4),20],["UR+",int(store.state.pity5),80]]:
		var p=VBoxContainer.new()
		p.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pity.add_child(p)
		label(p,"%s • còn tối đa %d lượt"%[item[0],maxi(1,int(item[2])-int(item[1]))],16)
		var bar=ProgressBar.new()
		bar.max_value=int(item[2])
		bar.value=int(item[1])
		bar.show_percentage=false
		bar.custom_minimum_size.y=13
		p.add_child(bar)
	var draw_row=HBoxContainer.new()
	content.add_child(draw_row)
	var one=button(draw_row,"CHIÊU MỘ ×1\n%d ngọc"%int(reg.recruit.price.single),recruit_one)
	one.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	one.custom_minimum_size.y=58
	one.disabled=int(store.state.inventory.get("RES-002",0))<int(reg.recruit.price.single)
	var ten=button(draw_row,"CHIÊU MỘ ×10\n%d ngọc"%int(reg.recruit.price.ten),func():perform_recruit(10))
	ten.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	ten.custom_minimum_size.y=58
	ten.disabled=int(store.state.inventory.get("RES-002",0))<int(reg.recruit.price.ten)
	ten.add_theme_stylebox_override("normal",combat_panel(Color("#805b31"),Color("#d8b675"),8))
	var nav=HBoxContainer.new()
	root.add_child(nav)
	button(nav,"Tỷ lệ / Danh sách",recruit_rates_screen)
	button(nav,"Lịch sử",recruit_history_screen)
	button(nav,"Thu thập mảnh",fragment_recruit_screen)
	button(nav,"Nguồn ngọc",func():resource_detail("RES-002"))
	button(nav,"Danh sách ninja",growth_screen)
	for item in nav.get_children():
		if item is Button:item.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func cost_text(inputs: Array) -> String:
	var parts=[]
	for r in inputs:
		parts.append("%s %s/%s" % [reg.resources[r.resource_id].name_vi,store.state.inventory.get(r.resource_id,0),r.qty])
	return " · ".join(parts)

func craft_select_workshop(id: String) -> void:
	craft_building_filter=id
	craft_screen()

func craft_screen(message: String="") -> void:
	var rows=activity_rows("CHẾ TẠO",message,func():home_screen(),"craft","Chế tạo","Làng")
	screen_id="craft"
	button(rows,str(reg.gear_templates.size())+" mẫu trang bị",gear_craft_screen)
	var recipe_buildings: Array[String]=[]
	var recipe_counts={}
	for recipe_id in reg.recipes:
		var recipe=reg.recipes[recipe_id]
		var building_id=str(recipe.building_id)
		if not recipe_buildings.has(building_id):recipe_buildings.append(building_id)
		recipe_counts[building_id]=int(recipe_counts.get(building_id,0))+1
	recipe_buildings.sort()
	if not craft_building_filter.is_empty() and not recipe_counts.has(craft_building_filter):craft_building_filter=""
	craft_visible_recipe_count=0
	if craft_building_filter.is_empty():
		label(rows,str(reg.recipes.size())+" công thức • Chọn xưởng để xem sản xuất theo công trình.",18)
		var grid=GridContainer.new()
		grid.columns=3
		grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		rows.add_child(grid)
		for building_id in recipe_buildings:
			var building_name=str(reg.buildings[building_id].name_vi)
			var recipe_count=int(recipe_counts[building_id])
			var level=Village.level(store.state,building_id)
			var tile_title=building_name+" • "+str(recipe_count)+" công thức"
			var tile_description="Cấp xưởng "+str(level)+" • Mở công thức và quản lý sản xuất."
			var tile_action=Callable(self,"craft_select_workshop").bind(building_id)
			activity_tile(grid,tile_title,tile_description,tile_action,"environment/buildings/"+building_id+".png")
		return
	button(rows,"Tất cả xưởng",Callable(self,"craft_select_workshop").bind(""))
	var selected_name=str(reg.buildings[craft_building_filter].name_vi)
	label(rows,selected_name+" • Cấp "+str(Village.level(store.state,craft_building_filter)),20)
	for id in reg.recipes:
		var recipe=reg.recipes[id]
		if str(recipe.building_id)!=craft_building_filter:continue
		craft_visible_recipe_count+=1
		var line=HBoxContainer.new()
		rows.add_child(line)
		var l=label(line,"%s ×%d • %s" % [reg.resources[recipe.output.resource_id].name_vi,int(recipe.output.qty),cost_text(recipe.inputs)],15)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		l.tooltip_text=l.text
		button(line,"Mở xưởng",func():building_screen(recipe.building_id))
		var b=button(line,"Đặt",func():craft_screen("Đã đặt" if store.production(reg,recipe.building_id,id,false) else "Thiếu nguyên liệu / công nhân / cấp xưởng"))
		var quote=Village.recipe_quote(store.state,recipe)
		b.disabled=not quote.ready
		b.tooltip_text="Mẻ đủ nguyên liệu: "+str(quote.affordable)+" • Xưởng "+str(quote.level)+"/"+str(quote.required_level)+(" • Chưa có nhân lực" if not quote.staffed else "")
		button(line,"Nguồn",func():resource_detail(str(recipe.output.resource_id)))
		var queued=button(line,"Xếp hàng",func():craft_screen("Đã xếp 5 mẻ" if store.enqueue_recipe(reg,str(recipe.building_id),id,5) else "Hết chỗ / chưa mở"))
		queued.disabled=int(store.state.building_states[recipe.building_id].get("waiting_orders",[]).size())>=5 or int(quote.level)<int(quote.required_level)

func resource_detail(id: String,message: String="") -> void:
	if resource_detail_selected_id!=id:resource_detail_tab=0
	resource_detail_selected_id=id
	var rows=activity_rows(str(reg.resources[id].name_vi),"Trong kho: "+str(store.state.inventory.get(id,0))+((" • "+message) if message!="" else ""),inventory_screen,"resource_detail","Kho đồ","Kho")
	screen_id="resource_detail"
	var tabs=HBoxContainer.new()
	rows.add_child(tabs)
	var overview_tab=button(tabs,"Tổng quan",func():resource_detail_tab=0;resource_detail(id))
	var sources_tab=button(tabs,"Nguồn",func():resource_detail_tab=1;resource_detail(id))
	var uses_tab=button(tabs,"Công dụng",func():resource_detail_tab=2;resource_detail(id))
	for tab_button in [overview_tab,sources_tab,uses_tab]:
		tab_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if resource_detail_tab==0:
		overview_tab.disabled=true
	elif resource_detail_tab==1:
		sources_tab.disabled=true
	else:
		uses_tab.disabled=true
	var quest_sources=[]
	for quest_id in reg.quests:
		var quest=reg.quests[quest_id]
		for reward in quest.reward:
			if str(reward.resource_id)==id:
				quest_sources.append({"id":str(quest_id),"name":str(quest.name_vi)})
				break
	if resource_detail_tab==0:
		label(rows,"Tài nguyên của làng",18)
		if quest_sources.size()==1:
			var source_quest_id=str(quest_sources[0].id)
			var quest_action=button(rows,"Mở nhiệm vụ: "+str(quest_sources[0].name),func():quest_screen("",source_quest_id,id))
			quest_action.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var food=Activities.food_quote(store.state,id)
		if not food.is_empty():
			var consume=button(rows,"Ăn • hồi "+str(food.gain)+" thể lực",func():resource_detail(id,"Đã hồi thể lực" if store.use_world_food(id) else "Chưa đủ điều kiện"))
			consume.disabled=not food.ready
			label(rows,"Hạn mức thức ăn hôm nay: "+str(food.used)+"/36 thể lực",16)
		if reg.resources[id].tradable and not id in ["RES-001","RES-002","RES-003","RES-004","RES-005"]:
			var unit=maxi(1,floori(float(reg.resources[id].base_price_ryo)*0.35))
			var qty=mini(100,int(store.state.inventory.get(id,0)))
			var sell=button(rows,"Bán %d • %d Ryo" % [qty,unit*qty],func():resource_trade_result(id,store.sell_surplus(reg,id,qty)))
			sell.disabled=qty<=0
		var order=store.merchant_quote(reg,id)
		if not order.is_empty():
			var order_button=button(rows,"Lệnh thương hội: %d vật phẩm • nhận %d Ryo (%d/3 hôm nay)" % [int(order.qty),int(order.total),int(order.used)],func():resource_trade_result(id,store.fulfill_merchant_order(reg,id)))
			order_button.disabled=not order.ready
			order_button.tooltip_text="Chỉ bán phần vượt 80% kho; tối đa 10% sức chứa mỗi đơn."
	elif resource_detail_tab==1:
		label(rows,"Chọn một nguồn để tiếp tục",18)
		for source in reg.supply:
			if source.resource_id==id:
				var source_names={"trial":"Thí luyện cá nhân","bloodline_trial":"Thử thách huyết kế","mission":"Nhiệm vụ ninja","mission_or_library":"Nhiệm vụ hoặc Thư viện","territory":"Sản xuất tại lãnh địa","boss_or_contract":"Boss hoặc khế ước","recipe":"Chế tạo"}
				label(rows,"%s • Tổng bộ cấp %d • %d mỗi %d giây" % [str(source_names.get(str(source.source_type),"Hoạt động")),int(source.source_min_hq),int(source.base_yield),int(source.period_seconds)],16)
				button(rows,"Mở "+str(reg.buildings[source.building_id].name_vi),func():building_screen(source.building_id))
				if source.source_type in ["mission","mission_or_library","trial","bloodline_trial"]:button(rows,"Chọn ninja thực hiện",mission_screen)
				if source.source_type in ["trial","bloodline_trial"]:
					var ready=store.trial_roster(reg,id)
					var roster=ready.slice(0,6)
					var names=[]
					for ninja in roster:names.append(reg.ninjas[ninja].name_vi)
					label(rows,"Sẵn sàng: "+str(ready.size())+" ninja • mỗi ninja đấu riêng và có hồi chiêu",16)
					var batch=button(rows,"Đấu thử thách với "+str(roster.size())+" ninja",func():
						var result=store.resource_trial_batch(reg,id,roster)
						resource_detail(id,"Đã đấu %d, thắng %d, nhận %d" % [int(result.attempts),int(result.wins),int(result.earned)]))
					batch.disabled=roster.is_empty()
					batch.tooltip_text=", ".join(PackedStringArray(names))
				if source.source_type=="territory":
					for territory in reg.territories.values():
						for item in territory.resources:
							if item.resource_id==id:
								var own=store.state.territory_states[territory.id].owner=="FAC-009"
								var territory_id=str(territory.id)
								button(rows,str(territory.name_vi)+(" • Đang kiểm soát" if own else " • Chưa kiểm soát"),func():selected_territory=territory_id;world_screen())
					button(rows,"Mở nhẫn giới",func():world_screen())
				if source.source_type=="boss_or_contract":
					if id=="RES-148":label(rows,"Thưởng từ Boss khi đã mở Khu Thông Linh hoặc Điện Vĩ Thú.",16)
					button(rows,"Mở chiến dịch",campaign)
					for stage_id in reg.stages:
						if reg.stages[stage_id].boss_id!=null and store.state.cleared.has(stage_id):
							var stage=reg.stages[stage_id]
							var replay=button(rows,"Đánh lại "+str(stage.name_vi)+" • "+str(stage.stamina_cost)+" thể lực",func():start_battle(stage))
							replay.disabled=int(store.state.stamina)<int(stage.stamina_cost) or store.state.team.is_empty()
		for territory in reg.territories.values():
			var q=World.harvest_quote(reg,store.state,str(territory.id),id)
			if q.is_empty():continue
			var target=str(territory.id)
			button(rows,"Khai thác "+str(territory.name_vi)+" • "+("Sẵn sàng" if q.ready else "Cần xưởng / nhân lực / hồi"),func():selected_territory=target;world_screen())
		for seller in ResourceGuide.sellers(reg,store.state,id):
			var faction=str(seller.faction)
			button(rows,"%s • kho %d • %d Ryo • %s" % [reg.factions[faction].name_vi,int(seller.stock),int(seller.price),"Có thể mua" if seller.accessible else "Cần giao thương"],func():faction_screen(faction))
		for expedition in WorldCatalog.for_resource(id):
			var expedition_id=str(expedition.id)
			button(rows,"Phó bản: "+str(expedition.name)+" • thưởng thêm "+str(expedition.qty),func():expedition_detail(expedition_id))
		var stage_ids=ResourceGuide.stage_sources(reg,id)
		if not stage_ids.is_empty():
			var stage_names=[]
			for stage_id in stage_ids.slice(0,8):stage_names.append(str(reg.stages[stage_id].name_vi))
			label(rows,"Phần thưởng ải: "+", ".join(PackedStringArray(stage_names))+(" …" if stage_ids.size()>8 else ""),16)
			for stage_id in stage_ids.slice(0,12):
				var stage=reg.stages[stage_id]
				var replay=button(rows,str(stage.name_vi),func():start_battle(stage))
				replay.disabled=(stage.requires!=null and not store.state.cleared.has(str(stage.requires))) or int(store.state.stamina)<int(stage.stamina_cost) or store.state.team.is_empty()
			if stage_ids.size()>12:button(rows,"Xem các ải còn lại",campaign)
		for quest in quest_sources:label(rows,"Nhiệm vụ: "+str(quest.name),16)
	else:
		var has_usage=false
		for recipe in reg.recipes.values():
			if recipe.output.resource_id==id:
				has_usage=true
				label(rows,"Công thức • %s ×%d • %s • %d giây" % [reg.resources[recipe.output.resource_id].name_vi,int(recipe.output.qty),cost_text(recipe.inputs),int(recipe.duration_s)],16)
				button(rows,"Mở xưởng",func():building_screen(recipe.building_id))
			for item in recipe.inputs:
				if item.resource_id==id:
					has_usage=true
					label(rows,"Dùng để chế: "+str(reg.resources[recipe.output.resource_id].name_vi),16)
					button(rows,"Mở xưởng",func():building_screen(recipe.building_id))
		if not has_usage:label(rows,"Tài nguyên này chưa có công thức sử dụng.",16)

func world_point(map: Control,id: String) -> Vector2:
	var c=reg.territories[id].coords
	var max_x=1.0
	var max_y=1.0
	for d in reg.territories.values():
		max_x=maxf(max_x,float(d.coords[0]))
		max_y=maxf(max_y,float(d.coords[1]))
	return Vector2(25+float(c[0])/max_x*(map.size.x-55),25+float(c[1])/max_y*(map.size.y-55))

# Read-only encyclopedia: current registry, not copied combat data.
func wiki_database() -> Dictionary:
	match wiki_category:
		0:return reg.ninjas
		1:return reg.names
		2:return reg.passives
		3:return reg.gear_templates
		4:return reg.resources
		5:return reg.buildings
		6:return reg.recipes
		7:return reg.stages
		8:return reg.territories
		9:
			if wiki_stats.is_empty():
				var definitions=JSON.parse_string(FileAccess.get_file_as_string("res://data/stats.json"))
				if definitions is Array:
					for item in definitions:wiki_stats[str(item.id)]=item
			return wiki_stats
		10:return reg.forms
		11:return reg.combos
	return {}

func wiki_name(id:String,row:Dictionary) -> String:
	if wiki_category==6:return str(reg.resources[row.output.resource_id].name_vi)
	if wiki_category==1 and reg.p2_design.has(id) and reg.p2_skills.has(id):return str(reg.p2_design[id].name_vi)
	var display_name=str(row.get("name_vi",row.get("name",""))).strip_edges()
	return display_name if not display_name.is_empty() else "Mục nội dung"

func wiki_screen() -> void:
	open_screen("wiki")
	label(root,"BÁCH KHOA NHẪN GIỚI",28)
	label(root,"Tra cứu Ninja, nhẫn thuật, trang bị và cách phát triển đội hình.",16)
	var help_row=HBoxContainer.new()
	root.add_child(help_row)
	button(help_row,"Hướng dẫn chơi",player_guide_screen)
	button(help_row,"Nguồn vật phẩm",func():wiki_category=4;wiki_query="";wiki_page=0;wiki_screen())
	button(help_row,"Thuộc tính",func():wiki_category=9;wiki_query="";wiki_page=0;wiki_screen())
	button(help_row,"Hình thái",func():wiki_category=10;wiki_query="";wiki_page=0;wiki_screen())
	button(help_row,"Combo",func():wiki_category=11;wiki_query="";wiki_page=0;wiki_screen())
	var controls=HBoxContainer.new()
	root.add_child(controls)
	var category=OptionButton.new()
	for title_text in ["Ninja","Nhẫn thuật","Nội tại","Trang bị","Tài nguyên","Công trình","Sản xuất","Cốt truyện","Lãnh địa","Thuộc tính","Hình thái","Combo"]:category.add_item(title_text)
	category.select(wiki_category)
	controls.add_child(category)
	var query=LineEdit.new()
	query.placeholder_text="Tìm theo tên"
	query.text=wiki_query
	query.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	controls.add_child(query)
	button(controls,"Tìm",func():wiki_query=query.text;wiki_page=0;wiki_screen())
	query.text_submitted.connect(func(value):wiki_query=value;wiki_page=0;wiki_screen())
	category.item_selected.connect(func(index):wiki_category=index;wiki_query="";wiki_page=0;wiki_screen())
	var db=wiki_database()
	var ids=[]
	for key in db:
		if wiki_query.is_empty() or wiki_name(key,db[key]).to_lower().contains(wiki_query.to_lower()):ids.append(key)
	var last=maxi(0,ceili(float(ids.size())/20.0)-1)
	wiki_page=clampi(wiki_page,0,last)
	var pagination=HBoxContainer.new()
	root.add_child(pagination)
	var prev=button(pagination,"Trang trước",func():wiki_page-=1;wiki_screen())
	prev.disabled=wiki_page==0
	label(pagination,"%d mục / %d • Trang %d/%d" % [ids.size(),db.size(),wiki_page+1,last+1],16)
	var next=button(pagination,"Trang sau",func():wiki_page+=1;wiki_screen())
	next.disabled=wiki_page>=last
	var rows=scroll_rows(root)
	for key in ids.slice(wiki_page*20,(wiki_page+1)*20):
		var panel=PanelContainer.new()
		panel.add_theme_stylebox_override("panel",combat_panel(Color("#202b32"),Color("#4b6264"),6))
		rows.add_child(panel)
		var line=HBoxContainer.new()
		panel.add_child(line)
		var name_label=label(line,wiki_name(key,db[key]),17)
		name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button(line,"Xem",func():wiki_detail(str(key)))
	if ids.is_empty():label(rows,"Không tìm thấy mục phù hợp.",18)
	button(root,"Về làng",menu)

func player_guide_screen() -> void:
	open_screen("wiki")
	label(root,"HƯỚNG DẪN CHƠI • TỪ KHỞI ĐẦU ĐẾN HẬU KỲ",27)
	label(root,"Các lối tắt mở đúng chức năng game; không cấp tài nguyên hoặc bỏ qua điều kiện.",16)
	var rows=scroll_rows(root)
	activity_tile(rows,"1. Quản lý làng","Phân công nhân lực ở làng, khai thác gỗ/đá, nâng Tổng bộ. Kiểm tra xưởng thiếu nguyên liệu trước khi mở rộng.",menu)
	activity_tile(rows,"2. Phát triển ninja","Xem ninja sở hữu, cấp, sao, nhẫn thuật và trang bị. Chọn đội hình trước khi vào ải.",growth_screen)
	activity_tile(rows,"3. Vượt cốt truyện","Đánh ải theo thứ tự mở khóa, dùng thể lực; tuyệt kỹ do người chơi yêu cầu. Rút lui khi cần.",campaign)
	activity_tile(rows,"4. Sản xuất và nguồn vật phẩm","Tra nguồn, đặt công thức, đặt tồn kho mục tiêu hoặc hàng đợi. Thiếu nguyên liệu thì chờ.",production_center)
	activity_tile(rows,"5. Hoạt động và phó bản","Nhận nhiệm vụ, phó bản tái chiến và tháp theo điều kiện thực tế; xem thưởng trước khi vào.",activities_screen)
	activity_tile(rows,"6. Nhẫn giới và phát triển hậu kỳ","Khám phá, ngoại giao, thương mại, chiếm và phát triển lãnh thổ. Thu phục vĩ thú khi đủ điều kiện.",world_screen)
	button(root,"Danh sách bách khoa",wiki_screen)

func wiki_cost(rows:Node,items:Array,title_text:String) -> void:
	label(rows,title_text,18)
	for item in items:
		var resource_id=str(item.resource_id)
		var line=HBoxContainer.new()
		rows.add_child(line)
		var l=label(line,str(reg.resources[resource_id].name_vi)+" × "+str(item.qty),16)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button(line,"Nguồn",func():resource_detail(resource_id))

func wiki_detail(id:String) -> void:
	var db=wiki_database()
	if not db.has(id):wiki_screen();return
	var row=db[id]
	open_screen("wiki")
	label(root,wiki_name(id,row),26)
	var rows=scroll_rows(root)
	match wiki_category:
		0:
			label(rows,"Thời kỳ: "+str(row.era)+" • Phẩm "+str(row.initial_quality)+" • "+str(row.role_hint),18)
			label(rows,"Nguyên tố: "+", ".join(PackedStringArray(row.chakra_elements)),16)
			var names_vi={"vitality":"Thể chất","strength":"Sức mạnh","spirit":"Tinh thần","agility":"Nhanh nhẹn","intellect":"Trí tuệ","potential":"Tiềm năng"}
			for stat in row.base_stats:label(rows,str(names_vi.get(stat,stat))+" • Nền "+str(row.base_stats[stat])+" • Tăng/cấp "+str(row.level_growth.get(stat,0)),16)
			label(rows,"Thiên phú: "+str(row.fixed_talent),16)
			for skill_id in row.skills+row.additional_skill_ids:
				var name_text=str(reg.p2_design[skill_id].name_vi) if reg.p2_skills.has(skill_id) else str(reg.names[skill_id].name_vi)
				button(rows,name_text,func():wiki_category=1;wiki_detail(skill_id))
			if store.state.owned.has(id):button(rows,"Ninja đang sở hữu",func():growth_detail(id))
		1:
			var skill=reg.p2_skills.get(id,reg.skills.get(id,{}))
			if not skill.is_empty():
				var kind_names={"basic":"Đánh thường","auto":"Nhẫn thuật","ultimate":"Tuyệt kỹ"}
				var element_names={"neutral":"Không thuộc tính","fire":"Hỏa","water":"Thủy","earth":"Thổ","wind":"Phong","lightning":"Lôi","wood":"Mộc","ice":"Băng","poison":"Độc","yin":"Âm","yang":"Dương","space":"Không gian","lava":"Dung độn","gravity":"Trọng lực","bone":"Cốt độn","explosion":"Bộc độn","sage":"Hiền nhân","boil":"Thủy độn","magnet":"Từ độn","dust":"Trần độn"}
				label(rows,str(kind_names.get(str(skill.get("kind","")),"Nhẫn thuật"))+" • "+str(element_names.get(str(skill.get("element","")),"Nhẫn thuật")),16)
				label(rows,"Chakra "+str(skill.get("chakra",0))+" • Hồi chiêu "+str(skill.get("cooldown_s",0))+"s • Tầm "+str(skill.get("range_m",0))+"m",16)
				for effect in skill.get("effects",[]):
					var effect_names={"damage":"Gây sát thương","apply_status":"Gây hiệu ứng","shield":"Tạo lá chắn","summon":"Thông linh","activate_form":"Kích hoạt hình thái","heal":"Hồi máu","cleanse":"Giải hiệu ứng","temporary_stance":"Tư thế chiến đấu","chakra_restore":"Hồi chakra","dash":"Lao tới","counter":"Phản đòn"}
					var effect_text=str(effect_names.get(str(effect.get("type","")),"Hiệu ứng"))
					if effect.has("coefficient"):effect_text+=" • hệ số "+str(effect.coefficient)
					var status_id=str(effect.get("status",""))
					if not status_id.is_empty():effect_text+=" • "+str(reg.status_catalog.get(status_id,{}).get("name_vi","Hiệu ứng"))
					label(rows,effect_text,16)
		2:
			label(rows,"Nội tại • "+str(row.name_vi),18)
			if str(row.effect.type) in ["stat_relative_bonus","stat_relative_penalty"]:
				label(rows,"Tác dụng: "+("Tăng " if row.effect.type=="stat_relative_bonus" else "Giảm ")+stat_title(str(row.effect.key))+" %.1f%%" % (float(row.effect.base)*100.0),16)
			else:label(rows,"Tác dụng phát huy theo điều kiện chiến đấu.",16)
			label(rows,"Mở từ cảnh "+str(row.unlock.realm),16)
		3:
			label(rows,"Giai "+str(row.quality)+" • Vị trí "+str(row.slot_id)+" • "+str(row.base_stat)+" +"+str(row.base_value),18)
			label(rows,"Nhóm thuộc tính phụ: "+str(row.affix_pool)+" • Ô khảm "+str(row.socket_count),16)
			wiki_cost(rows,row.craft.inputs,"Nguyên liệu chế tạo")
			button(rows,"Mở xưởng rèn",gear_craft_screen)
		4:
			label(rows,"Kho "+str(store.state.inventory.get(id,0))+" • Giá cơ sở "+str(row.base_price_ryo)+" Ryo",18)
			button(rows,"Nguồn thu thập và công dụng",func():resource_detail(id))
		5:
			label(rows,"Tổng bộ yêu cầu cấp "+str(row.unlock_hq)+" • Cấp tối đa "+str(row.max_level)+" • Hiện tại "+str(Village.level(store.state,id)),18)
			for recipe_id in row.recipe_ids:button(rows,str(reg.resources[reg.recipes[recipe_id].output.resource_id].name_vi),func():wiki_category=6;wiki_detail(recipe_id))
			button(rows,"Quản lý công trình",func():building_screen(id))
		6:
			label(rows,str(reg.buildings[row.building_id].name_vi)+" • Cấp xưởng "+str(row.min_building_level)+" • "+str(row.duration_s)+" giây/mẻ • "+str(row.output.qty)+" sản phẩm",18)
			wiki_cost(rows,row.inputs,"Nguyên liệu gốc (chưa tính tiết kiệm nghề)")
			button(rows,"Mở xưởng",func():building_screen(row.building_id))
		7:
			var prerequisite="Bắt đầu hành trình" if row.requires==null else str(reg.stages.get(str(row.requires),{}).get("name_vi","Ải trước"))
			label(rows,"Thể lực "+str(row.stamina_cost)+" • Mở sau "+prerequisite+" • "+("Đã vượt" if store.state.cleared.has(id) else "Chưa vượt"),18)
			for npc_id in row.enemy_ids:
				var npc=reg.npcs[npc_id]
				label(rows,str(reg.ninjas[npc.template_ninja_id].name_vi)+" • Cấp "+str(npc.level),16)
			wiki_cost(rows,row.first_clear_rewards,"Thưởng lần đầu")
			wiki_cost(rows,row.repeat_rewards,"Thưởng tái chiến")
			button(rows,"Cốt truyện",campaign)
		8:
			var t=store.state.territory_states[id]
			if t.discovered:
				label(rows,str(row.country)+" • "+("Trung lập" if t.owner==null else str(reg.factions[t.owner].name_vi)),18)
				for resource in row.resources:label(rows,str(reg.resources[resource.resource_id].name_vi)+" • "+str(resource.yield_per_tick),16)
			else:label(rows,"Chưa khám phá • cần đi đến lãnh địa.",16)
			button(rows,"Bản đồ",func():selected_territory=id;world_screen())
		9:
			var rule=reg.stat_rules.get(id,{})
			label(rows,"Nhóm "+str(row.get("group",""))+" • Đơn vị "+str(row.get("unit","")),18)
			if rule.has("formula"):label(rows,str(rule.formula),16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			label(rows,"Thuộc tính ảnh hưởng đến sức mạnh, phòng thủ hoặc khả năng hỗ trợ của ninja.",16)
		10:
			var form=reg.p2_forms.get(id,{})
			label(rows,str(reg.ninjas[row.ninja_id].name_vi)+" • Mở cảnh "+str(row.unlock_realm),18)
			wiki_cost(rows,[{"resource_id":row.require_resource,"qty":row.resource_count}],"Điều kiện mở")
			if not form.is_empty():
				var activation=form.activation
				label(rows,"Chakra "+str(activation.manual_chakra)+" • Thời gian "+str(activation.duration_s)+"s • Hồi "+str(activation.cooldown_s)+"s",16)
				for key in form.effect.get("stat",{}):label(rows,stat_title(str(key))+" ×"+str(form.effect.stat[key]),16)
		11:
			var combo=reg.p2_combos.get(id,row)
			label(rows,"Thành viên",18)
			for ninja_id in combo.member_ids:label(rows,str(reg.ninjas[ninja_id].name_vi),16)
			label(rows,"Cửa sổ "+str(combo.get("window_s",""))+"s • Hồi "+str(combo.cooldown_s)+"s",16)
			var effect=combo.get("effect",{})
			if effect is Dictionary:label(rows,str(effect.get("description",""))+" • hệ số "+str(effect.get("total_coefficient","")),16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			label(rows,"Yêu cầu đủ thành viên sống và sự kiện kỹ năng hợp lệ. Không bảo đảm tự phát trong mọi trận.",16)
	button(root,"Danh sách bách khoa",wiki_screen)

func settings_screen(message: String="") -> void:
	open_screen("settings")
	label(root,"CÀI ĐẶT",28)
	label(root,message,16)
	var tabs=HBoxContainer.new()
	root.add_child(tabs)
	if not internal_tools and settings_tab>1:settings_tab=0
	var tab_names=["Chung","Lưu & hướng dẫn"]
	if internal_tools:tab_names.append("Thử nghiệm")
	for i in range(tab_names.size()):
		var tab=button(tabs,tab_names[i],func():settings_tab=i;settings_screen())
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.disabled=settings_tab==i
	var rows=scroll_rows(root)
	if settings_tab==0:
		var sound=CheckButton.new()
		sound.text="Âm thanh"
		sound.button_pressed=bool(store.state.get("settings",{}).get("sound",true))
		rows.add_child(sound)
		sound.toggled.connect(func(on):change_setting("sound",on))
		var cutin=CheckButton.new()
		cutin.text="Hiệu ứng chiêu thức"
		cutin.button_pressed=bool(store.state.get("settings",{}).get("cutin",true))
		rows.add_child(cutin)
		cutin.toggled.connect(func(on):change_setting("cutin",on))
		var effect=CheckButton.new()
		effect.text="Hiệu ứng đường đạn"
		effect.button_pressed=bool(store.state.get("settings",{}).get("projectiles",true))
		rows.add_child(effect)
		effect.toggled.connect(func(on):change_setting("projectiles",on))
		return
	if settings_tab==1:
		button(rows,"Lưu game",func():settings_screen("Đã lưu" if store.save_now() else "Lỗi lưu"))
		button(rows,"Tải lại save",func():store.load_or_new(reg);apply_settings();settings_screen(store.load_notice if store.load_notice!="" else "Đã tải"))
		button(rows,"Xuất / nhập save",save_screen)
		button(rows,"Bách khoa",wiki_screen)
		button(rows,"Hướng dẫn",player_guide_screen)
		label(rows,"Game offline; bản Web dùng dữ liệu trình duyệt. Hãy sao lưu JSON trước khi đổi bản.",17)
		return
	var shortcuts=HBoxContainer.new()
	rows.add_child(shortcuts)
	button(shortcuts,"Thử 6v6 • R12",start_art_review)
	button(shortcuts,"Thử sprite tĩnh 6v6",func():start_art_review(true))
	var art_row=HBoxContainer.new()
	rows.add_child(art_row)
	button(art_row,"Nạp gói mỹ thuật riêng",choose_review_art)
	label(rows,"Nạp JSON đủ 14 clip / 84 cel. Chỉ Naruto và Sasuke được lưu cục bộ ở đợt này; bộ chưa đủ bị từ chối.",15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(art_row,"Trận thử mỹ thuật 6v6",start_art_review)
	button(art_row,"Bật / tắt review",func():
		art.enabled=not art.enabled and not art.textures.is_empty()
		art.source_label="REVIEW RIÊNG • "+str(art.textures.size())+" ảnh" if art.enabled else "DEV • tắt gói review"
		settings_screen(art.source_label))
	var coverage=art.product_coverage()
	label(rows,art.source_label+" • %d sprite / %d chân dung • %d/30 công trình" % [coverage.characters,coverage.portraits,coverage.buildings],15)
	label(rows,"Ảnh tĩnh: %d/144 ninja • %d/144 ảnh danh sách • %d sprite vector tạm" % [coverage.renderable_ninjas,coverage.renderable_portraits,coverage.static_candidates],15)
	label(rows,"Animation metadata: %d • Bộ đủ 14 clip: %d • VFX review: %d sheet (HOLD)" % [coverage.clips,coverage.complete_kits,coverage.vfx_sheets],15)

	var passive_toggle=CheckButton.new()
	passive_toggle.text="Thử nghiệm nội tại P1–P6 (DEV, mặc định tắt)"
	passive_toggle.button_pressed=bool(store.state.get("settings",{}).get("passives_dev",false))
	rows.add_child(passive_toggle)
	passive_toggle.toggled.connect(func(on):change_setting("passives_dev",on))
	var pilot_toggle=CheckButton.new()
	pilot_toggle.text="P2 pilot (12 ninja; cần bật P1)"
	pilot_toggle.button_pressed=bool(store.state.get("settings",{}).get("passive_pilot_dev",false))
	rows.add_child(pilot_toggle)
	pilot_toggle.toggled.connect(func(on):change_setting("passive_pilot_dev",on))
	var mixed_toggle=CheckButton.new()
	mixed_toggle.text="P2 hỗn hợp DEV (mặc định): giữ P1 cho ninja ngoài pilot"
	mixed_toggle.button_pressed=bool(store.state.get("settings",{}).get("passive_mixed_dev",true))
	rows.add_child(mixed_toggle)
	mixed_toggle.toggled.connect(func(on):change_setting("passive_mixed_dev",on))
	var depth_toggle=CheckButton.new()
	depth_toggle.text="Tăng trưởng V5 và hàng đợi tuyệt kỹ DEV"
	depth_toggle.button_pressed=bool(store.state.get("settings",{}).get("depth_v5_dev",true))
	rows.add_child(depth_toggle)
	depth_toggle.toggled.connect(func(on):change_setting("depth_v5_dev",on))

func change_setting(key: String,value: bool) -> void:
	if not store.state.has("settings"):store.state.settings={}
	store.state.settings[key]=value
	apply_settings()
	store.save_now()

func apply_settings() -> void:
	AudioServer.set_bus_mute(0,not bool(store.state.get("settings",{}).get("sound",true)))

func probe_buttons(node: Node,out: Array) -> void:
	if node is Button and node.is_visible_in_tree():
		var r=node.get_global_rect()
		var clip_rect=get_viewport_rect()
		var parent=node.get_parent()
		while parent!=null:
			if parent is ScrollContainer:clip_rect=clip_rect.intersection(parent.get_global_rect())
			parent=parent.get_parent()
		var clipped=r.intersection(clip_rect)
		if clipped.size.x>=12 and clipped.size.y>=12:
			out.append({"text":node.text,"x":clipped.get_center().x,"y":clipped.get_center().y,"w":clipped.size.x,"h":clipped.size.y,"disabled":node.disabled})
	for child in node.get_children():probe_buttons(child,out)

func probe_visible_text(node:Node,out:Array) -> void:
	if node is Label and node.is_visible_in_tree():
		var value=str(node.text).strip_edges()
		if not value.is_empty():out.append(value)
	elif node is Button and node.is_visible_in_tree():
		var value=str(node.text).strip_edges()
		if not value.is_empty():out.append(value)
	elif node is LineEdit and node.is_visible_in_tree() and not node.placeholder_text.is_empty():
		out.append(str(node.placeholder_text))
	for child in node.get_children():probe_visible_text(child,out)

func probe_options(node:Node,out:Array) -> void:
	if node is OptionButton and node.is_visible_in_tree():
		var items=[]
		for i in range(node.item_count):items.append({"text":node.get_item_text(i),"value":str(node.get_item_metadata(i))})
		out.append({"items":items,"selected":node.selected})
	for child in node.get_children():probe_options(child,out)

func publish_ui_probe() -> void:
	var controls=[]
	var visible_text=[]
	var options=[]
	probe_buttons(shell,controls)
	probe_visible_text(shell,visible_text)
	probe_options(shell,options)
	JavaScriptBridge.eval("window.naruUI="+JSON.stringify({"screen":screen_id,"buttons":controls,"visible_text":visible_text,"options":options,"width":get_viewport_rect().size.x,"height":get_viewport_rect().size.y,"owned":store.state.owned.size(),"draws":store.state.draws,"stamina":store.state.stamina,"cleared":store.state.cleared.size(),"paused":paused,"speed":battle_speed,"battle_tempo":BATTLE_TEMPO,"battle_logical_ticks":sim.ticks if sim!=null else 0,"battle_seconds_1x":battle_seconds(sim.ticks*0.05) if sim!=null else 0.0,"art_count":art.textures.size(),"character_overlays":art.character_overlays.keys(),"sasuke_clip_draws":art.character_clip_draws("NIN-002"),"art_draws":art.actor_draws,"static_roster_draws":art.static_roster_draws,"r12_actor_draws":art.r12_actor_draws,"missing_actor_ids":art.missing_actor_ids.keys(),"authored_actor_draws":art.authored_actor_draws,"art_fx":art.effect_draws,"review":review_mode,"formation_id":store.state.formation_id,"formation_slots":store.state.formation_slots,"formation_levels":store.state.formation_levels,"craft_building_filter":craft_building_filter,"craft_visible_recipe_count":craft_visible_recipe_count,"arena_width":sim.map_width if sim!=null else 0,"arena_height":sim.map_height if sim!=null else 0,"battle_field_width":field.size.x if sim!=null and is_instance_valid(field) else 0,"battle_field_height":field.size.y if sim!=null and is_instance_valid(field) else 0,"battle_details":battle_details,"battle_show_skills":battle_show_skills,"battle_skill_rows_visible":battle_cards.filter(func(card):return is_instance_valid(card.skill_row) and card.skill_row.is_visible_in_tree()).size(),"battle_auto_ultimate":sim.auto_player_ultimate if sim!=null else false,"battle_selected_auto":sim.player_ultimate_auto(sim.actor_by_uid(inspected_uid)) if sim!=null and not sim.actor_by_uid(inspected_uid).is_empty() else false,"observation":observation_mode,"detail_dock_visible":is_instance_valid(battle_dock) and battle_dock.is_visible_in_tree(),"mini_hud_visible":is_instance_valid(battle_mini) and battle_mini.is_visible_in_tree()}))

func training_screen(id: String,message: String="") -> void:
	var rows=activity_rows("TU LUYỆN • "+str(reg.ninjas[id].name_vi),message,func():growth_detail(id),"training","Tu luyện ninja","Ninja")
	var p=store.state.owned[id]
	label(rows,"Cấp %d/%d | XP %d" % [int(p.level),(int(p.realm)+1)*20,int(p.xp)],18)
	for resource in ["RES-116","RES-117"]:
		var line=HBoxContainer.new()
		rows.add_child(line)
		label(line,"%s • Có %d" % [reg.resources[resource].name_vi,int(store.state.inventory.get(resource,0))],17)
		for qty in [1,5,10,50,100]:
			var use=button(line,"Dùng "+str(qty),func():training_screen(id,"Đã tu luyện" if store.train_batch(reg,id,resource,qty) else "Thiếu cuộn hoặc đạt trần cảnh"))
			use.disabled=int(store.state.inventory.get(resource,0))<qty or int(p.level)>=(int(p.realm)+1)*20
		var qcap=store.training_scroll_quote(reg,id,resource)
		var until=button(line,"Tối đa "+str(qcap.qty),func():training_screen(id,"Đã tu luyện" if store.train_to_cap(reg,id,resource) else "Đã đạt trần / thiếu cuộn"))
		until.disabled=int(qcap.qty)<=0
		until.tooltip_text="XP nhận: "+str(qcap.xp)+" • Còn thiếu tới trần: "+str(qcap.remaining)
		var price=120 if resource=="RES-116" else 600
		var b=button(line,"Mua 5 • "+str(price*5)+" Ryo",func():training_screen(id,"Đã mua" if store.buy_training_scrolls(resource,5) else "Cần HQ2 / đủ Ryo / chỗ kho"))
		b.disabled=Village.level(store.state,"BLD-001")<2
		var bulk=button(line,"Mua 100",func():training_screen(id,"Đã mua" if store.buy_training_scrolls(resource,100) else "Thiếu Ryo hoặc chỗ kho"))
		bulk.disabled=Village.level(store.state,"BLD-001")<5 or int(store.state.inventory.get("RES-001",0))<price*100
		bulk.tooltip_text=str(price*100)+" Ryo"
	label(rows,"Tu luyện chuyên biệt • tăng chỉ số nền",20)
	for stat in ["strength","vitality","spirit","agility","intellect","potential"]:
		var q=store.training_quote(id,stat)
		var line=HBoxContainer.new()
		rows.add_child(line)
		var l=label(line,"%s +%.2f | %d Ryo + %d %s" % [stat_title(stat),float(p.get("training",{}).get(stat,0)),int(q.ryo),int(q.qty),reg.resources[q.resource].name_vi],16)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button(line,"Mở "+str(reg.buildings[q.building].name_vi),func():building_screen(q.building))
		var b=button(line,"Tu luyện",func():training_screen(id,"Đã tăng" if store.train_stat(reg,id,stat) else "Thiếu công trình / nguyên liệu"))
		b.disabled=Village.level(store.state,q.building)<=0
		var bulk=button(line,"Tối đa 10 lần",func():training_screen(id,"Đã tu luyện" if store.train_stat(reg,id,stat,10) else "Thiếu nguyên liệu"))
		bulk.disabled=b.disabled or not store.has_cost({"RES-001":q.ryo,str(q.resource):q.qty})

func choose_review_art() -> void:
	if OS.has_feature("web"):
		art_callback=JavaScriptBridge.create_callback(_receive_art_web)
		JavaScriptBridge.get_interface("window").naruReviewArtCallback=art_callback
		JavaScriptBridge.eval("(function(){const input=document.createElement('input');input.type='file';input.accept='.json,application/json';input.id='naru-review-file';input.style.position='fixed';input.style.left='-9999px';document.body.appendChild(input);input.onchange=async()=>{const f=input.files[0];if(f && f.size<=16000000){window.naruReviewArtCallback(await f.text());}input.remove();};input.click();})()")
	else:
		var dialog=FileDialog.new()
		dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
		dialog.access=FileDialog.ACCESS_FILESYSTEM
		dialog.add_filter("*.json","Gói mỹ thuật review")
		add_child(dialog)
		dialog.file_selected.connect(func(path):receive_art(FileAccess.get_file_as_string(path));dialog.queue_free())
		dialog.canceled.connect(dialog.queue_free)
		dialog.popup_centered_ratio(0.8)

# Private offline distribution: only the explicit loopback-host sibling file, never remote.
func try_local_art_pack() -> void:
	if not OS.has_feature("web"):return
	auto_art_callback=JavaScriptBridge.create_callback(_receive_local_art)
	JavaScriptBridge.get_interface("window").naruLocalArtCallback=auto_art_callback
	JavaScriptBridge.eval("(async()=>{if(!['localhost','127.0.0.1','[::1]'].includes(location.hostname))return;try{const r=await fetch(new URL('naru-art.json',location.href),{cache:'no-store',credentials:'same-origin',redirect:'error'});if(!r.ok)return;const b=await r.blob();if(b.size<=16000000)window.naruLocalArtCallback(await b.text());}catch(e){}})()")

func _receive_local_art(args: Array) -> void:
	if args.size()!=1:return
	if art.import_text(str(args[0]),false):
		if screen_id=="home":home_screen("Đã nạp mỹ thuật riêng P3")
		print("NARU_LOCAL_ART_LOADED ",art.textures.size())

func _receive_art_web(args: Array) -> void:
	if args.size()==1:receive_art(str(args[0]))

func receive_art(raw: String) -> void:
	var parsed=JSON.parse_string(raw)
	var is_overlay=parsed is Dictionary and parsed.has("character_id")
	var ok=false
	if is_overlay:
		ok=art.import_character_overlay(raw,str(parsed.character_id))
	else:
		ok=art.import_text(raw)
	var notice=art.error
	if ok:
		if is_overlay:
			var saved=art.save_overlay(raw,str(parsed.character_id))
			notice="Đã nạp và lưu sprite cục bộ." if saved else "Đã nạp sprite cho phiên chơi."
		else:
			art.restore_overlays()
			notice="Đã nạp review cục bộ; không tải lên mạng."
	settings_screen(notice)

func start_art_review(static_batch:bool=false) -> void:
	review_mode=true
	battle_stage={"name_vi":"6v6 • Benchmark sprite chi tiết • không thưởng"}
	sim=Combat.new()
	sim.use_product_pacing=true
	sim.registry=reg
	sim.use_depth=true
	sim.use_tactical=true
	sim.use_e3_movement=true
	sim.use_passives=true
	sim.use_contract_v10=true
	sim.load_combat_contracts()
	sim.rng.seed=42
	sim.environment="forest"
	sim.side_formations={0:"FRM-01",1:"FRM-02"}
	sim.side_levels={0:1,1:1}
	sim.configure_terrain()
	var left=["NIN-041","NIN-042","NIN-093","NIN-043","NIN-060","NIN-004"]
	var right=["NIN-001","NIN-016","NIN-002","NIN-003","NIN-070","NIN-068"]
	var level=20
	if art.enabled:
		# Match the prior detailed six-ninja benchmark on the left, not the starter-era chibi roster.
		battle_stage.name_vi="6v6 • R11 sprite chuẩn bên trái • không thưởng"
	if "--combat-video" in OS.get_cmdline_user_args():
		if art.enabled:
			left=["NIN-041","NIN-042","NIN-093","NIN-043","NIN-060","NIN-004"]
			right=["NIN-001","NIN-016","NIN-002","NIN-003","NIN-070","NIN-068"]
		else:
			left=["NIN-055","NIN-041","NIN-042","NIN-043","NIN-007","NIN-004"]
			right=["NIN-070","NIN-060","NIN-093","NIN-021","NIN-008","NIN-022"]
		level=140
		if "--style-benchmark" in OS.get_cmdline_user_args() and art.enabled:
			# Nine higher-detail identities in twelve real actor slots; this is a mirror-match review, not twelve new kits.
			left=["NIN-041","NIN-042","NIN-093","NIN-043","NIN-060","NIN-004"]
			right=["NIN-016","NIN-041","NIN-042","NIN-070","NIN-068","NIN-043"]
			battle_stage.name_vi="Benchmark mỹ thuật • 9 danh tính / 12 ninja"
	if static_batch:
		left=["NIN-007","NIN-009","NIN-010","NIN-014","NIN-024","NIN-025"]
		right=["NIN-061","NIN-062","NIN-066","NIN-067","NIN-069","NIN-083"]
		battle_stage.name_vi="6v6 • Sprite tĩnh tạm thời • không thưởng"
	if art.senki_review:
		var ids=art.d2_clips.keys()
		ids.sort()
		var preferred=["NIN-041","NIN-042","NIN-043","NIN-004","NIN-060","NIN-093","NIN-020","NIN-022","NIN-067","NIN-068","NIN-055","NIN-049"]
		var chosen=[]
		for id in preferred+ids:
			if id in ids and not id in chosen:chosen.append(id)
		if chosen.size()>=12:
			left=chosen.slice(0,6)
			right=chosen.slice(6,12)
		else:
			left=chosen.slice(0,6)
			right=left.duplicate()
		battle_stage.name_vi="R3 • Senki source review • không thưởng"
		level=20
	elif not art.d2_clips.is_empty():
		left=["NIN-041","NIN-004","NIN-060","NIN-061","NIN-020","NIN-022"]
		right=["NIN-001","NIN-002","NIN-003","NIN-016","NIN-070","NIN-068"]
		battle_stage.name_vi="D2 • review animation nguồn • không thưởng"
		level=20
	var review_slots=[0,1,2,6,7,8] if "--style-benchmark" in OS.get_cmdline_user_args() else [0,1,2,3,4,5]
	for i in range(6):
		var id=left[i]
		sim.add_actor(id,0,level,int(reg.ninjas[id].initial_quality),{},review_slots[i],1.0,{"realm":6,"stars":5,"forms":reg.ninjas[id].form_ids,"unlocked_skills":reg.ninjas[id].additional_skill_ids} if level>20 else {})
	for i in range(6):
		var id=right[i]
		sim.add_actor(id,1,level,int(reg.ninjas[id].initial_quality),{},review_slots[i],1.0,{"realm":6,"stars":5,"forms":reg.ninjas[id].form_ids,"unlocked_skills":reg.ninjas[id].additional_skill_ids} if level>20 else {})
	battle_view()

func resource_trade_result(id: String,ok: bool) -> void:
	resource_detail(id)
	label(root,"Đã bán" if ok else "Cần HQ2 và ít nhất 100 tài nguyên",16)

func reward_inbox_screen(message: String="") -> void:
	var rows=activity_rows("THƯỞNG CHỜ NHẬN",message,inventory_screen,"reward_inbox","Thư thưởng","Kho")
	screen_id="inventory"
	if store.state.reward_inbox.is_empty():label(rows,"Không có thưởng chờ.",18)
	for id in store.state.reward_inbox:
		var qty=int(store.state.reward_inbox[id])
		button(rows,"%s ×%d • Nhận phần còn chỗ" % [reg.resources[id].name_vi,qty],func():reward_inbox_screen("Đã nhận" if store.collect_reward_inbox(id) else "Kho đầy"))

func squad_display_name(key:String) -> String:
	if key=="defense":return "Đội phòng thủ"
	return "Đội viễn chinh "+key.trim_prefix("SQUAD-")

func squad_formation_screen(key: String,message: String="") -> void:
	var rows=activity_rows("BỐ TRẬN • "+squad_display_name(key),message,func():squad_detail(key),"squad_formation","Bố trận","Ninja")
	var roster=store.state.home_defense if key=="defense" else store.state.world_squads[key].team
	var config=store.state.get("squad_formations",{}).get(key,{"formation_id":"FRM-01","slots":{}})
	var slots=preload("res://game/formation_service.gd").normalize_slots(roster,config.slots)
	var row=HBoxContainer.new()
	rows.add_child(row)
	var options=OptionButton.new()
	row.add_child(options)
	var ids=reg.formations.keys()
	for id in ids:options.add_item(str(reg.formations[id].name_vi)+" Lv."+str(store.state.formation_levels[id]))
	options.select(ids.find(config.formation_id))
	options.item_selected.connect(func(index):squad_formation_screen(key,"Đã chọn" if store.set_squad_formation(reg,key,ids[index]) else "Đội đang triển khai"))
	var grid=GridContainer.new()
	grid.columns=3
	rows.add_child(grid)
	for i in range(9):
		var id=""
		for ninja in slots:
			if int(slots[ninja])==i:id=ninja;break
		var b=button(grid,("● " if selected_slot==i else "")+str(i+1)+" • "+(str(reg.ninjas[id].name_vi) if id!="" else "Ô trống"),func():selected_slot=i;squad_formation_screen(key))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for id in roster:
		button(rows,"Chọn "+str(reg.ninjas[id].name_vi)+" vào ô "+str(selected_slot+1),func():squad_formation_screen(key,"Đã đổi ô" if store.set_squad_formation(reg,key,config.formation_id,selected_slot,id) else "Đội đang triển khai"))
	label(rows,"Cấp trận pháp dùng chung toàn tài khoản; bố trí từng đội độc lập.",16)

func passive_screen(id: String,message: String="") -> void:
	open_screen("passive")
	var p=store.state.owned[id]
	var svc=preload("res://game/passive_service.gd")
	var layout=ninja_feature_layout(id,"NỘI TẠI","Nội tại phát huy theo điều kiện trận đấu.")
	var content:VBoxContainer=layout.content
	button(content,"Trở về nhẫn thuật",func():skill_screen(id))
	if not message.is_empty():label(content,message,15)
	var rows=scroll_rows(content)
	var pilot_on=store.state.get("settings",{}).get("passive_pilot_dev",false) and store.state.get("settings",{}).get("passives_dev",false)
	var pilot_rows=reg.passive_pilot_rows.get(id,[]) if reg.passive_pilot_ninjas.has(id) else []
	var mixed_on=pilot_on and bool(store.state.get("settings",{}).get("passive_mixed_dev",true))
	var pilot_isolated=pilot_on and pilot_rows.is_empty() and not mixed_on
	for data in (pilot_rows if pilot_on and not pilot_rows.is_empty() else reg.passives_by_ninja.get(id,[])):
		var key=str(data.id)
		var sk=svc.progress(p,key)
		var box=VBoxContainer.new()
		rows.add_child(box)
		var value=svc.potency(data,p,int(p.stars))
		var heading=label(box,"Nội tại %d • %s | Bậc %d • Cấp %d" % [int(data.slot),str(data.name_vi),int(sk.grade),int(sk.level)],18)
		var effect_text="Gia tăng hiệu quả chiến đấu %.1f%%" % (value*100.0)
		match str(data.effect.type):
			"stat_relative_bonus":effect_text="Tăng "+stat_title(str(data.effect.key))+" %.1f%%" % (value*100.0)
			"stat_relative_penalty":effect_text="Làm suy yếu "+stat_title(str(data.effect.key))+" của đối thủ %.1f%%" % (value*100.0)
			"incoming_damage_reduction":effect_text="Giảm sát thương nhận vào %.1f%%" % (value*100.0)
			"received_heal_bonus":effect_text="Tăng hiệu quả hồi phục %.1f%%" % (value*100.0)
			"skill_cp_discount":effect_text="Giảm chakra tiêu hao %.1f%%" % (value*100.0)
			"skill_effect_bonus":effect_text="Tăng sức mạnh nhẫn thuật liên kết %.1f%%" % (value*100.0)
			"form_skill_coefficient_bonus":effect_text="Tăng sức mạnh nhẫn thuật trong hình thái %.1f%%" % (value*100.0)
			"combo_payload_bonus":effect_text="Tăng sức mạnh phối hợp %.1f%%" % (value*100.0)
			"skill_status_duration_bonus":effect_text="Kéo dài hiệu ứng khống chế %.1f%%" % (value*100.0)
			"summon_hp_fraction_bonus":effect_text="Tăng sức chịu đựng của thông linh thú %.1f%%" % (value*100.0)
		label(box,effect_text,15)
		label(box,"Mở tại cảnh %d • Thành thạo %d" % [int(data.unlock.realm),int(sk.mastery)],14)
		if pilot_isolated:
			label(box,"Nội tại này hiện chưa được kích hoạt.",15)
			continue
		if not store.passive_allowed(reg,id,key):
			label(box,"Chưa đạt cảnh giới mở khóa.",15)
			continue
		if reg.passive_ledger[key]!="DEV_CANDIDATE" or reg.synergy_gaps.get(key,"")=="FORM_ZERO_PAYLOAD_REVIEW":
			label(box,"Điều kiện nâng cấp chưa mở.",15)
			continue
		var nav=HBoxContainer.new()
		box.add_child(nav)
		var book=str(data.progression.book)
		var quote=WorldQuotes.skill_batch(int(sk.level),int(sk.grade),int(store.state.inventory.get(book,0)),20,true)
		label(box,"%s: %d • Tiến giai %d %s • %.0f%% • bảo hiểm %d/4" % [reg.resources[book].name_vi,int(store.state.inventory.get(book,0)),WorldQuotes.advance_cost(int(sk.grade),true),reg.resources["RES-130"].name_vi,100*WorldQuotes.grade_chance(int(sk.grade),int(sk.fails)),int(sk.fails)],14)
		var level_button=button(nav,"+1 (%d)" % WorldQuotes.level_cost(int(sk.level),int(sk.grade),true),func():passive_screen(id,"Đã tăng cấp" if store.upgrade_passive(reg,id,key) else "Thiếu sách hoặc đủ cấp"))
		level_button.disabled=int(quote.count)==0
		var bulk=button(nav,"+%d (%d)" % [int(quote.count),int(quote.cost)],func():passive_screen(id,"Đã tăng cấp" if store.upgrade_passive(reg,id,key,20) else "Thiếu sách"))
		bulk.disabled=int(quote.count)<2
		var grade_button=button(nav,"Tiến giai (%d/4)" % int(sk.fails),func():passive_screen(id,store.advance_passive(reg,id,key)))
		grade_button.disabled=int(sk.level)<20 or int(store.state.inventory.get("RES-130",0))<WorldQuotes.advance_cost(int(sk.grade),true)
		for br in data.progression.branches:
			if int(sk.grade)>=int(br.grade) and str(sk.branch).is_empty():
				var branch_id=str(br.id)
				button(nav,str(br.name),func():passive_screen(id,"Đã chọn nhánh" if store.branch_passive(reg,id,key,branch_id) else "Không thể chọn"))
		if not str(sk.branch).is_empty():label(box,"Nhánh: "+str(sk.branch),14)

func scroll_battle_visibility() -> void:
	if is_instance_valid(battle_actions_panel):
		battle_actions_panel.visible=not observation_mode
		battle_actions_panel.custom_minimum_size.y=106 if battle_show_skills else 78
	if is_instance_valid(battle_mini):battle_mini.visible=observation_mode
	if is_instance_valid(battle_dock):battle_dock.visible=battle_details and not observation_mode
	for uid in battle_action_groups:
		var group=battle_action_groups[uid]
		if is_instance_valid(group):group.visible=battle_details and not observation_mode and int(uid)==inspected_uid
	for card in battle_cards:
		var selected=int(card.uid)==inspected_uid
		var card_style=combat_panel(Color("#30291f") if selected else Color("#121d24"),Color("#e8bd73") if selected else Color("#354752"),4)
		card_style.content_margin_top=2
		card_style.content_margin_bottom=2
		card_style.content_margin_left=3
		card_style.content_margin_right=3
		card.panel.add_theme_stylebox_override("panel",card_style)
		card.skill_line.hide()
		card.skill_row.visible=battle_show_skills and not observation_mode
		card.mini.self_modulate=Color("#f4cc82") if selected else Color.WHITE
	refresh_battle_toggles()
	update_battle_inspector()

func select_battle_actor(uid: int) -> void:
	inspected_uid=uid
	observation_mode=false
	battle_details=true
	hud_clock=1.0
	scroll_battle_visibility()

func inspect_battle_input(event: InputEvent) -> void:
	if sim==null:return
	var point=Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:point=event.position
	elif event is InputEventScreenTouch and event.pressed:point=event.position
	else:return
	var best={}
	var distance=55.0
	for a in sim.actors:
		if a.hp<=0:continue
		var d=point.distance_to(iso(a.pos)-Vector2(0,40*arena_scale()))
		if d<distance:best=a;distance=d
	if not best.is_empty():
		select_battle_actor(int(best.uid))

func update_battle_inspector() -> void:
	if not is_instance_valid(battle_inspector) or not battle_details or observation_mode or inspected_uid==0 or sim==null:return
	var a=sim.actor_by_uid(inspected_uid)
	if a.is_empty():return
	if is_instance_valid(battle_actor_auto_toggle):
		battle_actor_auto_toggle.visible=int(a.side)==0 and not a.get("summon",false)
		battle_actor_auto_toggle.disabled=a.hp<=0
		battle_actor_auto_toggle.text="Tuyệt kỹ ninja: Tự động" if sim.player_ultimate_auto(a) else "Tuyệt kỹ ninja: Thủ công"
	var labels=[]
	for id in a.skills:
		var s=sim.effective_skill(a,id)
		if str(s.kind)=="basic":
			labels.append(sim.skill_name(id)+"  •  Tự động")
			continue
		var cd=float(a.cooldowns.get(id,0))
		labels.append(sim.skill_name(id)+"  •  "+("CD %.1fs" % battle_seconds(cd) if cd>0 else "%.1f CP" % float(s.chakra))+" • "+str(s.get("preparation_label","Thi triển"))+" %.2fs"%float(s.cast_s))
	var states=[]
	for st in a.statuses.values():states.append(str(reg.status_catalog.get(str(st.id),{}).get("name_vi","Hiệu ứng"))+" %.1fs" % battle_seconds(float(st.remaining)))
	for key in a.get("passive_mods",{}):
		var value=float(a.passive_mods[key])
		if absf(value)>0.00001:states.append(stat_title(str(key))+" %+.1f%%" % (value*100.0))
	if not a.active_form.is_empty():
		states.append(str(reg.forms.get(str(a.active_form.id),{}).get("name_vi","Hình thái"))+" %.1fs" % battle_seconds(float(a.active_form.remaining)))
		for stat in reg.p2_forms.get(a.active_form.id,{}).get("effect",{}).get("stat",{}):
			states.append(stat_title(str(stat))+" ×%.2f" % sim.form_multiplier(a,stat))
	if sim.ultimate_requests.has(a.uid):states.append("Chờ tuyệt kỹ: "+sim.skill_name(str(sim.ultimate_requests[a.uid])))
	var head=str(reg.ninjas.get(a.id,{}).get("name_vi","Thông linh thú"))+" • "+str(reg.ninjas.get(a.id,{}).get("role_hint","Triệu hồi"))
	battle_selected_portrait.texture=art.texture("portraits/"+str(a.id)+".png")
	battle_selected_portrait.visible=battle_selected_portrait.texture!=null
	battle_inspector.text=head+"\nHP %d/%d\nCP %.1f/%.1f" % [int(a.hp),int(a.max_hp),a.chakra,a.max_chakra]
	battle_skill_info.text="\n".join(labels)
	battle_state_info.text="Không có hiệu ứng" if states.is_empty() else "\n".join(states)
	battle_inspector.tooltip_text=battle_inspector.text
func fortification_screen(message:String="") -> void:
	open_screen("world_intelligence")
	var q=Activities.defense_quote(store.state)
	label(root,"PHÒNG THỦ LÀNG • CÔNG SỰ "+str(q.level)+"/5",26)
	label(root,"Công sự giảm thiệt hại khi phòng thủ thất bại; không tăng sức mạnh ninja. "+message,16)
	label(root,"Mất tài nguyên khi thua: %.1f%% • Hệ số tình trạng công trình còn lại: %.0f%%" % [100*float(q.loss_rate),100*float(q.condition_factor)],20)
	label(root,"Bảo hộ sau tập kích: "+str(store.state.raid_protection)+" giây",17)
	var costs=[]
	for id in q.cost:costs.append(str(reg.resources[id].name_vi)+" "+str(q.cost[id]))
	var upgrade=button(root,"Gia cố: "+", ".join(PackedStringArray(costs)),func():fortification_screen("Đã nâng cấp" if store.fortify_home() else "Chưa đủ điều kiện"))
	upgrade.disabled=not q.ready
	upgrade.tooltip_text=str(q.reason)
	button(root,"Tháp canh",func():building_screen("BLD-030"))
	button(root,"Bố trí đội phòng thủ",squad_menu)
	var rows=scroll_rows(root)
	label(rows,"Lịch sử nhẫn giới",20)
	for item in store.state.world_log:label(rows,str(item),16)
	button(root,"Nhẫn giới",world_screen)

func world_intelligence_screen() -> void:
	open_screen("world_intelligence")
	label(root,"TÌNH BÁO NHẪN GIỚI",26)
	label(root,"Tổng hợp các lãnh địa đã khám phá, thế lực kiểm soát và nguồn tài nguyên. Không lộ vùng chưa khám phá.",16)
	var rows=scroll_rows(root)
	var counts={}
	for id in reg.territories:
		var t=store.state.territory_states[id]
		if not t.discovered:continue
		var owner="Trung lập" if t.owner==null else str(t.owner)
		counts[owner]=int(counts.get(owner,0))+1
	for faction in reg.factions:
		var info=reg.factions[faction]
		var relation=World.relation(store.state,"FAC-009",faction) if faction!="FAC-009" else {}
		var count=int(counts.get(faction,0))
		if faction!="FAC-009" and count==0:continue
		var line=HBoxContainer.new()
		rows.add_child(line)
		var desc=label(line,str(info.name_vi)+" • "+str(count)+" vùng đã biết"+(" • "+relation_label(str(relation.get("state","neutral"))) if faction!="FAC-009" else ""),17)
		desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		if faction!="FAC-009":button(line,"Ngoại giao / thương mại",func():faction_screen(faction))
	label(rows,"Trung lập đã biết: "+str(counts.get("Trung lập",0)),17)
	for id in reg.territories:
		var t=store.state.territory_states[id]
		if not t.discovered:continue
		var materials=[]
		for resource in reg.territories[id].resources:materials.append(str(reg.resources[resource.resource_id].name_vi))
		var line=HBoxContainer.new()
		rows.add_child(line)
		var desc=label(line,str(reg.territories[id].name_vi)+" • "+", ".join(PackedStringArray(materials)),16)
		desc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		desc.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		desc.tooltip_text=desc.text
		button(line,"Bản đồ",func():selected_territory=id;world_screen())
	button(root,"Nhẫn giới",world_screen)

func frontier_screen() -> void:
	var rows=activity_rows("BIÊN GIỚI NHẪN GIỚI","Lãnh địa giáp vùng sở hữu, có đường đi hiện tại.",func():world_screen(),"frontier","Biên giới","Nhẫn giới")
	for entry in World.frontier(reg,store.state,store.state.world_location):
		var id=str(entry.id)
		var owner="Trung lập" if entry.owner==null else str(reg.factions[entry.owner].name_vi)
		var materials=[]
		for item in reg.territories[id].resources:materials.append(str(reg.resources[item.resource_id].name_vi))
		button(rows,"%s • %s • %ds • %s" % [reg.territories[id].name_vi,owner,int(entry.seconds),", ".join(PackedStringArray(materials))],func():selected_territory=id;world_screen())

func gear_material_screen(id: String,message:String="") -> void:
	gear_material_selected_id=id
	var def=reg.gear_templates[id]
	var rows=activity_rows("NGUYÊN LIỆU • "+str(def.name_vi),"Chuỗi tham khảo theo công thức; chỉ đặt mẻ khi bấm. "+message,gear_craft_screen,"gear_material","Xưởng rèn","Kho")
	button(rows,"Mở "+str(reg.buildings[def.craft.building_id].name_vi),func():building_screen(def.craft.building_id))
	var needs={}
	for item in def.craft.inputs:
		var resource=str(item.resource_id)
		needs[resource]=int(needs.get(resource,0))+int(item.qty)
		label(rows,"%s • %d/%d" % [reg.resources[resource].name_vi,int(store.state.inventory.get(resource,0)),int(item.qty)],17)
	var plan=ResourceGuide.plan(reg,needs,store.state.inventory)
	label(rows,"Kế hoạch nguyên liệu • "+str(plan.orders.size())+" công thức cần thực hiện",18)
	for recipe_id in plan.orders:
		var recipe=reg.recipes[recipe_id]
		var line=HBoxContainer.new()
		rows.add_child(line)
		var detail=label(line,str(reg.resources[recipe.output.resource_id].name_vi)+" • "+str(plan.orders[recipe_id])+" mẻ",16)
		detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var quote=Village.recipe_quote(store.state,recipe)
		var qty=mini(20,mini(int(plan.orders[recipe_id]),int(quote.affordable)))
		var queue=button(line,"Đặt "+str(qty)+" mẻ",func():
			var placed=store.production(reg,str(recipe.building_id),recipe_id,false,qty)
			gear_material_screen(id,"Đã đặt "+str(qty)+" mẻ" if placed else "Không thể đặt, hãy kiểm tra xưởng và kho"))
		queue.disabled=not quote.ready or qty<1
		queue.tooltip_text=str(quote.reason)
		button(line,"Mở xưởng",func():building_screen(str(recipe.building_id)))
	for key in plan.raw:button(rows,"Nguồn còn thiếu: "+str(reg.resources[key].name_vi)+" ×"+str(plan.raw[key]),func():resource_detail(key))
