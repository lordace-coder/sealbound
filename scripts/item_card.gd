class_name ItemCard
extends Button
var item:Dictionary={}
var selected:=false
var empty:=false
var tint:=Color("69dfc2")

func _ready()->void:
	custom_minimum_size=Vector2(76,76)
	add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	add_theme_stylebox_override("hover",StyleBoxEmpty.new())
	add_theme_stylebox_override("pressed",StyleBoxEmpty.new())

func _draw()->void:
	var box:=Rect2(Vector2(2,2),size-Vector2(4,4))
	var color:Color=Color("b699e5") if item.get("rarity","")=="rare" else tint
	draw_style_box(panel(Color("203e47") if selected else Color("142832"),color if selected else Color("35505a")),box)
	if empty:
		draw_circle(size*0.5,2,Color("35505a"))
		return
	var center:=Vector2(size.x/2,30)
	var kind:String=item.get("slot","")
	if kind=="":kind=item.get("id","")
	match kind:
		"weapon":
			draw_line(center+Vector2(-12,13),center+Vector2(11,-14),color,5,true)
			draw_line(center+Vector2(-12,2),center+Vector2(0,13),Color("d5b777"),3,true)
		"armor":
			draw_colored_polygon(PackedVector2Array([center+Vector2(-10,-15),center+Vector2(-18,-3),center+Vector2(-10,0),center+Vector2(-10,17),center+Vector2(10,17),center+Vector2(10,0),center+Vector2(18,-3),center+Vector2(10,-15),center+Vector2(5,-10),center+Vector2(-5,-10)]),Color(color,0.65))
		"charm":
			draw_colored_polygon(PackedVector2Array([center+Vector2(0,-17),center+Vector2(12,0),center+Vector2(0,17),center+Vector2(-12,0)]),color)
		"food":
			draw_circle(center,14,Color("bd9b63"));draw_line(center+Vector2(-9,5),center+Vector2(7,-7),Color("675137"),3)
		"resurrection":
			draw_arc(center,14,0,TAU,24,color,2);draw_line(center+Vector2(-7,0),center+Vector2(7,0),color,3);draw_line(center+Vector2(0,-7),center+Vector2(0,7),color,3)
		_:
			draw_rect(Rect2(center+Vector2(-6,-17),Vector2(12,7)),color)
			draw_circle(center+Vector2(0,5),12,Color("de8270"))
	var font:Font=ThemeDB.fallback_font
	var title:String=item.get("short",item.get("name","ITEM")).left(10)
	draw_string(font,Vector2(7,size.y-9),title,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("dbe6e3"))
	if item.has("count"):
		draw_string(font,Vector2(size.x-28,18),str(int(item.count)),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("d5b777"))
	if is_hovered():draw_rect(box,Color(color,0.5),false,2)

func panel(fill:Color,border:Color)->StyleBoxFlat:
	var result:=StyleBoxFlat.new()
	result.bg_color=fill;result.border_color=border;result.set_border_width_all(1);result.set_corner_radius_all(5)
	return result
