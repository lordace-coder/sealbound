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
var opacity:=0.85

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _input(event:InputEvent)->void:
	if not is_visible_in_tree() or disabled_action:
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
	var radius:=size.x*0.5-3
	draw_circle(center+Vector2(0,4),radius+2,Color(0.01,0.025,0.04,0.6*opacity))
	draw_circle(center,radius,Color("24434d" if pressed else "112a36",opacity))
	draw_arc(center,radius,0,TAU,48,Color(tint,0.75*opacity),2)
	draw_arc(center,radius-5,0,TAU,48,Color(tint,0.12*opacity),1)
	var font:Font=ThemeDB.fallback_font
	var text:=glyph if cooldown<=0 else "%.1f" % cooldown
	var width:=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
	draw_string(font,center+Vector2(-width/2,8),text,HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color(tint,opacity))
	var title_width:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
	draw_string(font,center+Vector2(-title_width/2,radius+15),title,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color(tint,opacity))
