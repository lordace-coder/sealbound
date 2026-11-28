class_name PartyLobby
extends Control
## Friends and expedition invitations use the existing Zodiac account identity.
signal new_expedition(job:String)
signal resume_expedition(adventure_id:String)
signal invite_friend(player_id:String)
signal join_invite(adventure_id:String)
signal decline_invite(player_id:String,adventure_id:String)
signal friend_action(action:String,player_id:String)
signal search_requested(query:String)
signal refresh_requested
signal sign_out_requested
signal close_requested

const TEAL:=Color("69dfc2")
const GOLD:=Color("d5b777")
const TEXT:=Color("eee5d2")
const MUTED:=Color("91b0b2")
var selected_job:="Warrior"
var model:Dictionary={}
var _tab:="friends"
var _search_query:=""
var _busy:=false
var safe_area_override:=Vector4(-1,-1,-1,-1)
var _margin:MarginContainer
var _account:Label
var _status:Label
var _friend_code:Label
var _search:LineEdit
var _friends:VBoxContainer
var _runs:VBoxContainer
var _tabs:HBoxContainer
var _job_buttons:Dictionary={}
var _buttons:Array[Button]=[]
var _body:BoxContainer
var _header:BoxContainer
var _body_scroll:ScrollContainer

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_render()

func _panel(fill:Color=Color("102631"),edge:Color=Color("34515a"))->StyleBoxFlat:
	var style:=StyleBoxFlat.new();style.bg_color=fill;style.border_color=edge
	style.set_border_width_all(1);style.set_corner_radius_all(12);style.anti_aliasing=true
	style.content_margin_left=18;style.content_margin_right=18;style.content_margin_top=16;style.content_margin_bottom=16
	return style

func _label(text_value:String,font_size:int=18,color:Color=TEXT)->Label:
	var result:=Label.new();result.text=text_value;result.add_theme_font_size_override("font_size",font_size);result.add_theme_color_override("font_color",color)
	result.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return result

func _button(title:String,action:Callable,accent:bool=false,allowed:bool=true)->Button:
	var result:=Button.new();result.text=title;result.custom_minimum_size=Vector2(112,52)
	result.add_theme_font_size_override("font_size",17)
	result.add_theme_color_override("font_color",Color("10232c") if accent else TEXT)
	result.add_theme_stylebox_override("normal",_panel(TEAL if accent else Color("17323d"),TEAL if accent else Color("486068")))
	result.add_theme_stylebox_override("hover",_panel(Color("315750"),TEAL))
	result.add_theme_stylebox_override("pressed",_panel(Color("3e665b"),GOLD))
	result.add_theme_stylebox_override("disabled",_panel(Color("10232c"),Color("2a414a")))
	result.set_meta("allowed",allowed);result.disabled=_busy or not allowed;result.pressed.connect(action)
	_buttons=_buttons.filter(func(button:Button):return is_instance_valid(button))
	_buttons.append(result)
	return result

