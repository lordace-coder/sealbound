class_name DungeonView
extends Node2D
const TEAL = Color("69dfc2")
const GOLD = Color("d5b777")
const RED = Color("f07868")
const INK = Color("0c1620")
var game: Node
var light: PointLight2D
var shade: CanvasModulate
var occluders: Array = []
var room_cached := -1
var tiles:DungeonTiles
var actor_nodes:Dictionary={}
var animation_textures:Dictionary={}
var enemy_animation_texture:Texture2D
var font: Font = ThemeDB.fallback_font
var player_textures: Dictionary = {}
var portrait_textures: Dictionary = {}
var last_player_pos: Dictionary = {}
var locomotion: Dictionary = {}

func _ready() -> void:
	for job in ["Warrior","Archer","Mage"]:
		var portrait_path:String="res://assets/portrait-"+job.to_lower()+".png"
		if ResourceLoader.exists(portrait_path):
			portrait_textures[job]=load(portrait_path)
		var path: String = "res://assets/"+job.to_lower()+".png"
		if ResourceLoader.exists(path) and not ResourceLoader.exists("res://assets/"+job.to_lower()+"-frames.png"):
			player_textures[job]=load(path)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	tiles=DungeonTiles.new()
	tiles.z_index=-2
	add_child(tiles)
	for job in ["Warrior","Archer","Mage"]:
		var path:String="res://assets/"+job.to_lower()+"-frames.png"
		if ResourceLoader.exists(path):animation_textures[job]=load(path)
	if ResourceLoader.exists("res://assets/enemy-frames.png"):enemy_animation_texture=load("res://assets/enemy-frames.png")
	shade = CanvasModulate.new()
	add_child(shade)
	var gradient := Gradient.new()
	gradient.set_color(0,Color(1,1,1,1))
	gradient.set_color(1,Color(1,1,1,0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.width = 512
	tex.height = 512
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5,0.5)
	tex.fill_to = Vector2(0.5,1)
	light = PointLight2D.new()
	light.texture = tex
	light.color = Color("8ce6ce")
	light.energy = 1.4
	light.texture_scale = 1.25
	light.shadow_enabled = true
	light.range_layer_min=-1
	light.range_layer_max=-1
	add_child(light)

func _process(dt: float) -> void:
	visible = game.mode == "play"
	if not visible:
		return
	var s: Dictionary = game.current_state()
	var p: Dictionary = s.players.get(game.player_id,{})
	for actor in s.players.values():
		var last:Vector2=last_player_pos.get(actor.id,actor.pos)
		var distance:float=last.distance_to(actor.pos)
		locomotion[actor.id]=float(locomotion.get(actor.id,0.0))+minf(distance,20)*0.12
		last_player_pos[actor.id]=actor.pos
	var focus:Vector2=game.visual_pos(game.player_id,p.get("pos",Vector2(240,850)))
	var view:Vector2=get_viewport_rect().size
	var half:Vector2=view*0.5
	position=half-focus.clamp(SealSimulation.ARENA.position+half,SealSimulation.ARENA.end-half)
	light.visible = s.room == 2
	light.position = game.visual_pos(game.player_id,p.get("pos",Vector2(1240,850)))
	light.texture_scale = 1.0 if game.low_lighting else 1.25
	shade.color = Color(0.14,0.2,0.27) if s.room == 2 else Color.WHITE
	if room_cached != s.room:
		room_cached = s.room
		tiles.build(s.room,game.sim.data.rooms[s.room].obstacles)
		for o in occluders:
			o.queue_free()
		occluders.clear()
		for rect in game.sim.data.rooms[s.room].obstacles:
			var occ := LightOccluder2D.new()
			var poly := OccluderPolygon2D.new()
			poly.polygon = PackedVector2Array([Vector2(rect[0],rect[1]),Vector2(rect[0]+rect[2],rect[1]),Vector2(rect[0]+rect[2],rect[1]+rect[3]),Vector2(rect[0],rect[1]+rect[3])])
			occ.occluder = poly
			add_child(occ)
			occluders.append(occ)
	update_animated_actors(s)
	queue_redraw()

func text(pos: Vector2, line: String, size: int, color: Color) -> void:
	draw_string(font,pos,line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw() -> void:
	if game == null or game.mode != "play":
		return
	var s: Dictionary = game.current_state()
	var room: Dictionary = game.sim.data.rooms[s.room]
	draw_rect(SealSimulation.ARENA,Color("8b805e"),false,7)
	draw_rect(SealSimulation.ARENA.grow(-10),Color("163b43"),false,12)
	# Processional etchings and water sluices.
	for x in [270,640,1010]:
		draw_arc(Vector2(x,430),75,0,TAU,48,Color("35454a"),1)
		draw_circle(Vector2(x,430),4,GOLD * Color(1,1,1,0.5))
	for x in [165,1115]:
		for y in [208,645]:
			draw_circle(Vector2(x,y),20,Color("101b25"))
			draw_circle(Vector2(x,y),13,Color("53756a"))
			draw_circle(Vector2(x,y),5,TEAL)
			draw_line(Vector2(x-12,y),Vector2(x+12,y),GOLD,2)
	if s.room == 0:
		draw_circle(Vector2(1240,850),85,Color("263c39"))
		draw_arc(Vector2(1240,850),80,0,TAU,64,GOLD,2)
		for i in range(8):
			var a := i * TAU / 8.0
			draw_line(Vector2(1240,850)+Vector2.from_angle(a)*91,Vector2(1240,850)+Vector2.from_angle(a)*99,GOLD,2)
		draw_circle(Vector2(1240,850),18,Color("d59355"))
		draw_circle(Vector2(1240,850),9,Color("ffe6a9"))
		text(Vector2(1140,965),"EMBER  /  HEAL & BARTER",14,GOLD)
	if room.type == "boss":
		for radius in [125,190,265]:
			draw_arc(Vector2(1840,850),radius,0,TAU,80,Color("4f4b41"),1)
		for i in range(12):
			var dir := Vector2.from_angle(i * TAU / 12)
			draw_line(Vector2(1840,850)+dir*248,Vector2(1840,850)+dir*268,GOLD * Color(1,1,1,0.5),2)
	# Cached wall tiles exactly match the authoritative 128-unit obstacle grid.
	# Exits are explicit, shared transitions validated by simulation.
	if s.room in s.cleared:
		draw_rect(Rect2(2405,785,35,120),TEAL * Color(1,1,1,0.22))
		draw_line(Vector2(2420,800),Vector2(2420,890),TEAL,4)
		text(Vector2(2320,770),"ASCEND" if s.room == 4 else "EXIT",13,TEAL)
	if s.room > 0 and s.enemies.is_empty():
		draw_line(Vector2(90,810),Vector2(90,890),GOLD,4)
		text(Vector2(95,790),"RETURN",13,GOLD)
	for loot in s.loot:
		var at: Vector2 = loot.pos
		var color := GOLD if loot.kind in ["gold","chest"] else TEAL
		draw_arc(at,18,0,TAU,24,Color(color,0.3),1)
		if loot.kind == "chest":
			draw_rect(Rect2(at-Vector2(16,12),Vector2(32,24)),Color("705d3e"))
			draw_rect(Rect2(at-Vector2(16,12),Vector2(32,24)),GOLD,false,2)
			draw_line(at-Vector2(0,12),at+Vector2(0,12),GOLD,3)
		else:
			draw_colored_polygon(PackedVector2Array([at+Vector2(0,-7),at+Vector2(6,0),at+Vector2(0,7),at+Vector2(-6,0)]),color)
	for z in s.zones:
		var color := RED if z.owner == "enemy" else TEAL
		var progress: float = 1 - z.delay / maxf(0.01,z.total)
		if z.inner > 0:
			draw_arc(z.pos,(z.radius+z.inner)*0.5,0,TAU,80,Color(color,0.12 + progress*0.12),z.radius-z.inner)
			draw_arc(z.pos,z.inner,0,TAU,64,color,2)
		else:
			draw_circle(z.pos,z.radius,Color(color,0.09 + progress*0.14))
		draw_arc(z.pos,z.radius,0,TAU,64,color,2)
		draw_arc(z.pos,z.radius*0.96,-PI/2,-PI/2 + TAU*progress,64,color,4)
	for enemy in s.enemies:
		draw_enemy(enemy)
	for p in s.players.values():
		if p.online:
			draw_player(p)
	for summon in s.summons:
		draw_circle(summon.pos,13,Color(TEAL,0.15))
		draw_circle(summon.pos,6,TEAL)
		draw_arc(summon.pos,18,0,TAU,20,GOLD,1)
	for projectile in s.shots:
		var color := RED if projectile.owner == "enemy" else (GOLD if projectile.blast > 0 else TEAL)
		draw_line(projectile.pos-projectile.velocity.normalized()*17,projectile.pos,color,3)
		draw_circle(projectile.pos,7 if projectile.blast > 0 else 4,color)
	var count := 0
	for effect in s.effects:
		count += 1
		if count > game.effect_limit:
			break
		var ratio: float = effect.life / effect.total
		var color := RED if effect.kind in ["danger","hit"] else (GOLD if effect.kind == "damage" else TEAL)
		if effect.label != "":
			text(effect.pos + Vector2(-10,-25-(1-ratio)*25),effect.label,17,Color(color,ratio))
		else:
			draw_arc(effect.pos,effect.radius*(1-ratio*0.6),0,TAU,36,Color(color,ratio*0.7),2)

func draw_player(p: Dictionary) -> void:
	var at: Vector2 = game.visual_pos(p.id,p.pos)
	var color := Color(game.sim.data.jobs[p.job].color)
	if p.dead:
		draw_line(at-Vector2(13,13),at+Vector2(13,13),RED,4)
		draw_line(at+Vector2(-13,13),at+Vector2(13,-13),RED,4)
		text(at+Vector2(-30,32),"FALLEN",12,RED)
		return
	draw_circle(at+Vector2(0,8),20,Color(0,0,0,0.35))
	if p.id == game.player_id:
		draw_arc(at,27,0,TAU,40,Color(TEAL,0.5),1)
	if p.dodge > 0:
		draw_circle(at,26,Color(TEAL,0.22))
	if p.shield > 0:
		draw_arc(at,32,0,TAU,40,GOLD,2)
	var dir: Vector2 = p.aim
	var side := dir.orthogonal()
	# Compact overhead hood, shoulders, cloak and weapon attachment.
	if not player_textures.has(p.job) and not animation_textures.has(p.job):
		var body := PackedVector2Array([at+dir*10+side*13,at-dir*17+side*17,at-dir*12,at-dir*17-side*17,at+dir*10-side*13])
		draw_colored_polygon(body,color.darkened(0.35))
		draw_line(at+side*13,at-side*13,color,7)
		draw_circle(at,10,color)
		draw_circle(at+dir*4,6,INK)
		draw_line(at+dir*8-side*3,at+dir*8+side*3,TEAL,2)
	var hand := at+side*15+dir*7
	if player_textures.has(p.job) or animation_textures.has(p.job):
		if not animation_textures.has(p.job):draw_player_sprite(p,at,dir)
		if p.rest:
			text(at+Vector2(-30,-56),"BREATHING",10,TEAL)
		if p.revive>0:
			draw_arc(at,46,-PI/2,-PI/2+TAU*p.revive/3,40,TEAL,4)
		if p.id!=game.player_id:
			text(at+Vector2(-25,-53),p.job,11,color)
			bar(at+Vector2(-22,-46),Vector2(44,3),p.hp/game.sim.max_hp(p),TEAL)
		return
	if p.job == "Warrior":
		draw_line(hand-dir*7,hand+dir*26,GOLD,5)
		draw_line(hand+dir*6-side*6,hand+dir*6+side*6,GOLD,3)
		draw_line(hand+dir*10,hand+dir*31,Color("e9efda"),4)
	elif p.job == "Archer":
		draw_arc(at+dir*16,20,dir.angle()-PI*0.46,dir.angle()+PI*0.46,20,GOLD,3)
		draw_line(at+dir*18-side*20,at+dir*18+side*20,Color("c7d4bf"),1)
	else:
		draw_line(hand-dir*14,hand+dir*22,GOLD,4)
		draw_circle(hand+dir*23,7,TEAL)
	if p.hit_flash > 0 and not game.reduced_flashes:
		draw_arc(at,23,0,TAU,24,RED,3)
	if p.rest:
		text(at+Vector2(-38,-42),"BREATHING",11,TEAL)
	if p.revive > 0:
		draw_arc(at,38,-PI/2,-PI/2+TAU*p.revive/3,40,TEAL,4)
	if p.id != game.player_id:
		text(at+Vector2(-25,-35),p.job,12,color)
		bar(at+Vector2(-22,-28),Vector2(44,3),p.hp/game.sim.max_hp(p),TEAL)

func draw_player_sprite(p:Dictionary,at:Vector2,dir:Vector2)->void:
	var texture:Texture2D=player_textures[p.job]
	var stride:float=locomotion.get(p.id,0.0)
	var moving:bool=Vector2(last_player_pos.get(p.id,p.pos)).distance_to(at)>1
	var bob:float=sin(stride*2)*1.6 if moving else sin(game.clock*2)*0.5
	var angle:float=dir.angle()
	var recoil:float=clampf(p.attack_cd/0.5,0,1)*3
	var lean:float=sin(stride)*0.025
	# One normalized overhead sprite, rotated around the torso/weapon pivot.
	draw_set_transform(at+Vector2(0,bob)-dir*recoil,angle+lean,Vector2.ONE)
	var size_value:=Vector2(116,116*float(texture.get_height())/float(texture.get_width()))
	var pivot:=size_value*Vector2(0.39,0.51)
	if p.dodge>0:
		draw_texture_rect(texture,Rect2(-pivot-Vector2(10,0),size_value),false,Color(0.4,1,0.9,0.25))
	draw_texture_rect(texture,Rect2(-pivot,size_value),false)
	draw_set_transform(Vector2.ZERO)
	if p.attack_cd>0.28 and p.job=="Warrior":
		draw_arc(at,47,angle-0.8,angle+0.8,20,Color(TEAL,0.65),5)

func draw_enemy(e: Dictionary) -> void:
	var at: Vector2 = game.enemy_visual(e.id,e.pos)
	var color := Color(game.sim.data.monsters[e.kind].color)
	if e.flash > 0 and not game.reduced_flashes:
		color = Color("fff0dd")
	draw_circle(at+Vector2(0,10),32 if e.kind == "elite" else 21,Color(0,0,0,0.3))
	if enemy_animation_texture!=null:
		if e.kind!="boss":bar(at+Vector2(-22,-39),Vector2(44,5),e.hp/e.max_hp,RED)
		return
	match e.kind:
		"boss":
			draw_circle(at,72,Color("0c1b24"))
			draw_arc(at,70,0,TAU,64,GOLD,2)
			var body := PackedVector2Array([at+Vector2(-25,-42),at+Vector2(25,-42),at+Vector2(39,24),at+Vector2(57,41),at+Vector2(-57,41),at+Vector2(-39,24)])
			draw_colored_polygon(body,color.darkened(0.25))
			draw_polyline(PackedVector2Array([at+Vector2(-25,-42),at+Vector2(-39,24),at+Vector2(-57,41),at+Vector2(57,41),at+Vector2(39,24),at+Vector2(25,-42)]),color,4)
			draw_line(at+Vector2(0,-34),at+Vector2(0,32),GOLD,2)
			draw_circle(at+Vector2(0,10),16,TEAL)
			for side in [-1,1]:
				draw_polyline(PackedVector2Array([at+Vector2(side*22,-32),at+Vector2(side*45,-62),at+Vector2(side*42,-88)]),GOLD,6)
				draw_line(at+Vector2(side*43,-64),at+Vector2(side*65,-76),GOLD,4)
				draw_colored_polygon(PackedVector2Array([at+Vector2(side*33,-7),at+Vector2(side*91,38),at+Vector2(side*72,26),at+Vector2(side*99,61),at+Vector2(side*37,25)]),Color("bbbea9"))
			if e.phase >= 2:
				draw_line(at+Vector2(-20,-32),at+Vector2(10,27),TEAL,3)
			if e.phase == 3:
				draw_arc(at,85,0,TAU,64,RED,3)
		"moth":
			for side in [-1,1]:
				draw_colored_polygon(PackedVector2Array([at,at+Vector2(side*28,-19),at+Vector2(side*23,14),at+Vector2(side*8,19)]),color.darkened(0.2))
			draw_circle(at,7,color)
			draw_circle(at,3,RED)
		"skulk":
			draw_colored_polygon(PackedVector2Array([at+Vector2(0,-21),at+Vector2(19,12),at+Vector2(0,4),at+Vector2(-19,12)]),color)
			draw_line(at+Vector2(-18,6),at+Vector2(-27,19),GOLD,3)
			draw_circle(at+Vector2(0,-3),4,RED)
		_:
			var radius := 27 if e.kind == "elite" else 18
			draw_circle(at,radius,color.darkened(0.4))
			draw_arc(at,radius-2,PI,TAU,20,color,6)
			draw_line(at+Vector2(-8,-3),at+Vector2(8,-3),RED,3)
			if e.kind == "elite":
				draw_line(at+Vector2(25,-25),at+Vector2(25,25),GOLD,6)
				draw_arc(at+Vector2(25,-24),17,PI,TAU,20,GOLD,5)
	if e.kind != "boss":
		bar(at+Vector2(-22,-34),Vector2(44,4),e.hp/e.max_hp,RED)

func bar(pos: Vector2, size: Vector2, value: float, color: Color) -> void:
	draw_rect(Rect2(pos,size),INK)
	draw_rect(Rect2(pos,Vector2(size.x*clampf(value,0,1),size.y)),color)

func update_animated_actors(s:Dictionary)->void:
	var alive:Array=[]
	for p in s.players.values():
		if not animation_textures.has(p.job):continue
		var key:String="player_"+p.id;alive.append(key)
		if not actor_nodes.has(key):
			var actor:=ActorAnimation.new();actor.configure_player(animation_textures[p.job]);actor.z_index=2;add_child(actor);actor_nodes[key]=actor
		actor_nodes[key].update_player(p,game.visual_pos(p.id,p.pos),game.clock)
	if enemy_animation_texture!=null:
		for e in s.enemies:
			var key:String="enemy_"+str(e.id);alive.append(key)
			if not actor_nodes.has(key):
				var actor:=ActorAnimation.new();actor.configure_enemy(enemy_animation_texture,["husk","skulk","moth","elite","boss"].find(e.kind),180 if e.kind=="boss" else (110 if e.kind=="elite" else 84));actor.z_index=1;add_child(actor);actor_nodes[key]=actor
			var target:Vector2=Vector2(e.get("memory",e.pos+Vector2.RIGHT))
			actor_nodes[key].update_enemy(e,game.enemy_visual(e.id,e.pos),game.clock,target)
	for key in actor_nodes.keys():
		if not key in alive:actor_nodes[key].queue_free();actor_nodes.erase(key)
