class_name TouchAction
extends Control
signal activated
var title:=""
var glyph:=""
var cooldown:=0.0
var tint:=Color("c8ded6")
var pressed:=false
var finger:=-1
var disabled_action:=false
var opacity:=0.95
var disc:Texture2D
var max_cooldown:=5.0

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	disc=load("res://assets/action-disc.svg")
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR

func _input(event:InputEvent)->void:
	if not is_visible_in_tree() or disabled_action or (event is InputEventMouse and event.device==-1):
		return
	if event is InputEventScreenTouch:
		var point:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if event.pressed and point.distance_to(size*0.5)<size.x*0.5:
			finger=event.index
			pressed=true
			activated.emit()
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index==finger:
			finger=-1
			pressed=false
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var point:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if event.pressed and point.distance_to(size*0.5)<size.x*0.5:
			pressed=true
			activated.emit()
			get_viewport().set_input_as_handled()
		elif not event.pressed:
			pressed=false
	queue_redraw()

func _draw()->void:
	var center:=size*0.5
	var radius:float=size.x*0.5-4
	var alpha:float=opacity*(0.42 if disabled_action else 1.0)
	if disc!=null:draw_texture_rect(disc,Rect2(Vector2.ZERO,size),false,Color(1.2 if pressed else 1.0,1.2 if pressed else 1.0,1.15 if pressed else 1.0,alpha))
	var color:=Color(tint,alpha)
	var icon:=center-Vector2(0,6)
	if cooldown>0:
		draw_circle(center,radius-5,Color(0.02,0.05,0.08,0.65),true,-1,true)
		draw_arc(center,radius-2,-PI/2,-PI/2+TAU*minf(1,cooldown/max_cooldown),96,color,3,true)
		var line:String="%.1f"%cooldown
		var font:Font=ThemeDB.fallback_font
		draw_string(font,icon+Vector2(-font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x/2,7),line,HORIZONTAL_ALIGNMENT_LEFT,-1,20,color)
	else:
		match title:
			"STRIKE":
				draw_line(icon+Vector2(-11,11),icon+Vector2(12,-13),color,5,true)
				draw_line(icon+Vector2(-13,1),icon+Vector2(-1,13),color,3,true)
			"DODGE":
				for x in [-7,7]:draw_polyline(PackedVector2Array([icon+Vector2(x-6,-10),icon+Vector2(x+3,0),icon+Vector2(x-6,10)]),color,3,true)
			"TONIC","MEND":
				draw_line(icon-Vector2(12,0),icon+Vector2(12,0),color,4,true);draw_line(icon-Vector2(0,12),icon+Vector2(0,12),color,4,true)
			"REST":
				for y in [-6,5]:
					var points:=PackedVector2Array()
					for x in range(-12,13):points.append(icon+Vector2(x,sin(x*0.23)*3+y))
					draw_polyline(points,color,2,true)
			"INTERACT":draw_polyline(PackedVector2Array([icon+Vector2(0,-13),icon+Vector2(11,0),icon+Vector2(0,13),icon+Vector2(-11,0),icon+Vector2(0,-13)]),color,2.5,true)
			_:
				var points:=PackedVector2Array()
				for i in range(8):points.append(icon+Vector2.from_angle(i*PI/4-PI/2)*(15 if i%2==0 else 5))
				draw_colored_polygon(points,color)
	var font:Font=ThemeDB.fallback_font
	var font_size:int=11 if title.length()>6 else 12
	var width:float=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	draw_string(font,center+Vector2(-width/2,radius*0.66),title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)
