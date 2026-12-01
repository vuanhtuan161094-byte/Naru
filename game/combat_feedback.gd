extends RefCounted
# Renderer-only: never changes damage, RNG, actors or events.
static func element_color(element:String)->Color:
	match element:
		"fire","lava","explosion","boil":return Color("#ff9763")
		"water","ice":return Color("#78d9ff")
		"lightning":return Color("#f7df75")
		"wind":return Color("#a5efd5")
		"earth","dust","magnet":return Color("#e0bb8c")
		"wood":return Color("#96df8b")
		"yin","gravity","space","poison":return Color("#d4b1fa")
		"yang","sage","bone":return Color("#fff0bd")
		_:return Color("#f4eee2")

static func grouped_number(value:float)->String:
	var digits=str(roundi(absf(value)))
	var result=""
	for i in range(digits.length()):
		if i>0 and (digits.length()-i)%3==0:result+="."
		result+=digits.substr(i,1)
	return result

static func entries(events:Array,tick:int,project:Callable)->Array:
	var groups:Dictionary={}
	for event in events:
		var age=float(tick-int(event.tick))*0.05
		if age<0 or age>=0.95 or bool(event.get("silent_feedback",false)):continue
		var kind=str(event.kind)
		if not kind in ["damage","heal","lifesteal","miss","evasion","resist","seal_resist","immune","block","shield_absorb","chakra_absorb","interrupt","cleanse","unseal"]:continue
		var critical=kind=="damage" and bool(event.get("critical",false))
		var element=str(event.get("element","neutral"))
		var amount=float(event.amount)
		var pos=Vector2(event.pos)
		var uid=int(event.get("target_uid",0))
		var target_key=str(uid) if uid>0 else "%d:%d"%[roundi(pos.x*2),roundi(pos.y*2)]
		var window_ticks=15 if kind in ["lifesteal","chakra_absorb"] else 8 if kind in ["block","shield_absorb","resist","seal_resist"] or bool(event.get("dot",false)) else 5
		var key="%s|%s|%s|%s|%d"%[target_key,kind,element,str(critical),floori(float(event.tick)/float(window_ticks))]
		var priority=7 if critical else 6 if kind=="damage" and not bool(event.get("dot",false)) else 5 if kind=="heal" else 4 if kind in ["immune","evasion","interrupt","miss"] else 3 if kind in ["resist","seal_resist","shield_absorb","block"] else 2 if kind=="damage" else 1
		if not groups.has(key):
			groups[key]={"kind":kind,"critical":critical,"element":element,"dot":bool(event.get("dot",false)),"amount":0.0,"age":age,"at":project.call(pos),"priority":priority,"uid":uid,"target_key":target_key}
		var row:Dictionary=groups[key]
		row.amount+=amount
		if age<row.age:row.age=age;row.at=project.call(pos)
	var rows:Array=groups.values()
	rows.sort_custom(func(x,y):
		if int(x.priority)!=int(y.priority):return int(x.priority)>int(y.priority)
		if not is_equal_approx(float(x.age),float(y.age)):return float(x.age)<float(y.age)
		return float(x.amount)>float(y.amount))
	return rows

static func draw(field:Control,sim,project:Callable,body_obstacles:Array[Dictionary],bar_obstacles:Array[Rect2])->void:
	var font=ThemeDB.fallback_font
	var occupied:Array[Rect2]=bar_obstacles.duplicate()
	var body_by_uid:Dictionary={}
	for obstacle in body_obstacles:body_by_uid[int(obstacle.uid)]=Rect2(obstacle.rect)
	var drawn=0
	var secondary_count=0
	var status_count=0
	var shown_targets:Dictionary={}
	for row in entries(sim.art_events,int(sim.ticks),project):
		if drawn>=5:break
		if int(row.priority)<=2 and secondary_count>=1:continue
		if int(row.priority) in [3,4] and status_count>=2:continue
		if int(shown_targets.get(row.target_key,0))>=2:continue
		var kind=str(row.kind)
		var n=grouped_number(float(row.amount))
		var message=""
		var color=element_color(str(row.element))
		var size_value=20
		match kind:
			"damage":
				message=("BẠO " if row.critical else "")+"-"+n
				size_value=27 if row.critical else 18 if row.dot else 22
			"heal":message="+"+n;color=Color("#83f29b")
			"lifesteal":message="+"+n+" HP";color=Color("#a8ed94");size_value=16
			"miss":message="HỤT";color=Color("#d3dce6")
			"evasion":message="NÉ";color=Color("#b2e4ff")
			"immune":message="MIỄN";color=Color("#fff2ab")
			"resist","seal_resist":message="KHÁNG";color=Color("#d4b8ff")
			"block":message="ĐỠ "+n;color=Color("#e1c9a0")
			"shield_absorb":message="KHIÊN "+n;color=Color("#8bdce9")
			"chakra_absorb":message="-"+n+" CP";color=Color("#88c5ff");size_value=17
			"interrupt":message="NGẮT";color=Color("#ffbb91")
			"cleanse","unseal":message="GIẢI";color=Color("#b8f4df")
		if message.is_empty():continue
		var width=font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value).x
		var at=Vector2(row.at)
		var body:Rect2=body_by_uid.get(int(row.uid),Rect2(at-Vector2(22,72),Vector2(44,76)))
		var origin=Vector2(body.get_center().x,body.position.y-15.0-24.0*float(row.age))
		var chosen=Vector2.ZERO
		var found=false
		# Above head first; then clear side lanes. Never draw a number on a sprite or vital bar.
		var side_step=maxf(44.0,body.size.x*0.5+width*0.5+8.0)
		for offset in [Vector2.ZERO,Vector2(0,-28),Vector2(-side_step,0),Vector2(side_step,0),Vector2(-side_step,-28),Vector2(side_step,-28),Vector2(0,-56),Vector2(-side_step,34),Vector2(side_step,34),Vector2(-side_step*1.5,-15),Vector2(side_step*1.5,-15)]:
			var center=origin+offset
			var pos=Vector2(clampf(center.x-width*0.5,5,maxf(5,field.size.x-width-5)),clampf(center.y,float(size_value)+4,maxf(float(size_value)+4,field.size.y-7)))
			var rect=Rect2(pos-Vector2(4,size_value+2),Vector2(width+8,size_value+9))
			if occupied.any(func(other):return other.intersects(rect)):continue
			if body_obstacles.any(func(other):return Rect2(other.rect).intersects(rect)):continue
			occupied.append(rect)
			chosen=pos
			found=true
			break
		if not found:continue
		drawn+=1
		shown_targets[row.target_key]=int(shown_targets.get(row.target_key,0))+1
		if int(row.priority)<=2:secondary_count+=1
		if int(row.priority) in [3,4]:status_count+=1
		var alpha=1.0-clampf((float(row.age)-0.60)/0.35,0.0,1.0)
		color.a=alpha
		if bool(row.critical):
			field.draw_string_outline(font,chosen,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,6,Color(0.36,0.15,0.05,alpha))
		field.draw_string_outline(font,chosen,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,3,Color(0.035,0.045,0.065,alpha))
		field.draw_string(font,chosen,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,color)