func _build()->void:
	var cover:=ColorRect.new();cover.color=Color(0.025,0.06,0.09,0.97);cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(cover)
	_margin=MarginContainer.new();_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(_margin)
	var root_box:=VBoxContainer.new();root_box.add_theme_constant_override("separation",14);_margin.add_child(root_box)
	_header=BoxContainer.new();_header.add_theme_constant_override("separation",10);root_box.add_child(_header)
	var header:BoxContainer=_header
	var identity:=VBoxContainer.new();identity.size_flags_horizontal=Control.SIZE_EXPAND_FILL;header.add_child(identity)
	identity.add_child(_label("YOUR PARTY",28,GOLD))
	_account=_label("Signed in",16,MUTED);identity.add_child(_account)
	var header_actions:=HBoxContainer.new();header_actions.add_theme_constant_override("separation",10);header.add_child(header_actions)
	header_actions.add_child(_button("Refresh",_refresh))
	header_actions.add_child(_button("Back",func():close_requested.emit()))
	header_actions.add_child(_button("Sign out",func():sign_out_requested.emit()))
	_body_scroll=ScrollContainer.new();_body_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;_body_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;root_box.add_child(_body_scroll)
	_body=BoxContainer.new();_body.vertical=false;_body.size_flags_vertical=Control.SIZE_EXPAND_FILL;_body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_body.add_theme_constant_override("separation",18);_body_scroll.add_child(_body)
	var expedition_panel:=PanelContainer.new();expedition_panel.custom_minimum_size.x=332;expedition_panel.add_theme_stylebox_override("panel",_panel());_body.add_child(expedition_panel)
	var left:=VBoxContainer.new();left.add_theme_constant_override("separation",14);expedition_panel.add_child(left)
	left.add_child(_label("ENTER THE DUNGEON",20,GOLD))
	var info:=_label("Start solo or invite friends.\nParties support up to four players.",16,MUTED);left.add_child(info)
	left.add_child(_label("Choose your first Way",16,MUTED))
	var jobs:=HBoxContainer.new();jobs.add_theme_constant_override("separation",6);left.add_child(jobs)
	for job in ["Warrior","Archer","Mage"]:
		var choice:=_button(job,_select_job.bind(job),job==selected_job)
		choice.custom_minimum_size=Vector2(93,48);choice.add_theme_font_size_override("font_size",14);jobs.add_child(choice);_job_buttons[job]=choice
	left.add_child(_button("NEW EXPEDITION",func():new_expedition.emit(selected_job),true))
	left.add_child(_label("YOUR ADVENTURES",17,GOLD))
	var run_scroll:=ScrollContainer.new();run_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;run_scroll.custom_minimum_size.y=120;left.add_child(run_scroll)
	_runs=VBoxContainer.new();_runs.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_runs.add_theme_constant_override("separation",8);run_scroll.add_child(_runs)
	var social_panel:=PanelContainer.new();social_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;social_panel.add_theme_stylebox_override("panel",_panel());_body.add_child(social_panel)
	var right:=VBoxContainer.new();right.add_theme_constant_override("separation",12);social_panel.add_child(right)
	var code_row:=HBoxContainer.new();right.add_child(code_row)
	_friend_code=_label("Your Zodiac friends are here.",15,MUTED);_friend_code.size_flags_horizontal=Control.SIZE_EXPAND_FILL;code_row.add_child(_friend_code)
	code_row.add_child(_button("Copy my code",_copy_code))
	var search_row:=HBoxContainer.new();search_row.add_theme_constant_override("separation",8);right.add_child(search_row)
	_search=LineEdit.new();_search.placeholder_text="Find a friend by name";_search.custom_minimum_size.y=52;_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_search.add_theme_font_size_override("font_size",18);_search.add_theme_stylebox_override("normal",_panel(Color("0b1e28")));search_row.add_child(_search)
	_search.text_changed.connect(func(value:String):_search_query=value)
	_search.text_submitted.connect(func(_value:String):_find_friend())
	search_row.add_child(_button("Search",_find_friend))
	_tabs=HBoxContainer.new();_tabs.add_theme_constant_override("separation",6);right.add_child(_tabs)
	var friend_scroll:=ScrollContainer.new();friend_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;friend_scroll.custom_minimum_size.y=150;right.add_child(friend_scroll)
	_friends=VBoxContainer.new();_friends.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_friends.add_theme_constant_override("separation",10);friend_scroll.add_child(_friends)
	_status=_label("Choose a friend and tap Invite. No adventure code needed.",16,TEAL);_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;root_box.add_child(_status)

func _layout()->void:
	if _margin==null:return
	var view:Vector2=get_viewport_rect().size
	var safe:Rect2=MobileLayout.measure(view,safe_area_override if safe_area_override.x>=0 else MobileLayout.device_insets(view)).safe
	_margin.offset_left=safe.position.x;_margin.offset_top=safe.position.y
	_margin.offset_right=-(view.x-safe.end.x);_margin.offset_bottom=-(view.y-safe.end.y)
	_body.vertical=safe.size.x<920
	_header.vertical=safe.size.x<920

func set_data(data:Dictionary)->void:
	var previous_invites:int=model.get("invites",[]).size()
	model=data.duplicate(true)
	if data.has("selected_job"):selected_job=data.selected_job
	if previous_invites==0 and model.get("invites",[]).size()>0:_tab="invites"
	if data.has("search_results") and _search_query!="":_tab="search"
	if is_node_ready():_render()

func set_status(message:String,busy:bool=false)->void:
	_busy=busy
	if is_instance_valid(_status):_status.text=message
	for button in _buttons:
		if is_instance_valid(button):button.disabled=busy or not bool(button.get_meta("allowed",true))

func _clear(parent:Node)->void:
	for child in parent.get_children():parent.remove_child(child);child.queue_free()

func _render()->void:
	if _account==null:return
	_account.text=str(model.get("display_name","Adventurer"))+" · Your Zodiac account"
	var code:String=model.get("friend_code","")
	_friend_code.text="Your friend code · "+code if code!="" else "Your Zodiac friends are here."
	_render_jobs();_render_runs();_render_tabs();_render_friends()

func _render_jobs()->void:
	for job in _job_buttons:
		var button:Button=_job_buttons[job]
		button.add_theme_stylebox_override("normal",_panel(TEAL if job==selected_job else Color("17323d"),TEAL if job==selected_job else Color("486068")))
		button.add_theme_color_override("font_color",Color("10232c") if job==selected_job else TEXT)

