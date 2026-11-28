class_name SigninScreen
extends Control
## Normal Zodiac account entry. Deployment addresses and game codes are transport details.
signal login_requested(email:String,password:String)
signal guest_requested
signal register_requested(display_name:String,email:String,password:String)
signal back_requested

const GOLD=Color("d5b777")
const TEAL=Color("69dfc2")
const IVORY=Color("eee5d2")
const MUTED=Color("98b6b8")
var creating:=false
var busy:=false
var card:PanelContainer
var body:VBoxContainer
var status:Label
var brand:VBoxContainer
var fields:Dictionary={}
var buttons:Array[Button]=[]

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	brand=VBoxContainer.new();brand.add_theme_constant_override("separation",18);add_child(brand)
	var title:=Label.new();title.text="SEALBOUND";title.add_theme_font_size_override("font_size",42);title.add_theme_color_override("font_color",GOLD)
	if ResourceLoader.exists("res://assets/fonts/Title.ttf"):title.add_theme_font_override("font",load("res://assets/fonts/Title.ttf"))
	brand.add_child(title)
	var subtitle:=Label.new();subtitle.text="THE HOLLOW CHOIR";subtitle.add_theme_font_size_override("font_size",17);subtitle.add_theme_color_override("font_color",TEAL);brand.add_child(subtitle)
	var copy:=Label.new();copy.text="Your Zodiac account works here.\n\nSign in to see your friends,\ninvite your party, and continue\nyour expeditions.";copy.add_theme_font_size_override("font_size",20);copy.add_theme_color_override("font_color",MUTED);brand.add_child(copy)
	card=PanelContainer.new();card.add_theme_stylebox_override("panel",_style(Color("10232e",0.97),Color("8b7956"),28));add_child(card)
	var scroll:=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;card.add_child(scroll)
	body=VBoxContainer.new();body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",12);scroll.add_child(body)
	resized.connect(_layout)
	_build()
	_layout()

func _style(fill:Color,border:Color,padding:int=0)->StyleBoxFlat:
	var result:=StyleBoxFlat.new();result.bg_color=fill;result.border_color=border;result.set_border_width_all(1);result.set_corner_radius_all(14);result.anti_aliasing=true
	result.content_margin_left=padding;result.content_margin_right=padding;result.content_margin_top=padding;result.content_margin_bottom=padding
	result.shadow_color=Color(0.01,0.025,0.04,0.5);result.shadow_size=8
	return result

func _layout()->void:
	if card==null:return
	var view:Vector2=size if size.x>0 else Vector2(1280,800)
	var width:float=minf(510,view.x*0.44)
	var height:float=minf(640.0 if creating else 540.0,view.y-100)
	card.position=Vector2(view.x-width-85,(view.y-height)*0.5);card.size=Vector2(width,height)
	brand.position=Vector2(110,view.y*0.32);brand.size=Vector2(maxf(260,card.position.x-145),320)

func _build()->void:
	for child in body.get_children():body.remove_child(child);child.queue_free()
	fields.clear();buttons.clear()
	var title:=Label.new();title.text="CREATE ACCOUNT" if creating else "SIGN IN";title.add_theme_font_size_override("font_size",27);title.add_theme_color_override("font_color",GOLD);body.add_child(title)
	var helper:=Label.new();helper.text="Create your shared Zodiac account." if creating else "Welcome back. Continue with your account.";helper.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;helper.add_theme_font_size_override("font_size",17);helper.add_theme_color_override("font_color",MUTED);body.add_child(helper)
	if creating:_field("name","Player name")
	_field("email","Email address")
	_field("password","Password (8+ characters)" if creating else "Password",true)
	if creating:_field("confirm","Confirm password",true)
	status=Label.new();status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;status.add_theme_font_size_override("font_size",16);status.visible=false;body.add_child(status)
	_button("CREATE ACCOUNT" if creating else "SIGN IN",_submit,true)
	_button("Have an account? Sign in" if creating else "Create an account",_toggle)
	if not creating:_button("PLAY AS GUEST",_guest)
	_button("BACK",func():back_requested.emit())
	set_status("",false)
	_layout()

func _field(id:String,placeholder:String,secret:bool=false)->void:
	var input:=LineEdit.new();input.placeholder_text=placeholder;input.secret=secret;input.custom_minimum_size=Vector2(0,50);input.add_theme_font_size_override("font_size",19)
	input.add_theme_stylebox_override("normal",_style(Color("0c1b26"),Color("3e5d64"),12));input.add_theme_stylebox_override("focus",_style(Color("102936"),TEAL,12));input.add_theme_color_override("font_color",IVORY)
	if id=="email":input.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	elif secret:input.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_PASSWORD
	input.text_submitted.connect(func(_value:String):
		if id==("confirm" if creating else "password"):_submit()
		elif id=="name":fields.email.grab_focus()
		elif id=="email":fields.password.grab_focus()
		elif id=="password" and creating:fields.confirm.grab_focus())
	fields[id]=input;body.add_child(input)

func _button(title:String,action:Callable,accent:bool=false)->void:
	var button:=Button.new();button.text=title;button.custom_minimum_size=Vector2(0,50);button.add_theme_font_size_override("font_size",17)
	button.add_theme_stylebox_override("normal",_style(TEAL if accent else Color("19313c"),TEAL if accent else Color("456065"),8));button.add_theme_stylebox_override("hover",_style(Color("426a62"),TEAL,8));button.add_theme_stylebox_override("pressed",_style(Color("507c6f"),GOLD,8));button.add_theme_color_override("font_color",Color("10212a") if accent else IVORY)
	button.pressed.connect(action);body.add_child(button);buttons.append(button)

func _toggle()->void:
	if busy:return
	creating=not creating;_build()

func _submit()->void:
	if busy:return
	var email:String=fields.email.text.strip_edges()
	var password:String=fields.password.text
	if email=="" or not "@" in email:set_status("Enter your email address.");return
	if password=="":set_status("Enter your password.");return
	if creating:
		var display_name:String=fields.name.text.strip_edges()
		if display_name.length()<3:set_status("Enter a player name with at least 3 characters.");return
		if password.length()<8:set_status("Choose a password with at least 8 characters.");return
		if password!=fields.confirm.text:set_status("Your passwords do not match.");return
		set_status("Creating your account…",true);_hide_keyboard();register_requested.emit(display_name,email,password)
	else:
		set_status("Signing in…",true);_hide_keyboard();login_requested.emit(email,password)

func _hide_keyboard()->void:
	if OS.get_name() in ["Android","iOS"]:DisplayServer.virtual_keyboard_hide()

func _guest()->void:
	if busy:return
	set_status("Getting your guest account ready…",true);guest_requested.emit()

func set_status(message:String,is_busy:bool=false)->void:
	busy=is_busy
	if status!=null:
		status.text=message;status.visible=message!="";status.add_theme_color_override("font_color",TEAL if busy else Color("f07868"))
	for button in buttons:button.disabled=busy
	for input in fields.values():input.editable=not busy
