class_name TouchStick
extends Control
## Independent finger tracking: movement never steals the aiming finger.
signal changed(direction: Vector2, engaged: bool)
signal tapped
@export var aim_stick := false
var finger := -1
var vector := Vector2.ZERO
var knob := Vector2.ZERO
var origin := Vector2.ZERO
var tint := Color("81e5d0")
var control_opacity := 0.85
var radius := 78.0
var mouse_down := false
var press_ms := 0
var max_travel := 0.0
var disc:Texture2D

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	disc=load("res://assets/action-disc.svg")
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	origin=size*0.5
	knob=origin

func local_point(point:Vector2)->Vector2:
	return get_global_transform_with_canvas().affine_inverse()*point

func _input(event:InputEvent)->void:
	if not is_visible_in_tree() or (event is InputEventMouse and event.device==-1):
		return
	if event is InputEventScreenTouch:
		var point:=local_point(event.position)
		if event.pressed and finger==-1 and Rect2(Vector2.ZERO,size).has_point(point):
			finger=event.index
			press_ms=Time.get_ticks_msec()
			max_travel=0.0
			var inset:=Vector2(radius+14,radius+22)
			origin=point.clamp(inset,size-inset)
			update_vector(point)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index==finger:
			release()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index==finger:
		update_vector(local_point(event.position))
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		# Desktop preview of the touch controls; touch events remain independent.
		if event.pressed and finger==-1 and Rect2(Vector2.ZERO,size).has_point(local_point(event.position)):
			mouse_down=true
			press_ms=Time.get_ticks_msec()
			max_travel=0.0
			update_vector(local_point(event.position))
		elif not event.pressed and mouse_down:
			mouse_down=false
			release()
	elif event is InputEventMouseMotion and mouse_down:
		update_vector(local_point(event.position))

func update_vector(point:Vector2)->void:
	var offset:Vector2=(point-origin).limit_length(radius)
	max_travel=maxf(max_travel,offset.length())
	knob=origin+offset
	vector=offset/radius
	if vector.length()<0.13:
		vector=Vector2.ZERO
	changed.emit(vector,vector.length()>0.13)
	queue_redraw()

func release()->void:
	var quick_tap:bool=aim_stick and Time.get_ticks_msec()-press_ms<280 and max_travel<radius*0.2
	finger=-1
	vector=Vector2.ZERO
	origin=size*0.5
	knob=origin
	changed.emit(vector,false)
	if quick_tap:
		tapped.emit()
	queue_redraw()

func _draw()->void:
	var active:bool=finger>=0 or mouse_down
	var opacity:=control_opacity*(1.0 if active else 0.65)
	if disc!=null:draw_texture_rect(disc,Rect2(origin-Vector2.ONE*(radius+12),Vector2.ONE*(radius+12)*2),false,Color(1,1,1,opacity*0.65))
	draw_circle(origin,radius,Color(tint,0.055*opacity))
	draw_arc(origin,radius,0,TAU,96,Color(tint,0.4*opacity),2)
	draw_arc(origin,radius-9,0,TAU,96,Color(tint,0.1*opacity),1)
	for i in range(4):
		var dir:=Vector2.from_angle(i*PI/2)
		draw_line(origin+dir*(radius-2),origin+dir*(radius+6),Color(tint,0.8*opacity),3)
	if aim_stick and active:
		var a:=vector.angle()
		draw_arc(origin,radius+8,a-0.45,a+0.45,16,Color(tint,opacity),4)
	draw_circle(knob+Vector2(0,4),31,Color("030c12",0.45*opacity))
	draw_circle(knob,30,Color("233f4b",0.8*opacity))
	draw_arc(knob,29,0,TAU,96,Color(tint,0.7*opacity),2)
	if aim_stick:
		draw_arc(knob,10,0,TAU,64,Color(tint,0.95*opacity),2)
		draw_line(knob-Vector2(15,0),knob+Vector2(15,0),Color(tint,opacity),1)
		draw_line(knob-Vector2(0,15),knob+Vector2(0,15),Color(tint,opacity),1)
	else:
		for dir in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			draw_line(knob+dir*9,knob+dir*17,Color(tint,opacity),2)
	var font:Font=ThemeDB.fallback_font
	var line:="AIM & FIRE" if aim_stick else "MOVE"
	draw_string(font,origin+Vector2(-32 if aim_stick else -18,radius+20),line,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color(tint,opacity))