func _render_runs()->void:
	_clear(_runs)
	var adventures:Array=model.get("adventures",[])
	var active:Array=adventures.filter(func(run:Dictionary):return not run.get("ended",false))
	if active.is_empty():
		var empty:=_label("Your next adventure starts here.",15,MUTED);empty.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;_runs.add_child(empty)
	for adventure in active:
		var floor_number:int=int(adventure.get("floor",1))
		var title:String="RESUME · FLOOR %d\n%d seals remaining"%[floor_number,int(adventure.get("seals",3))]
		var button:=_button(title,_resume.bind(str(adventure.id)));button.custom_minimum_size.y=66;button.add_theme_font_size_override("font_size",15);_runs.add_child(button)

func _render_tabs()->void:
	_clear(_tabs)
	var friends:Array=model.get("friends",[])
	var requests:Array=friends.filter(func(friend:Dictionary):return friend.get("status","") in ["incoming","outgoing"])
	var accepted:Array=friends.filter(func(friend:Dictionary):return friend.get("status","")=="friend")
	for tab in [["friends","Friends",accepted.size()],["requests","Requests",requests.size()],["invites","Invites",model.get("invites",[]).size()]]:
		var button:=_button("%s (%d)"%[tab[1],tab[2]],_choose_tab.bind(tab[0]),_tab==tab[0]);button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_tabs.add_child(button)

func _render_friends()->void:
	_clear(_friends)
	var entries:Array=[]
	match _tab:
		"invites":entries=model.get("invites",[])
		"search":entries=model.get("search_results",[])
		"requests":entries=model.get("friends",[]).filter(func(friend:Dictionary):return friend.get("status","") in ["incoming","outgoing"])
		_:entries=model.get("friends",[]).filter(func(friend:Dictionary):return friend.get("status","")=="friend")
	if entries.is_empty():
		var message:String={"friends":"No friends yet. Search a name above to add someone.","requests":"No pending friend requests.","invites":"No invitations right now. Refresh to check again.","search":"No matching players. Try another name."}.get(_tab,"")
		var empty:=_label(message,18,MUTED);empty.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;empty.custom_minimum_size.x=260;_friends.add_child(empty)
	for entry in entries:_friend_row(entry)
	if _tab=="friends" and not bool(model.get("in_sanctuary",true)):
		var hint:=_label("Return to the sanctuary to invite friends.",15,GOLD);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;_friends.add_child(hint)

func _friend_row(entry:Dictionary)->void:
	var card:=PanelContainer.new();card.add_theme_stylebox_override("panel",_panel(Color("152f3a"),Color("36505a")));_friends.add_child(card)
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",10);card.add_child(row)
	var names:=VBoxContainer.new();names.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(names)
	var name_value:String=entry.get("name",entry.get("display_name","Adventurer"))
	var name_label:=_label(name_value,19,TEXT);name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;names.add_child(name_label)
	var id:String=entry.get("id",entry.get("sender",""))
	if _tab=="invites":
		names.add_child(_label("Invited you to a dungeon",14,TEAL))
		row.add_child(_button("Join",_join.bind(str(entry.get("adventure",""))),true))
		row.add_child(_button("Decline",_decline_invite.bind(id,str(entry.get("adventure","")))))
		return
	var relation:String=entry.get("relation","")
	if relation=="":relation=entry.get("status","none")
	match relation:
		"incoming","request_received":
			names.add_child(_label("Wants to be your friend",14,MUTED))
			row.add_child(_button("Accept",_friend_action.bind("accept",id),true))
			row.add_child(_button("Decline",_friend_action.bind("decline",id)))
		"outgoing","request_sent":
			names.add_child(_label("Friend request sent",14,MUTED))
			row.add_child(_button("Cancel",_friend_action.bind("remove",id)))
		"friend","friends":
			names.add_child(_label("Ready for an invitation",14,TEAL))
			row.add_child(_button("Invite",_invite.bind(id),true,bool(model.get("in_sanctuary",true))))
		_:
			names.add_child(_label("Zodiac player",14,MUTED))
			row.add_child(_button("Add friend",_friend_action.bind("request",id),true))

func _select_job(job:String)->void:selected_job=job;_render_jobs()
func _choose_tab(tab:String)->void:_tab=tab;_render_tabs();_render_friends()
func _refresh()->void:refresh_requested.emit()
func _resume(id:String)->void:resume_expedition.emit(id)
func _invite(id:String)->void:invite_friend.emit(id)
func _join(id:String)->void:join_invite.emit(id)
func _friend_action(action:String,id:String)->void:
	if action=="request":_tab="requests"
	friend_action.emit(action,id)
func _decline_invite(id:String,run:String)->void:decline_invite.emit(id,run)
func _find_friend()->void:
	_search_query=_search.text.strip_edges()
	if _search_query.length()<2:set_status("Enter at least two letters to find a friend.");return
	DisplayServer.virtual_keyboard_hide();_search.release_focus();search_requested.emit(_search_query)
func _copy_code()->void:
	var code:String=model.get("friend_code","")
	if code!="":DisplayServer.clipboard_set(code);set_status("Friend code copied. Search names above to find friends.")
