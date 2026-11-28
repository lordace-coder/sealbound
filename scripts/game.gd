extends Node2D
const TEAL = Color("69dfc2")
const GOLD = Color("d5b777")
const IVORY = Color("eee5d2")
const RED = Color("f07868")
const MUTED = Color("8aabae")
const INK = Color("0d1923")
var sim := SealSimulation.new()
var net: OnlineSession
var world: DungeonView
var mode := "hub"
var online := false
var player_id := "solo"
var adventure_id := ""
var snapshot: Dictionary = {}
var selected_job := "Warrior"
var seq := 0
var clock := 0.0
var accumulator := 0.0
var action_queue: Array[String] = []
var visual_positions: Dictionary = {}
var enemy_positions: Dictionary = {}
var history: Array = []
var predicted := Vector2.ZERO
var gui: CanvasLayer
var screen: Control
var modal := ""
var bag_tab:="bag"
var bag_category:="all"
var bag_search:=""
var bag_sort:="name"
var selected_item:=""
var selected_origin:="bag"
var selected_way:=""
var selected_skill:=""
var notice := "A bell sounds beneath the world. Who will answer?"
var notice_time := 0.0
var font: Font = ThemeDB.fallback_font
var art: Texture2D
var reduced_flashes := false
var reduced_shake := false
var low_lighting := false
var effect_limit := 60
var mobile := true
var move_analog := Vector2.ZERO
var aim_analog := Vector2.RIGHT
var aim_engaged := false
var move_stick: TouchStick
var aim_stick: TouchStick
var skill_buttons: Array[TouchAction] = []
var heavy_button: TouchAction
var touch_scale := 1.0
var touch_opacity := 0.75
var left_touch := -1
var right_touch := -1
var left_origin := Vector2(170,570)
var left_point := Vector2(170,570)
var right_origin := Vector2(1060,565)
var right_point := Vector2(1060,565)
var aiming_touch := Vector2.RIGHT
var binds := {"up":KEY_W,"down":KEY_S,"left":KEY_A,"right":KEY_D,"dodge":KEY_SPACE,"interact":KEY_E,"rest":KEY_R,"potion":KEY_Q,"food":KEY_F,"skill0":KEY_1,"skill1":KEY_2,"skill2":KEY_3,"skill3":KEY_4,"ways":KEY_TAB,"inventory":KEY_I,"ping":KEY_G}
var rebinding := ""
var audio: AudioStreamPlayer
var sounds: Dictionary = {}
var audio_volume := 0.35
var network_status: Label
var hero_view:HeroSelect
var signin_view:SigninScreen
var lobby_view:PartyLobby
var auth_busy:=false
var lobby_generation:=0
var search_generation:=0
var lobby_refresh_clock:=0.0
var lobby_refresh_busy:=false
var lobby_model:Dictionary={"friends":[],"invites":[],"adventures":[]}
var pending_friend_invite:=""
var pending_join_invite:Dictionary={}
var waiting_for_state := false
var inventory_feedback:=""
var last_hud_room:=-1
var applied_safe:=Rect2()
var safe_area_override:=Vector4(-1,-1,-1,-1)

func _ready() -> void:
	get_window().title = "SEALBOUND · The Hollow Choir"
	art = load("res://assets/hollow-choir.png")
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	world = DungeonView.new()
	world.game = self
	layer.add_child(world)
	gui = CanvasLayer.new()
	gui.layer = 2
	add_child(gui)
	net = OnlineSession.new()
	add_child(net)
	net.notice.connect(show_notice)
	net.admitted.connect(func(id: String): player_id = id; waiting_for_state = true)
	net.received.connect(receive_state)
	net.chat_line.connect(show_notice)
	get_viewport().size_changed.connect(viewport_changed)
	load_settings()
	make_audio()
	show_hub()
	if not "--script" in OS.get_cmdline_args() and not "--practice" in OS.get_cmdline_user_args():
		var intro:=LaunchScreen.new()
		gui.add_child(intro)
		intro.start(reduced_flashes)
	if "--practice" in OS.get_cmdline_user_args():
		start_practice()

func current_state() -> Dictionary:
	return snapshot if online and not snapshot.is_empty() else sim.state

func receive_state(s: Dictionary) -> void:
	if not s.has("players") or not s.players.has(player_id):
		return
	snapshot = s
	sim.state.room=s.room
	var p: Dictionary = s.players[player_id]
	history = history.filter(func(c: Dictionary): return c.seq > p.seq)
	predicted = p.pos
	for c in history:
		predicted = sim.move_body(predicted,c.move * float(sim.data.rules.speed) / 30.0)
	if waiting_for_state:
		waiting_for_state = false
		mode = "play"
		modal = ""
		seq = int(p.seq) + 1
		visual_positions.clear()
		build_hud()
		finish_party_arrival()

func visual_pos(id: String, fallback: Vector2) -> Vector2:
	return visual_positions.get(id,fallback)

func enemy_visual(id: int, fallback: Vector2) -> Vector2:
	return enemy_positions.get(id,fallback)

func show_notice(line: String) -> void:
	notice = line
	notice_time = 7
	if is_instance_valid(signin_view):signin_view.set_status(line,auth_busy)
	if is_instance_valid(lobby_view):lobby_view.set_status(line,false)
	if is_instance_valid(network_status):
		network_status.text = line

func _process(dt: float) -> void:
	clock += dt
	if modal=="party_lobby" and net.is_signed_in():
		lobby_refresh_clock+=dt
		if lobby_refresh_clock>=5.0:lobby_refresh_clock=0.0;refresh_party_lobby()
	if is_instance_valid(screen) and layout_metrics().safe!=applied_safe:viewport_changed()
	notice_time = maxf(0,notice_time-dt)
	if mode == "play":
		var s := current_state()
		if modal=="" and last_hud_room!=int(s.room):build_hud()
		for p in s.players.values():
			var target: Vector2 = predicted if online and p.id == player_id else p.pos
			var previous: Vector2 = visual_positions.get(p.id,target)
			visual_positions[p.id] = target if p.id==player_id else (previous.lerp(target,1-exp(-dt*24)) if previous.distance_to(target)<180 else target)
		for e in s.enemies:
			enemy_positions[e.id] = Vector2(enemy_positions.get(e.id,e.pos)).lerp(e.pos,1-exp(-dt*20))
		for i in skill_buttons.size():
			if not is_instance_valid(skill_buttons[i]):
				continue
			var skill: String = s.players[player_id].slots[i]
			skill_buttons[i].cooldown = s.players[player_id].cd.get(skill,0.0)
			skill_buttons[i].max_cooldown=float(sim.data.skills[skill].cooldown) if sim.data.skills.has(skill) else 1.0
			skill_buttons[i].queue_redraw()
		if modal == "" and s.ended:
			show_ended()
	queue_redraw()

