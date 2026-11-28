class_name HeroSelect
extends Control
signal selected(job:String)
signal back_requested
const GOLD:=Color("d5b777")
const TEAL:=Color("69dfc2")
const TEXT:=Color("eee5d2")
const MUTED:=Color("91b0b2")
var jobs:Dictionary={}
var _skills:Dictionary={}
var safe_area_override:=Vector4(-1,-1,-1,-1)
var _margin:MarginContainer
var _grid:GridContainer
var _scroll:ScrollContainer

class ClassSigil extends Control:
	var initial:="?"
	var color:=Color("d5b777")
	func _draw()->void:
		var center:=size*0.5
		draw_circle(center,46,Color("0a1b25"),true,-1,true)
		draw_arc(center,44,0,TAU,64,Color(color,0.6),2,true)
		for i in range(4):
			var direction:=Vector2.from_angle(i*PI/2)
			draw_line(center+direction*49,center+direction*56,Color(color,0.55),2,true)
		var font:Font=ThemeDB.fallback_font
		var width:float=font.get_string_size(initial,HORIZONTAL_ALIGNMENT_LEFT,-1,34).x
		draw_string(font,center+Vector2(-width/2,11),initial,HORIZONTAL_ALIGNMENT_LEFT,-1,34,color)

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var balance=JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
	if typeof(balance)==TYPE_DICTIONARY:_skills=balance.get("skills",{})
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout();_render()

func set_data(value:Dictionary)->void:
	jobs=value.duplicate(true)
	if is_node_ready():_render()

func _style(fill:Color,edge:Color)->StyleBoxFlat:
	var box:=StyleBoxFlat.new();box.bg_color=fill;box.border_color=edge;box.set_border_width_all(1);box.set_corner_radius_all(12);box.anti_aliasing=true
	box.content_margin_left=16;box.content_margin_right=16;box.content_margin_top=14;box.content_margin_bottom=14
	return box

func _label(value:String,font_size:int=17,color:Color=TEXT)->Label:
	var label:=Label.new();label.text=value;label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",color)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return label

func _build()->void:
	var background:=ColorRect.new();background.color=Color(0.025,0.06,0.09,0.97);background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(background)
	_margin=MarginContainer.new();_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(_margin)
	var content:=VBoxContainer.new();content.add_theme_constant_override("separation",12);_margin.add_child(content)
	var header:=HBoxContainer.new();header.add_theme_constant_override("separation",14);content.add_child(header)
	var heading:=VBoxContainer.new();heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL;header.add_child(heading)
	heading.add_child(_label("CHOOSE YOUR FIRST WAY",28,GOLD))
	heading.add_child(_label("All nine Ways are shown. Three starting heroes are ready to play; the others are coming soon.",16,MUTED))
	var back:=Button.new();back.text="Back";back.custom_minimum_size=Vector2(112,52);back.add_theme_font_size_override("font_size",17);back.add_theme_stylebox_override("normal",_style(Color("17323d"),Color("486068")));back.pressed.connect(func():back_requested.emit());header.add_child(back)
	_scroll=ScrollContainer.new();_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;_scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;content.add_child(_scroll)
	_grid=GridContainer.new();_grid.columns=3;_grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_grid.add_theme_constant_override("h_separation",14);_grid.add_theme_constant_override("v_separation",14);_scroll.add_child(_grid)
	content.add_child(_label("Your starting hero is a beginning. Learn skills from every Way as your adventure grows.",15,TEAL))

func _layout()->void:
	if _margin==null:return
	var view:Vector2=get_viewport_rect().size
	var safe:Rect2=MobileLayout.measure(view,safe_area_override if safe_area_override.x>=0 else MobileLayout.device_insets(view)).safe
	_margin.offset_left=safe.position.x;_margin.offset_top=safe.position.y
	_margin.offset_right=-(view.x-safe.end.x);_margin.offset_bottom=-(view.y-safe.end.y)
	_grid.columns=clampi(int(safe.size.x/310),1,3)

func _render()->void:
	if _grid==null:return
	for child in _grid.get_children():_grid.remove_child(child);child.queue_free()
	for job_name in jobs:
		var job:Dictionary=jobs[job_name]
		var playable:bool=job.get("playable",false)
		var color:=Color(job.get("color","d5b777"))
		var card:=PanelContainer.new();card.name="Hero_"+job_name;card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;card.custom_minimum_size=Vector2(280,346);card.clip_contents=true
		card.add_theme_stylebox_override("panel",_style(Color("102b36") if playable else Color("11242e"),Color(color,0.65) if playable else Color("344b53")));_grid.add_child(card)
		var column:=VBoxContainer.new();column.add_theme_constant_override("separation",8);card.add_child(column)
		var title:=_label(job_name.to_upper(),22,color);title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;column.add_child(title)
		var image_slot:=Control.new();image_slot.custom_minimum_size=Vector2(0,122);image_slot.clip_contents=true;column.add_child(image_slot)
		var path:String="res://assets/portrait-"+str(job_name).to_lower()+".png"
		if playable and ResourceLoader.exists(path):
			var portrait:=TextureRect.new();portrait.texture=load(path);portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);image_slot.add_child(portrait)
		else:
			var sigil:=ClassSigil.new();sigil.initial=str(job_name).left(1);sigil.color=Color(color,0.75);sigil.mouse_filter=Control.MOUSE_FILTER_IGNORE;sigil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);image_slot.add_child(sigil)
		var stats:=_label("HP %d   ·   MANA %d   ·   ENERGY %d"%[int(job.get("hp",0)),int(job.get("mana",0)),int(job.get("stamina",0))],15,TEXT);stats.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;column.add_child(stats)
		var ability_id:String=job.get("ability","")
		var ability_name:String=_skills.get(ability_id,{}).get("name",ability_id.capitalize())
		var ability:=_label("First skill · "+ability_name,16,MUTED);ability.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;column.add_child(ability)
		var note:=_label(str(job.get("innate","")).trim_prefix("Planned: "),14,MUTED);note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;note.custom_minimum_size.y=34;note.size_flags_vertical=Control.SIZE_EXPAND_FILL;column.add_child(note)
		var choose:=Button.new();choose.name="Select_"+job_name;choose.text="CHOOSE "+str(job_name).to_upper() if playable else "COMING SOON";choose.disabled=not playable;choose.custom_minimum_size.y=52;choose.add_theme_font_size_override("font_size",16)
		choose.add_theme_stylebox_override("normal",_style(TEAL,TEAL));choose.add_theme_color_override("font_color",Color("10232c"));choose.add_theme_stylebox_override("disabled",_style(Color("172d37"),Color("344b53")));choose.add_theme_color_override("font_disabled_color",MUTED)
		choose.pressed.connect(_choose.bind(str(job_name)));column.add_child(choose)

func _choose(job_name:String)->void:
	if jobs.has(job_name) and jobs[job_name].get("playable",false):selected.emit(job_name)
