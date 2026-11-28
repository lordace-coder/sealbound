class_name LaunchScreen
extends Control
signal finished
var art:Texture2D
var title_font:Font
var elapsed:=0.0
var duration:=1.8
var reduced_motion:=false
var active:=false

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	art=load("res://assets/launch-art.png") if ResourceLoader.exists("res://assets/launch-art.png") else load("res://assets/hollow-choir.png")
	title_font=load("res://assets/fonts/Title.ttf") if ResourceLoader.exists("res://assets/fonts/Title.ttf") else ThemeDB.fallback_font

func start(reduce_motion:bool=false)->void:
	reduced_motion=reduce_motion;duration=1.1 if reduce_motion else 1.8;elapsed=0.0;active=true

func _process(dt:float)->void:
	if not active:return
	elapsed+=dt
	if elapsed>=duration:finish();return
	modulate.a=minf(1.0,(duration-elapsed)/0.22)
	queue_redraw()

func finish()->void:
	if not active:return
	active=false;finished.emit();queue_free()

func _input(event:InputEvent)->void:
	if not active or elapsed<0.15:return
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed):
		get_viewport().set_input_as_handled();finish()

func _draw()->void:
	if art==null:return
	var view:Vector2=get_viewport_rect().size
	var safe:Rect2=MobileLayout.measure(view,MobileLayout.device_insets(view)).safe
	var zoom:float=1.0 if reduced_motion else 1.0+elapsed*0.012
	var factor:float=maxf(view.x/art.get_width(),view.y/art.get_height())*zoom
	var texture_size:Vector2=art.get_size()*factor
	draw_texture_rect(art,Rect2((view-texture_size)*0.5,texture_size),false)
	# Soft navy veil preserves title readability on tablet and ultrawide crops.
	draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(view.x*0.72,0),Vector2(view.x*0.72,view.y),Vector2(0,view.y)]),PackedColorArray([Color(0.018,0.05,0.08,0.92),Color(0.018,0.05,0.08,0),Color(0.018,0.05,0.08,0),Color(0.018,0.05,0.08,0.92)]))
	var scale_value:float=clampf(safe.size.y/720.0,0.7,1.4)
	var anchor:=Vector2(safe.position.x+safe.size.x*0.065,safe.get_center().y)
	var body:Font=ThemeDB.fallback_font
	var gold:=Color("e2c58b")
	var glow:float=1.0 if reduced_motion else minf(1.0,elapsed*3.5)
	var sigil:Vector2=anchor+Vector2(72,-124)*scale_value
	draw_circle(sigil,47*scale_value,Color(0.03,0.1,0.14,0.5),true,-1,true)
	draw_arc(sigil,45*scale_value,0,TAU,96,Color(gold,glow*0.75),1.5,true)
	draw_arc(sigil,54*scale_value,0 if reduced_motion else elapsed*0.3,PI+(0 if reduced_motion else elapsed*0.3),64,Color("70d7bd"),2,true)
	var bell:=PackedVector2Array([sigil+Vector2(-17,14)*scale_value,sigil+Vector2(-11,3)*scale_value,sigil+Vector2(-11,-14)*scale_value,sigil+Vector2(0,-23)*scale_value,sigil+Vector2(11,-14)*scale_value,sigil+Vector2(11,3)*scale_value,sigil+Vector2(17,14)*scale_value])
	draw_colored_polygon(bell,Color(gold,glow))
	draw_line(sigil+Vector2(2,-16)*scale_value,sigil+Vector2(-3,11)*scale_value,Color("102733"),3,true)
	draw_circle(sigil+Vector2(0,23)*scale_value,4*scale_value,Color("72e3c2"),true,-1,true)
	var title_size:int=int(58*scale_value)
	var max_width:float=safe.size.x*0.57
	while title_font.get_string_size("SEALBOUND",HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>max_width:title_size-=1
	draw_string(title_font,anchor+Vector2(0,5),"SEALBOUND",HORIZONTAL_ALIGNMENT_LEFT,-1,title_size,Color(0,0,0,0.55))
	draw_string(title_font,anchor,"SEALBOUND",HORIZONTAL_ALIGNMENT_LEFT,-1,title_size,Color(gold,glow))
	draw_line(anchor+Vector2(0,22)*scale_value,anchor+Vector2(minf(345,max_width/scale_value),22)*scale_value,Color(gold,0.65),1,true)
	draw_string(body,anchor+Vector2(3,55)*scale_value,"T H E   H O L L O W   C H O I R",HORIZONTAL_ALIGNMENT_LEFT,-1,int(17*scale_value),Color("b2d1c9"))
	draw_string(body,anchor+Vector2(3,105)*scale_value,"Four voices. Three seals. One way out.",HORIZONTAL_ALIGNMENT_LEFT,-1,int(17*scale_value),Color("e0d8c4"))
	draw_string(body,Vector2(safe.position.x+safe.size.x*0.065,safe.end.y-30),"TAP TO ENTER",HORIZONTAL_ALIGNMENT_LEFT,-1,int(13*scale_value),Color("88b4ad"))