func _physics_process(dt: float) -> void:
	if mode != "play":
		return
	var s := current_state()
	if s.ended or not s.players.has(player_id):return
	var move := Vector2.ZERO
	if modal=="":
		move=Vector2(float(Input.is_physical_key_pressed(binds.right))-float(Input.is_physical_key_pressed(binds.left)),float(Input.is_physical_key_pressed(binds.down))-float(Input.is_physical_key_pressed(binds.up))).limit_length(1)
		if mobile and move_analog.length()>0:move=move_analog
	var p:Dictionary=s.players[player_id]
	var aim:Vector2=aim_analog if mobile else p.pos.direction_to(get_global_mouse_position()-world.position)
	if online:predicted=sim.move_body(predicted,move*float(sim.data.rules.speed)*dt)
	accumulator+=dt
	if online and accumulator<1.0/30.0:return
	var tick:float=accumulator
	accumulator=0.0
	seq += 1
	var action: String = action_queue.pop_front() if not action_queue.is_empty() else ""
	var attacking: bool = aim_engaged if mobile else Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var heavy:bool=Input.is_physical_key_pressed(KEY_SHIFT) or (is_instance_valid(heavy_button) and heavy_button.pressed)
	var packet := {"seq":seq,"move":move,"aim":aim,"attack":modal=="" and attacking,"action":action,"heavy":heavy}
	if online:
		net.send_input(packet)
		history.append(packet)
		if history.size()>30:
			history.pop_front()
	elif modal == "":
		sim.submit(player_id,packet)
		while tick > 0:
			var step := minf(tick,1.0/60)
			sim.tick(step)
			tick -= step
		for e in sim.events:
			if e == "save":
				save_practice()
			elif sounds.has(e):
				play_sound(e)
		sim.events.clear()
		if p.hit_flash>0 and not reduced_shake:
			world.position += Vector2(sin(clock*123),cos(clock*131))*2

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if rebinding != "":
			binds[rebinding] = event.physical_keycode
			rebinding = ""
			save_settings()
			show_settings()
			return
		if event.physical_keycode == KEY_ESCAPE:
			if modal != "":
				close_modal()
			elif mode == "play":
				show_pause()
			return
		if mode == "play":
			for action in binds:
				if event.physical_keycode == binds[action]:
					match action:
						"ways": show_ways()
						"inventory": show_inventory()
						"ping": ping()
						_:
							if modal == "" and not action in ["up","down","left","right"]:
								action_queue.append(action)
func clear_ui() -> void:
	lobby_generation+=1;lobby_refresh_busy=false
	if is_instance_valid(lobby_view):lobby_view.queue_free()
	if is_instance_valid(hero_view):hero_view.queue_free()
	hero_view=null;lobby_view=null;signin_view=null
	move_analog=Vector2.ZERO
	aim_engaged=false
	skill_buttons.clear()
	if is_instance_valid(screen):
		screen.queue_free()
	screen = Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gui.add_child(screen)
	apply_mobile_layout()

