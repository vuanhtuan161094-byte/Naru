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
		var key="%s|%s|%s|%s|%d"%[target_key,kind,element,str(critical),floori(float(event.tick)/5.0)]
		var priority=5 if critical or kind in ["immune","evasion","resist","seal_resist","interrupt"] else 4 if kind in ["heal","lifesteal","block","shield_absorb","miss"] else 3 if kind=="damage" and not bool(event.get("dot",false)) else 2
		if not groups.has(key):
			groups[key]={"kind":kind,"critical":critical,"element":element,"dot":bool(event.get("dot",false)),"amount":0.0,"age":age,"at":project.call(pos),"priority":priority}
		var row:Dictionary=groups[key]
		row.amount+=amount
		if age<row.age:row.age=age;row.at=project.call(pos)
	var rows:Array=groups.values()
	rows.sort_custom(func(x,y):
		if int(x.priority)!=int(y.priority):return int(x.priority)>int(y.priority)
		if not is_equal_approx(float(x.age),float(y.age)):return float(x.age)<float(y.age)
		return float(x.amount)>float(y.amount))
	return rows

static func draw(field:Control,sim,project:Callable)->void:
	var font=ThemeDB.fallback_font
	var occupied:Array[Rect2]=[]
	for row in entries(sim.art_events,int(sim.ticks),project):
		if occupied.size()>=5:break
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
			"lifesteal":message="HÚT +"+n;color=Color("#a8ed94")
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
		var origin=Vector2(row.at)-Vector2(0,68+22*float(row.age))
		var chosen=Vector2.ZERO
		var found=false
		for offset in [Vector2.ZERO,Vector2(0,-27),Vector2(0,27),Vector2(-42,-13),Vector2(42,-13),Vector2(0,-54)]:
			var center=origin+offset
			var pos=Vector2(clampf(center.x-width*0.5,5,maxf(5,field.size.x-width-5)),clampf(center.y,float(size_value)+4,maxf(float(size_value)+4,field.size.y-7)))
			var rect=Rect2(pos-Vector2(4,size_value+2),Vector2(width+8,size_value+9))
			if occupied.any(func(other):return other.intersects(rect)):continue
			occupied.append(rect)
			chosen=pos
			found=true
			break
		if not found:continue
		var alpha=1.0-clampf((float(row.age)-0.60)/0.35,0.0,1.0)
		color.a=alpha
		if bool(row.critical):
			field.draw_string_outline(font,chosen,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,6,Color(0.36,0.15,0.05,alpha))
		field.draw_string_outline(font,chosen,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,3,Color(0.035,0.045,0.065,alpha))
		field.draw_string(font,chosen,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,color)