func style(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(12)
	box.anti_aliasing=true
	box.shadow_color=Color(0.01,0.025,0.04,0.4)
	box.shadow_size=4
	return box

func button(line: String, rect: Rect2, callback: Callable, accent: bool = false) -> Button:
	var b := Button.new()
	b.text = line
	b.position = rect.position
	b.size = rect.size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_color_override("font_color",INK if accent else IVORY)
	b.add_theme_stylebox_override("normal",style(TEAL if accent else Color("162b36"),TEAL if accent else Color("385159")))
	b.add_theme_stylebox_override("hover",style(Color("31534e"),TEAL))
	b.add_theme_stylebox_override("pressed",style(Color("37594f"),GOLD))
	b.pressed.connect(callback)
	screen.add_child(b)
	return b

func label(line: String, pos: Vector2, size_value: int = 16, color: Color = IVORY) -> Label:
	var l := Label.new()
	l.text = line
	l.position = pos
	l.add_theme_font_size_override("font_size",size_value)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(l)
	return l

func field(placeholder: String, pos: Vector2, width: float, secret: bool = false) -> LineEdit:
	var input := LineEdit.new()
	input.placeholder_text = placeholder
	input.position = pos
	input.size = Vector2(width,44)
	input.secret = secret
	input.add_theme_font_size_override("font_size",17)
	input.add_theme_stylebox_override("normal",style(Color("101f2a"),Color("4c6168")))
	screen.add_child(input)
	return input

func close_modal() -> void:
	modal=""
	if mode=="play":
		build_hud()
	else:
		show_hub()

func modal_base(title: String, subtitle: String = "") -> void:
	clear_ui()
	var cover := ColorRect.new()
	cover.color = Color(0.02,0.05,0.08,0.97)
	cover.position = Vector2(85,115)
	cover.size = Vector2(1110,610)
	screen.add_child(cover)
	label(title,Vector2(120,138),28,GOLD)
	label(subtitle,Vector2(120,182),14,MUTED)
	button("×  CLOSE",Rect2(1035,138,120,40),close_modal)

func show_hub() -> void:
	mode="hub"
	modal=""
	clear_ui()
	label("S E A L B O U N D",Vector2(85,180),42)
	label("T H E   H O L L O W   C H O I R",Vector2(89,244),16,TEAL)
	label("Four voices. Three seals. One way out.",Vector2(88,305),19)
	label("Left thumb to move. Right thumb to fight.\nA top-down action RPG built for your phone.\nBuild your own Way.",Vector2(88,350),16,MUTED)
	button("PLAY WITH FRIENDS   →" if net.is_signed_in() else "SIGN IN & PLAY   →",Rect2(88,455,330,56),show_online,true)
	button("SOLO PRACTICE",Rect2(88,527,158,46),show_jobs)
	button("SAVED RUNS",Rect2(260,527,158,46),show_saves)
	button("SETTINGS",Rect2(88,589,158,44),show_settings)
	button("FIELD GUIDE",Rect2(260,589,158,44),show_codex)
	label("MOBILE ALPHA 0.3  /  ANDROID + iOS LAYOUT",Vector2(88,730),12,MUTED)
	label("PRIVATE ONLINE EXPEDITIONS · 1–4 PLAYERS",Vector2(790,730),12,TEAL)

func show_jobs() -> void:
	modal="jobs";clear_ui()
	hero_view=HeroSelect.new();hero_view.safe_area_override=safe_area_override;gui.add_child(hero_view)
	hero_view.set_data(sim.data.jobs)
	hero_view.selected.connect(start_as)
	hero_view.back_requested.connect(close_modal)

func start_as(job:String)->void:
	selected_job=job
	start_practice()

func start_practice() -> void:
	net.close()
	online=false
	player_id="solo"
	adventure_id="run_"+str(Time.get_unix_time_from_system()).replace(".","_")
	sim.new_adventure(int(Time.get_unix_time_from_system()))
	sim.add_player(player_id,selected_job)
	sim.state.players[player_id].inventory.gold=200
	sim.state.training_wallet_granted=true
	seq=0
	mode="play"
	modal=""
	visual_positions.clear()
	save_practice()
	build_hud()
	show_notice("Training wallet: 200 gold. Tap TRAIN to fight or MERCHANT to buy supplies.")

func save_practice()->void:
	if not online and adventure_id!="":
		var error:=AdventureStore.save(adventure_id,sim.state)
		if error!=OK:
			show_notice("Save failed: "+error_string(error))

func show_saves()->void:
	modal="saves"
	modal_base("SAVED PRACTICE ADVENTURES","Offline practice saves are independent from online server progression.")
	var y:=240
	for a in AdventureStore.list_saves().slice(-6):
		label("FLOOR %d · %s · %d SEALS" % [a.floor,sim.data.rooms[a.room].name,a.seals],Vector2(130,y),17,MUTED)
		var b:=button("ARCHIVED" if a.ended else "RESUME",Rect2(960,y-5,180,40),resume_practice.bind(a.id))
		b.disabled=a.ended
		y+=66
	if y==240:
		label("Your first expedition is waiting.",Vector2(130,245),20,MUTED)

func resume_practice(id:String)->void:
	var saved:=AdventureStore.load_save(id)
	if saved.is_empty():
		return
	online=false
	player_id="solo"
	adventure_id=id
	sim.state=saved
	sim.commands.clear()
	sim.rng.state=int(saved.rng)
	sim.next_id=1
	for e in saved.enemies:
		sim.next_id=maxi(sim.next_id,int(e.id)+1)
	InventorySystem.initialize(sim.state.players.solo)
	if not sim.state.get("training_wallet_granted",false):
		sim.state.players.solo.inventory.gold+=200
		sim.state.training_wallet_granted=true
		save_practice()
	ComboSystem.unlock(sim,sim.state.players.solo)
	seq=int(saved.players.solo.seq)+1
	mode="play"
	modal=""
	visual_positions.clear()
	build_hud()

func queue_action(action:String)->void:
	action_queue.append(action)

func use_item(action:String)->void:
	modal=""
	build_hud()
	queue_action(action)

func aim_changed(direction:Vector2,engaged:bool)->void:
	aim_engaged=engaged
	if engaged:
		aim_analog=direction.normalized()

func touch_button(title:String,glyph:String,pos:Vector2,diameter:float,callback:Callable,tint:Color=IVORY)->TouchAction:
	var b:=TouchAction.new()
	b.title=title
	b.glyph=glyph
	b.position=pos
	b.size=Vector2.ONE*diameter
	b.tint=tint
	b.opacity=touch_opacity
	b.activated.connect(callback)
	screen.add_child(b)
	return b

func learn_skill(id:String)->void:
	if online:
		net.build_request(id)
		await get_tree().create_timer(0.25).timeout
	else:
		sim.learn(player_id,id)
		save_practice()
	show_ways()

func equip_skill(index:int,id:String)->void:
	if index<=0:
		return
	if online:
		net.build_request(id,index-1)
	else:
		sim.equip(player_id,id,index-1)
		save_practice()

func show_pause()->void:
	modal="pause"
	modal_base("CATCH YOUR BREATH","Online expeditions continue while menus are open. Rest is voluntary and damage interrupts it.")
	button("RETURN TO EXPEDITION",Rect2(140,260,360,55),close_modal,true)
	button("SETTINGS",Rect2(140,340,360,50),show_settings)
	button("SUSPEND & RETURN TO HUB",Rect2(140,415,360,50),leave_game)
	label("LEFT STICK · Move\nRIGHT STICK · Aim & fire\nSTRIKE + BURST · Build attack chains\nDODGE · Evade an attack\nSKILL BELT · Four equipped abilities\nREST · Recover behind cover\nINTERACT · Loot, gate or revive\nTONIC · Restore health",Vector2(640,260),18,MUTED)
	if online:
		button("INVITE FRIENDS",Rect2(140,540,300,48),show_friends,true)

func leave_game()->void:
	if not online:
		save_practice()
	else:
		net.close()
	online=false
	show_hub()

func show_ended()->void:
	modal="ended"
	modal_base("THE LAST SEAL IS BROKEN","This adventure is archived. Its levels, equipment and skills cannot be transferred.")
	label("HIGHEST FLOOR %d\n\nBOSSES SILENCED %d\n\nA different voice may yet answer the bell." % [current_state().floor,current_state().bosses.size()],Vector2(150,280),24,GOLD)
	button("RETURN TO HUB",Rect2(150,520,340,55),leave_game,true)

func ping()->void:
	if online:
		net.send({"type":"ping","text":"Regroup · need help here."})
	else:
		sim.fx(sim.state.players[player_id].pos,"heal",1.3,100,"REGROUP")
	show_notice("REGROUP · party communication ping")

func show_codex()->void:
	modal="codex"
	modal_base("FIELD GUIDE · THE DROWNED BELFRY","A compact survival guide for the first expedition.")
	label("THE PROCESSION\nCantors pursue with fast three-hit chains.\nReed Knives approach from the flanks.\nGlass Moths retreat and fire projectiles.\nThe Tithe Collector uses a heavy three-hit sweep.\n\nTHE UNLIT ARCHIVE\nYour lantern casts light and obstacle shadows.\nAdvance carefully; the dark conceals danger.",Vector2(140,250),18,MUTED)
	label("THE HOLLOW CHOIR\nThree phases. Every third attack is a death ring.\nThe ring's center and outer edge are safe.\nMove out of marked circles before they fill.\nThe fractured bell summons lesser voices.\n\nSURVIVE TOGETHER\nRest for ~15 seconds to clear full fatigue.\nReach a fallen body, tap INTERACT, stand still for 3s.\nThree Seals recover wipes; the next ends the run.",Vector2(675,250),18,MUTED)

func toggle_setting(value:bool,key:String)->void:
	set(key,value)
	save_settings()

func slider_setting(value:float,key:String)->void:
	set(key,value)
	save_settings()

func bind_key(key:String)->void:
	rebinding=key
	show_notice("Press a key for "+key)

func show_settings()->void:
	modal="settings"
	modal_base("SETTINGS","Controls and accessibility · changes are saved on this device.")
	var y:=240
	for setting in [["Reduce flashes","reduced_flashes"],["Reduce screen shake","reduced_shake"],["Low lighting range","low_lighting"],["Touch controls","mobile"]]:
		var box:=CheckButton.new()
		box.text=setting[0]
		box.position=Vector2(140,y)
		box.button_pressed=get(setting[1])
		box.toggled.connect(toggle_setting.bind(setting[1]))
		screen.add_child(box)
		y+=48
	for entry in [["Effects volume","audio_volume",0.0,1.0,465],["Touch size","touch_scale",0.7,1.4,535],["Touch opacity","touch_opacity",0.2,1.0,605]]:
		label(entry[0],Vector2(145,entry[4]),16,MUTED)
		var slider:=HSlider.new()
		slider.position=Vector2(145,entry[4]+32)
		slider.size=Vector2(300,25)
		slider.min_value=entry[2]
		slider.max_value=entry[3]
		slider.step=0.05
		slider.value=get(entry[1])
		slider.value_changed.connect(slider_setting.bind(entry[1]))
		screen.add_child(slider)
	var i:=0
	for key in binds:
		button(key.to_upper()+"  "+OS.get_keycode_string(binds[key]),Rect2(620+(i%2)*260,235+(i/2)*46,242,37),bind_key.bind(key))
		i+=1

func save_settings()->void:
	var c:=ConfigFile.new()
	for key in ["reduced_flashes","reduced_shake","low_lighting","mobile","touch_scale","touch_opacity","audio_volume","binds"]:
		c.set_value("settings",key,get(key))
	c.save("user://settings.cfg")

func load_settings()->void:
	var c:=ConfigFile.new()
	if c.load("user://settings.cfg")==OK:
		for key in ["reduced_flashes","reduced_shake","low_lighting","mobile","touch_scale","touch_opacity","audio_volume","binds"]:
			set(key,c.get_value("settings",key,get(key)))

func make_audio()->void:
	audio=AudioStreamPlayer.new()
	add_child(audio)
	for entry in [["attack",210,0.05],["cast",530,0.12],["hurt",90,0.13],["kill",370,0.1],["warning",680,0.16]]:
		var stream:=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=22050
		var bytes:=PackedByteArray()
		var samples:=int(22050*entry[2])
		bytes.resize(samples*2)
		for i in samples:
			var sample:=sin(i/22050.0*float(entry[1])*TAU)*0.3*(1-float(i)/samples)
			bytes.encode_s16(i*2,int(sample*32767))
		stream.data=bytes
		sounds[entry[0]]=stream

func play_sound(kind:String)->void:
	if audio_volume<=0 or (audio.playing and kind=="attack"):
		return
	audio.stream=sounds[kind]
	audio.volume_db=linear_to_db(audio_volume)
	audio.play()

func write(pos:Vector2,line:String,size_value:int,color:Color=IVORY)->void:
	draw_string(font,pos,line,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,color)

func show_combos()->void:
	if mode!="play":
		return
	modal="combos"
	var p:Dictionary=current_state().players[player_id]
	modal_base("COMBO CODEX · "+p.job.to_upper(),"Tap STRIKE or BURST in the order shown. You can also tap the aim stick for Strike. New chains unlock as you level.")
	var scroll:=ScrollContainer.new()
	scroll.position=Vector2(125,230)
	scroll.size=Vector2(1025,425)
	screen.add_child(scroll)
	var list:=VBoxContainer.new()
	list.add_theme_constant_override("separation",15)
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for recipe in sim.data.combo_recipes:
		if recipe.job!=p.job:
			continue
		var unlocked:bool=recipe.id in p.get("combo_unlocked",[])
		var row:=Label.new()
		row.text="%s   %s\n%s\n%s  ·  %s" % ["UNLOCKED" if unlocked else "LEVEL "+str(int(recipe.unlock_level)),recipe.name,MobileLanguage.pattern(recipe.pattern),recipe.effect.to_upper(),recipe.shape.to_upper()]
		row.add_theme_font_size_override("font_size",18)
		row.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		row.custom_minimum_size=Vector2(970,96)
		row.add_theme_color_override("font_color",TEAL if unlocked else MUTED)
		list.add_child(row)
	label("Finisher branches include roots, knockback, pulls, exposure, stagger, burning, slows, shields and recovery.",Vector2(130,682),13,GOLD)


func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if mode=="play" and not online:
			save_practice()
		if net!=null:
			net.close()
		get_tree().quit()

func panel_at(rect:Rect2)->Panel:
	var panel:=Panel.new()
	panel.position=rect.position;panel.size=rect.size
	panel.add_theme_stylebox_override("panel",style(Color("10232e"),Color("304b56")))
	screen.add_child(panel)
	return panel

func inventory_tab(tab:String)->void:
	bag_tab=tab;selected_item="";bag_search="";inventory_feedback="";show_inventory()

func inventory_select(id:String,origin:String)->void:
	selected_item=id;selected_origin=origin;show_inventory()

func inventory_action(action:String,id:String,quantity:int=1)->void:
	if online:
		net.send({"type":"inventory","action":action,"item":id,"quantity":quantity})
		var success:bool=await net.inventory_done
		inventory_feedback="Transaction completed." if success else "Transaction rejected. Check gold, stock and sanctuary access."
	else:
		var success:bool=InventorySystem.transact(sim,current_state().players[player_id],action,id,quantity)
		inventory_feedback="Transaction completed." if success else "Check gold, stock, sanctuary access and bag space."
		save_practice()
	if modal=="inventory":show_inventory()

func item_grid(items:Array,rect:Rect2,columns:int,origin:String,slots:int)->void:
	var scroll:=ScrollContainer.new()
	scroll.position=rect.position;scroll.size=rect.size
	screen.add_child(scroll)
	var grid:=GridContainer.new();grid.columns=columns
	grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",8)
	scroll.add_child(grid)
	var filtered:Array=items.filter(func(i:Dictionary):return (bag_category=="all" or (i.get("slot","")!="" if bag_category=="gear" else i.get("slot","")=="")) and (bag_search=="" or bag_search.to_lower() in i.name.to_lower()))
	filtered.sort_custom(func(a:Dictionary,b:Dictionary):return a.get("rarity","")>b.get("rarity","") if bag_sort=="rarity" else a.name<b.name)
	for i in range(maxi(slots,filtered.size())):
		var card:=ItemCard.new()
		if i<filtered.size():
			card.item=filtered[i];card.selected=selected_item==card.item.id and selected_origin==origin
			card.pressed.connect(inventory_select.bind(card.item.id,origin))
		else:card.empty=true;card.disabled=true
		grid.add_child(card)

func supply_items(p:Dictionary,vault:bool=false)->Array:
	var result:Array=[]
	for offer in sim.data.shop:
		if offer.slot!="":continue
		var count:int=int((p.vault_supplies if vault else p.inventory).get(offer.id,0))
		if count>0:result.append({"id":offer.id,"name":offer.name,"slot":"","count":count,"description":offer.description,"rarity":"common"})
	return result

func show_inventory()->void:
	if mode!="play":return
	modal="inventory"
	modal_base("FIELD KIT","Adventure-bound gear and supplies · vault and merchant transactions require the sanctuary.")
	var p:Dictionary=current_state().players[player_id]
	InventorySystem.initialize(p)
	for i in range(3):
		var tab:String=["bag","vault","shop"][i]
		button(tab.to_upper(),Rect2(125+i*150,218,140,42),inventory_tab.bind(tab),bag_tab==tab)
	label("%d GOLD"%int(p.inventory.gold),Vector2(1000,225),20,GOLD)
	var search:=field("Search items",Vector2(125,279),375)
	search.text=bag_search
	search.text_submitted.connect(func(value:String):bag_search=value;show_inventory())
	var filter:=OptionButton.new();filter.position=Vector2(520,279);filter.size=Vector2(145,40)
	for title in ["All items","Gear","Supplies"]:filter.add_item(title)
	filter.selected=["all","gear","supplies"].find(bag_category)
	filter.item_selected.connect(func(index:int):bag_category=["all","gear","supplies"][index];show_inventory())
	screen.add_child(filter)
	var sort:=OptionButton.new();sort.position=Vector2(685,279);sort.size=Vector2(125,40)
	sort.add_item("Name");sort.add_item("Rarity");sort.selected=1 if bag_sort=="rarity" else 0
	sort.item_selected.connect(func(index:int):bag_sort="rarity" if index==1 else "name";show_inventory())
	screen.add_child(sort)
	var items:Array=p.bag.duplicate()+supply_items(p)
	var chosen:Dictionary={}
	if bag_tab=="bag":
		panel_at(Rect2(125,337,205,307))
		label("EQUIPPED",Vector2(140,351),14,GOLD)
		for i in range(3):
			var slot:String=["weapon","armor","charm"][i]
			var gear:Dictionary=p.gear.get(slot,{})
			button(slot.to_upper()+"\n"+str(p.equipment.get(slot,"None")).left(19),Rect2(140,388+i*78,175,67),inventory_select.bind(slot,"equipped"),selected_origin=="equipped" and selected_item==slot)
		label("BAG  %d / 30"%items.size(),Vector2(360,337),14,TEAL)
		item_grid(items,Rect2(360,367,438,277),5,"bag",30)
	elif bag_tab=="vault":
		label("CARRIED  %d / 30"%items.size(),Vector2(125,337),14,TEAL)
		item_grid(items,Rect2(125,367,340,277),4,"bag",12)
		var stored:Array=p.vault.duplicate()+supply_items(p,true)
		label("VAULT  %d / 48"%stored.size(),Vector2(485,337),14,GOLD)
		item_grid(stored,Rect2(485,367,340,277),4,"vault",48)
		if selected_origin=="vault":items=stored
	else:
		var offers:Array=[]
		for offer in sim.data.shop:
			var display:Dictionary=offer.duplicate()
			display.count=int(offer.stock)-int(p.shop_bought.get(str(current_state().floor)+":"+offer.id,0))
			display.short=str(offer.price)+" GOLD"
			offers.append(display)
		label("EMBER MERCHANT  ·  STOCK RESETS EACH FLOOR",Vector2(125,337),14,GOLD)
		item_grid(offers,Rect2(125,373,680,271),6,"shop",12)
		items=offers
	for item in items:
		if item.id==selected_item:chosen=item
	if selected_origin=="equipped":chosen=p.gear.get(selected_item,{})
	panel_at(Rect2(850,279,290,365))
	if chosen.is_empty():
		label("SELECT AN ITEM\n\nTap a slot to compare stats,\nread its effect, or move it.\n\nAttack bonus  +%d\nProtection  %d%%\n\nVault stays with this adventure."%[p.equipment.power,float(p.equipment.guard)*100],Vector2(870,300),16,MUTED)
	else:
		label(str(chosen.name).left(24),Vector2(870,300),17,GOLD)
		var info:String=chosen.get("description","")
		if chosen.get("slot","")!="":
			var old:Dictionary=p.gear.get(chosen.slot,{})
			info="%s · %s\n\nATTACK  +%d   (%+d)\nGUARD  %d%%   (%+d%%)\n\nSell value  %d gold"%[chosen.get("rarity","uncommon").to_upper(),chosen.slot.to_upper(),chosen.get("power",0),float(chosen.get("power",0))-float(old.get("power",0)),float(chosen.get("guard",0))*100,(float(chosen.get("guard",0))-float(old.get("guard",0)))*100,chosen.get("value",0)]
		wrapped_label(info,Rect2(870,344,250,150),15)
		var actions:Array=[]
		if selected_origin=="shop":actions=[["BUY 1 · %d GOLD"%chosen.price,"buy",1]]
		elif selected_origin=="equipped":actions=[["UNEQUIP","unequip",1]]
		elif selected_origin=="vault":actions=[["WITHDRAW 1","withdraw" if chosen.get("slot","")!="" else "withdraw_supply",1]]
		elif chosen.get("slot","")!="":actions=[["EQUIP","equip",1],["STORE IN VAULT","deposit",1],["SELL · %d GOLD"%chosen.value,"sell",1]]
		else:
			if chosen.id in ["food","potion"]:button("USE NOW",Rect2(870,493,250,40),use_item.bind(chosen.id))
			actions=[["STORE 1","deposit_supply",1]]
		for i in actions.size():
			var a:Array=actions[i]
			var b:=button(a[0],Rect2(870,538+i*36,250,35),inventory_action.bind(a[1],selected_item,a[2]),i==0)
			var reason:String=""
			if current_state().room!=0:reason="Return to the sanctuary to trade."
			elif p.dead:reason="Revive before using the merchant."
			elif selected_origin=="shop":
				if int(chosen.count)<=0:reason="Sold out until the next floor."
				elif p.inventory.gold<chosen.price:reason="Need %d more gold."%int(chosen.price-p.inventory.gold)
				elif chosen.slot!="" and p.bag.size()>=27:reason="Bag full. Store or sell an item."
			b.disabled=reason!=""
			if reason!="":wrapped_label(reason,Rect2(870,595,248,65),16)
	if inventory_feedback!="":wrapped_label(inventory_feedback,Rect2(125,653,670,35),16)
	label("QUICK USE  ·  Tonic restores 55 HP  /  Ration restores 35 hunger.    Storage and gear are lost when this adventure ends.",Vector2(125,681),13,TEAL)

func choose_way(way:String)->void:
	selected_way=way;selected_skill="";show_ways()

func choose_skill(id:String)->void:
	selected_skill=id;show_ways()

func show_ways()->void:
	if mode!="play":return
	modal="ways"
	var p:Dictionary=current_state().players[player_id]
	if selected_way=="":selected_way=p.job
	modal_base("THE WAYS · %d POINTS"%int(p.points),"Choose any Way. Each branch shows three ranks. Learn and equip at the sanctuary; hybrid builds stay unrestricted.")
	var index:=0
	for way in sim.data.jobs:
		var affinity:String="NATURAL · 2+" if way==p.job else ("RELATED · 3+" if way in sim.data.jobs[p.job].related else "CROSS WAY · 4+")
		var way_button:=button(way.to_upper()+"\n"+affinity,Rect2(120,225+index*47,205,42),choose_way.bind(way),selected_way==way)
		way_button.add_theme_font_size_override("font_size",12)
		index+=1
	var ids:Array=[]
	for id in sim.data.skills:
		if sim.data.skills[id].way==selected_way:ids.append(id)
	if not selected_skill in ids:selected_skill=ids[0]
	panel_at(Rect2(345,225,485,425))
	label(selected_way.to_upper()+"  ·  RANK PROGRESSION",Vector2(365,244),16,GOLD)
	var links:=WayLinks.new();links.position=Vector2(355,305);links.size=Vector2(470,330)
	links.active_rank=sim.rank_of(p,ids[0]);links.passive_rank=sim.rank_of(p,ids[1]);screen.add_child(links)
	for branch in ids.size():
		var id:String=ids[branch]
		var skill:Dictionary=sim.data.skills[id]
		label(skill.name+" · "+skill.type.to_upper(),Vector2(385,305+branch*165),14,TEAL)
		for rank_value in range(1,4):
			var owned:bool=sim.rank_of(p,id)>=rank_value
			button(("✓ " if owned else "")+str(rank_value),Rect2(420+(rank_value-1)*145,350+branch*165,66,66),choose_skill.bind(id),owned)
			label("LEARNED" if owned else ("NEXT" if sim.rank_of(p,id)+1==rank_value else "RANK "+str(rank_value-1)+" FIRST"),Vector2(417+(rank_value-1)*145,425+branch*165),10,TEAL if owned else MUTED)
	var skill:Dictionary=sim.data.skills[selected_skill]
	var rank_value:int=sim.rank_of(p,selected_skill)
	panel_at(Rect2(850,225,290,425))
	label(skill.name,Vector2(870,248),20,GOLD)
	var detail_text:String=skill.description+"\n\nRank %d / 3\n\n"%rank_value+("Cost: %d %s\nCooldown: %.1fs"%[skill.cost,skill.resource,skill.cooldown] if skill.type=="active" else "Passive · always applied")
	wrapped_label(detail_text,Rect2(870,292,250,200),16)
	var price:int=sim.skill_price(p,selected_skill)
	var buy:=button("MAX RANK" if rank_value==3 else "LEARN · %d POINTS"%price,Rect2(870,497,250,45),learn_skill.bind(selected_skill),true)
	buy.disabled=rank_value>=3 or p.points<price or current_state().room!=0
	if skill.type=="active" and rank_value>0:
		label("EQUIP TO ACTION SLOT",Vector2(870,560),12,TEAL)
		for i in range(4):
			var b:=button(str(i+1),Rect2(870+i*64,590,56,42),func():equip_skill(i+1,selected_skill);show_ways(),p.slots[i]==selected_skill)
			b.disabled=current_state().room!=0
	label("Unlocked combo recipes have their own codex. Way points develop skills; dungeon levels discover new attack chains.",Vector2(350,681),11,TEAL)

func wrapped_label(line:String,rect:Rect2,font_size:int)->Label:
	var result:=Label.new()
	result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	result.position=rect.position;result.size=rect.size
	result.add_theme_font_size_override("font_size",font_size)
	result.add_theme_color_override("font_color",MUTED)
	result.text=line
	screen.add_child(result)
	return result

func layout_metrics()->Dictionary:
	var view:Vector2=get_viewport_rect().size
	return MobileLayout.measure(view,safe_area_override if safe_area_override.x>=0 else MobileLayout.device_insets(view))

func apply_mobile_layout()->void:
	if not is_instance_valid(screen):return
	var layout:Dictionary=layout_metrics()
	applied_safe=layout.safe
	if mode=="play" and modal=="":
		screen.position=Vector2.ZERO;screen.scale=Vector2.ONE;screen.size=get_viewport_rect().size
	else:
		screen.position=layout.menu_origin;screen.scale=Vector2.ONE*layout.menu_scale;screen.size=Vector2(1280,800)
	queue_redraw()

func viewport_changed()->void:
	if mode=="play" and modal=="":build_hud()
	else:apply_mobile_layout()

func training_court()->void:
	if online:return
	sim.enter_room(1)
	var p:Dictionary=sim.state.players[player_id]
	for i in mini(3,sim.state.enemies.size()):
		sim.state.enemies[i].pos=p.pos+Vector2(240+i*85,(i-1)*75)
	visual_positions.clear();enemy_positions.clear()
	build_hud()
	show_notice("TRAINING · attacks spend energy. Fight, dodge, and watch your bars.")

func practice_sanctuary()->void:
	if online:return
	sim.enter_room(0);visual_positions.clear();enemy_positions.clear();build_hud()

func merchant()->void:
	bag_tab="shop";selected_item="";show_inventory()

func build_hud()->void:
	clear_ui()
	if mode!="play":return
	var metrics:Dictionary=layout_metrics()
	var safe:Rect2=metrics.safe
	var end:Vector2=safe.end
	if mobile:
		move_stick=TouchStick.new();move_stick.position=metrics.move.position;move_stick.size=metrics.move.size
		move_stick.radius=70*clampf(touch_scale,0.8,1.15);move_stick.control_opacity=touch_opacity
		move_stick.changed.connect(func(direction:Vector2,_engaged:bool):move_analog=direction)
		screen.add_child(move_stick)
		aim_stick=TouchStick.new();aim_stick.aim_stick=true;aim_stick.position=metrics.aim.position;aim_stick.size=metrics.aim.size
		aim_stick.radius=70*clampf(touch_scale,0.8,1.15);aim_stick.control_opacity=touch_opacity;aim_stick.tint=GOLD
		aim_stick.changed.connect(aim_changed);aim_stick.tapped.connect(queue_action.bind("combo"))
		screen.add_child(aim_stick)
	var p:Dictionary=current_state().players[player_id]
	last_hud_room=int(current_state().room)
	for i in range(4):
		var skill:String=p.slots[i]
		var titles:Dictionary={"cleave":"CRESCENT","volley":"VOLLEY","fireball":"CINDER","aegis":"AEGIS","rupture":"RUPTURE","nova":"NOVA","blink":"BLINK","mend":"MEND","summon":"SUMMON"}
		var b:=touch_button(titles.get(skill,"SKILL "+str(i+1)),"",Vector2(safe.get_center().x-162+i*82,end.y-92),74,queue_action.bind("skill"+str(i)))
		b.disabled_action=skill==""
		skill_buttons.append(b)
	touch_button("DODGE","",end-Vector2(316,100),88,queue_action.bind("dodge"),TEAL)
	touch_button("STRIKE","",end-Vector2(320,210),84,queue_action.bind("combo"),GOLD)
	heavy_button=touch_button("BURST","",end-Vector2(218,316),84,queue_action.bind("combo_h"),GOLD)
	touch_button("INTERACT","",end-Vector2(108,316),80,queue_action.bind("interact"),TEAL)
	touch_button("TONIC","",Vector2(safe.position.x+12,end.y-316),68,queue_action.bind("potion"),RED)
	touch_button("REST","",Vector2(safe.position.x+100,end.y-316),68,queue_action.bind("rest"),TEAL)
	touch_button("PING","",Vector2(safe.position.x+224,end.y-86),60,ping)
	var titles:Array=["WAYS","CHAINS","BAG","PAUSE"]
	var callbacks:Array=[show_ways,show_combos,show_inventory,show_pause]
	if online:titles.insert(3,"FRIENDS");callbacks.insert(3,show_friends)
	for i in titles.size():button(titles[i],Rect2(end.x-(titles.size()-i)*80,safe.position.y,74,48),callbacks[i])
	if not online:
		button("TRAIN" if current_state().room==0 else "SANCTUARY",Rect2(safe.position.x,safe.position.y+119,136,46),training_court if current_state().room==0 else practice_sanctuary)
		if current_state().room==0:button("MERCHANT",Rect2(safe.position.x+146,safe.position.y+119,136,46),merchant)
	apply_mobile_layout()

func gauge(pos:Vector2,width:float,value:float,color:Color)->void:
	draw_style_box(style(Color("08141e"),Color("35545a")),Rect2(pos,Vector2(width,11)))
	if value>0:draw_style_box(style(color,color.lightened(0.2)),Rect2(pos,Vector2(maxf(3,width*clampf(value,0,1)),11)))

func _draw()->void:
	var view:Vector2=get_viewport_rect().size
	if mode=="hub":
		var factor:float=maxf(view.x/art.get_width(),view.y/art.get_height())
		var size_value:Vector2=art.get_size()*factor
		draw_texture_rect(art,Rect2((view-size_value)*0.5,size_value),false)
		draw_rect(Rect2(0,0,view.x*0.48,view.y),Color(0.025,0.065,0.09,0.82))
		return
	if modal!="":return
	var s:Dictionary=current_state()
	if not s.players.has(player_id):return
	var p:Dictionary=s.players[player_id]
	var layout:Dictionary=layout_metrics()
	var safe:Rect2=layout.safe
	var origin:Vector2=safe.position
	var end:Vector2=safe.end
	var panel:Rect2=layout.player
	draw_style_box(style(Color("0c202d",0.95),Color("a68f61")),panel)
	var portrait:Texture2D=world.portrait_textures.get(p.job)
	if portrait!=null:draw_texture_rect(portrait,Rect2(origin+Vector2(6,10),Vector2(72,72)),false)
	write(origin+Vector2(88,23),p.job.to_upper()+"  ·  "+str(int(p.level)),15,GOLD)
	gauge(origin+Vector2(88,34),198,p.hp/sim.max_hp(p),RED)
	write(origin+Vector2(92,60),"HP %d / %d"%[int(p.hp),int(sim.max_hp(p))],12,IVORY)
	gauge(origin+Vector2(88,69),94,p.mana/sim.data.jobs[p.job].mana,Color("72b9df"))
	gauge(origin+Vector2(192,69),94,p.stamina/sim.data.jobs[p.job].stamina,TEAL)
	write(origin+Vector2(88,98),"MANA %d"%int(p.mana),11,Color("92c8e4"))
	write(origin+Vector2(192,98),"ENERGY %d"%int(p.stamina),11,TEAL)
	var center:Vector2=Vector2(safe.get_center().x,origin.y)
	var room_name:String=sim.data.rooms[s.room].name.to_upper()
	var room_width:float=font.get_string_size(room_name,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	write(center+Vector2(-room_width/2,27),room_name,17,GOLD)
	write(center+Vector2(-96,51),"FLOOR %02d  ·  %s"%[int(s.floor),"PARTY" if online else "TRAINING"],13,TEAL)
	for i in range(3):draw_arc(center+Vector2(-25+i*24,75),6,0,TAU,32,GOLD if i<int(s.seals) else MUTED,2,true)
	var map_box:Rect2=layout.map
	draw_style_box(style(Color("0c1d27",0.88),Color("a68f61",0.7)),map_box)
	for obstacle in sim.data.rooms[s.room].obstacles:
		draw_rect(Rect2(map_box.position+(Vector2(obstacle[0],obstacle[1])-SealSimulation.ARENA.position)/SealSimulation.ARENA.size*map_box.size,Vector2(obstacle[2],obstacle[3])/SealSimulation.ARENA.size*map_box.size),Color("63776e"))
	for enemy in s.enemies:draw_circle(map_box.position+(enemy.pos-SealSimulation.ARENA.position)/SealSimulation.ARENA.size*map_box.size,2,RED,true,-1,true)
	for ally in s.players.values():draw_circle(map_box.position+(ally.pos-SealSimulation.ARENA.position)/SealSimulation.ARENA.size*map_box.size,3,TEAL,true,-1,true)
	if s.get("wave_pending",false):write(map_box.position+Vector2(0,130),"NEXT WAVE  %.1fs"%float(s.wave_timer),13,RED)
	elif s.room>0:write(map_box.position+Vector2(0,130),"WAVE %d / %d"%[int(s.get("wave",1)),int(sim.data.rooms[s.room].waves)],13,GOLD)
	for boss in s.enemies:
		if boss.kind=="boss":
			write(Vector2(center.x-155,origin.y+114),"THE HOLLOW CHOIR · VOICE %d"%int(boss.phase),14,GOLD)
			gauge(Vector2(center.x-180,origin.y+126),360,boss.hp/boss.max_hp,RED)
	var line:String=notice if notice_time>0 else (s.log[-1] if s.log.size()>0 else "")
	if p.dead:line="FALLEN · a nearby ally can revive you with a Soul Thread."
	if line!="":
		var visible_line:String=line.left(78)
		var line_width:float=font.get_string_size(visible_line,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		var line_at:=Vector2(safe.get_center().x-line_width/2,origin.y+187)
		draw_style_box(style(Color("081925",0.85),Color("42605d",0.5)),Rect2(line_at-Vector2(12,22),Vector2(line_width+24,34)))
		write(line_at,visible_line,14,TEAL)
	if p.get("combo_step",0)>0 and float(p.get("combo_window",0))>0:
		var chain:String=MobileLanguage.pattern(p.get("combo_chain",""))
		var at:=Vector2(safe.get_center().x-180,end.y-179)
		write(at,chain,18,GOLD)
		gauge(at+Vector2(0,12),320,float(p.combo_window)/float(sim.data.combos[p.job].window),GOLD)
	if aim_engaged:
		var at:Vector2=visual_pos(player_id,p.pos)+world.position
		draw_line(at+aim_analog*45,at+aim_analog*145,Color(GOLD,0.5),2,true)
		draw_arc(at+aim_analog*145,10,0,TAU,48,GOLD,1.5,true)

func show_online()->void:
	if net.is_signed_in():show_party_lobby()
	else:show_signin()

func show_signin()->void:
	modal="signin";clear_ui()
	signin_view=SigninScreen.new();screen.add_child(signin_view)
	signin_view.login_requested.connect(account_login)
	signin_view.guest_requested.connect(account_guest)
	signin_view.register_requested.connect(account_register)
	signin_view.back_requested.connect(close_modal)

func account_login(email:String,password:String)->void:
	if auth_busy:return
	auth_busy=true;signin_view.set_status("Signing in…",true)
	var ok:bool=await net.sign_in(email,password)
	auth_busy=false
	if ok and modal=="signin":show_party_lobby()
	elif is_instance_valid(signin_view):signin_view.set_status(notice,false)

func account_guest()->void:
	if auth_busy:return
	auth_busy=true;signin_view.set_status("Preparing your guest account…",true)
	var ok:bool=await net.play_guest()
	auth_busy=false
	if ok and modal=="signin":show_party_lobby()
	elif is_instance_valid(signin_view):signin_view.set_status(notice,false)

func account_register(name:String,email:String,password:String)->void:
	if auth_busy:return
	auth_busy=true;signin_view.set_status("Creating your account…",true)
	var ok:bool=await net.register_account(name,email,password)
	auth_busy=false
	if ok and modal=="signin":show_party_lobby()
	elif is_instance_valid(signin_view):signin_view.set_status(notice,false)

func show_party_lobby()->void:
	if not net.is_signed_in():show_signin();return
	modal="party_lobby";clear_ui()
	lobby_view=PartyLobby.new();lobby_view.selected_job=selected_job;lobby_view.safe_area_override=safe_area_override;gui.add_child(lobby_view)
	lobby_view.new_expedition.connect(func(job:String):begin_expedition(job,""))
	lobby_view.resume_expedition.connect(resume_online)
	lobby_view.invite_friend.connect(invite_friend)
	lobby_view.join_invite.connect(join_friend_invite)
	lobby_view.decline_invite.connect(dismiss_friend_invite)
	lobby_view.friend_action.connect(party_friend_action)
	lobby_view.search_requested.connect(party_search)
	lobby_view.refresh_requested.connect(refresh_party_lobby)
	lobby_view.sign_out_requested.connect(account_sign_out)
	lobby_view.close_requested.connect(close_modal)
	lobby_refresh_clock=0.0
	update_party_model()
	refresh_party_lobby()

func update_party_model()->void:
	if not is_instance_valid(lobby_view):return
	var active:bool=online and net.welcomed and not snapshot.is_empty()
	lobby_model.display_name=net.display_name;lobby_model.friend_code=net.friend_code
	lobby_model.active_adventure=net.adventure if active else ""
	lobby_model.in_sanctuary=not active or int(snapshot.get("room",0))==0
	lobby_model.selected_job=lobby_view.selected_job
	lobby_view.set_data(lobby_model)

func refresh_party_lobby()->void:
	if lobby_refresh_busy or modal!="party_lobby" or not is_instance_valid(lobby_view):return
	lobby_refresh_busy=true
	var generation:int=lobby_generation
	var owner:String=net.token
	var social:Dictionary=await net.social()
	var adventures:Array=await net.fetch_adventures()
	if generation!=lobby_generation or owner!=net.token:return
	lobby_refresh_busy=false
	if modal!="party_lobby" or not is_instance_valid(lobby_view):return
	if not social.is_empty():lobby_model.friends=social.get("friends",[]);lobby_model.invites=social.get("invites",[])
	lobby_model.adventures=adventures
	update_party_model()

func party_search(query:String)->void:
	var generation:int=lobby_generation
	search_generation+=1;var search:int=search_generation
	lobby_view.set_status("Finding friends…",true)
	var results:Array=await net.search_players(query)
	if generation!=lobby_generation or search!=search_generation or not is_instance_valid(lobby_view):return
	lobby_model.search_results=results;update_party_model();lobby_view.set_status("Tap Add friend to send a request.",false)

func party_friend_action(action:String,id:String)->void:
	if not is_instance_valid(lobby_view):return
	var generation:int=lobby_generation
	lobby_view.set_status("Updating your friends…",true)
	var response:Dictionary=await net.social(action,id)
	if generation!=lobby_generation or not is_instance_valid(lobby_view):return
	lobby_view.set_status("Friend request sent." if action=="request" and response.get("ok",false) else ("Friends updated." if response.get("ok",false) else notice),false)
	lobby_model.erase("search_results");refresh_party_lobby()

func invite_friend(id:String)->void:
	if not net.is_signed_in():show_signin();return
	if online and net.welcomed and not snapshot.is_empty():
		if int(snapshot.room)!=0:lobby_view.set_status("Return to the sanctuary to invite friends.");return
		lobby_view.set_status("Sending invitation…",true)
		var response:Dictionary=await net.social("invite",id,net.adventure)
		if is_instance_valid(lobby_view):lobby_view.set_status("Invitation sent. Your friend can tap Join in their Invites tab." if response.get("ok",false) else notice,false)
		return
	pending_friend_invite=id
	var job:String=lobby_view.selected_job if is_instance_valid(lobby_view) else selected_job
	begin_expedition(job,"")

func begin_expedition(job:String,id:String)->void:
	selected_job=job;net.close();online=true;mode="hub";snapshot.clear();history.clear();waiting_for_state=false
	if is_instance_valid(lobby_view):lobby_view.set_status("Preparing your party…",true)
	var error:Error=net.connect_online(job,id)
	if error!=OK:pending_friend_invite="";show_notice("Could not join the party. Please try again.")

func resume_online(id:String)->void:
	begin_expedition(lobby_view.selected_job if is_instance_valid(lobby_view) else selected_job,id)

func join_friend_invite(id:String)->void:
	for invitation in lobby_model.get("invites",[]):
		if str(invitation.adventure)==id:pending_join_invite={"sender":str(invitation.sender),"adventure":id};break
	begin_expedition(lobby_view.selected_job if is_instance_valid(lobby_view) else selected_job,id)

func dismiss_friend_invite(sender:String,id:String)->void:
	await net.social("dismiss",sender,id)
	refresh_party_lobby()

func finish_party_arrival()->void:
	if not pending_join_invite.is_empty():
		var invitation:Dictionary=pending_join_invite.duplicate();pending_join_invite.clear()
		await net.social("dismiss",invitation.sender,invitation.adventure)
	if pending_friend_invite=="":return
	var friend:String=pending_friend_invite;pending_friend_invite=""
	var owner:String=net.token
	var generation:int=lobby_generation
	var response:Dictionary=await net.social("invite",friend,net.adventure)
	if owner!=net.token or generation!=lobby_generation:return
	show_party_lobby()
	if is_instance_valid(lobby_view):lobby_view.set_status("Invitation sent. Your friend can tap Join in their Invites tab." if response.get("ok",false) else notice,false)

func account_sign_out()->void:
	if is_instance_valid(lobby_view):lobby_view.set_status("Signing out…",true)
	online=false;mode="hub";snapshot.clear();history.clear();pending_friend_invite="";pending_join_invite.clear()
	await net.sign_out()
	lobby_model={"friends":[],"invites":[],"adventures":[]}
	show_signin()

func show_friends()->void:
	show_online()
