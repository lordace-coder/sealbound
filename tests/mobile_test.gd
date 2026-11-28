extends SceneTree
var failures:=0
func check(value:bool,title:String)->void:
	if value:print("PASS ",title)
	else:failures+=1;push_error(title)
func _initialize()->void:run.call_deferred()
func run()->void:
	for job in ["Warrior","Archer","Mage"]:
		var s:=SealSimulation.new();s.add_player("a",job)
		var p:Dictionary=s.state.players.a
		var resource:String="mana" if job=="Mage" else "stamina"
		var initial:float=p[resource]
		s.basic_attack(p,false)
		check(p[resource]<initial,job+" normal attack drains its visible resource")
		var spent:float=p[resource];s.tick(0.1)
		check(p[resource]==spent,job+" recovery waits after an attack")
	var s:=SealSimulation.new();s.add_player("a","Warrior");s.enter_room(1)
	var p:Dictionary=s.state.players.a
	var e:Dictionary=s.state.enemies[0];e.pos=p.pos+Vector2(45,0);e.cooldown=0
	var hp:float=p.hp;s.update_enemies(0.01);s.update_zones(0.35)
	check(p.hp<hp,"Standing in a fast enemy strike reduces the health bar")
	check(MobileLanguage.pattern("LLH")=="Strike  ›  Strike  ›  Burst","Combo instructions use touch actions")
	for shape in [[Vector2i(1280,720),Vector4.ZERO,"phone"],[Vector2i(1600,720),Vector4(48,0,0,24),"wide-phone"],[Vector2i(1280,960),Vector4(0,24,0,20),"tablet"]]:
		var viewport:=SubViewport.new();viewport.size=shape[0];viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;viewport.world_2d=World2D.new();root.add_child(viewport)
		var game=load("res://main.tscn").instantiate();game.safe_area_override=shape[1];viewport.add_child(game)
		await process_frame
		game.start_as("Warrior")
		await process_frame
		var safe:Rect2=game.layout_metrics().safe
		var controls_inside:=true
		for child in game.screen.get_children():
			if child is Button or child is TouchAction or child is TouchStick:
				if not safe.grow(1).encloses(child.get_global_rect()):controls_inside=false;push_error("Clipped "+str(child)+" "+str(child.get_global_rect()))
		check(controls_inside,shape[2]+" HUD controls stay inside the safe viewport")
		var local:Dictionary=game.sim.state.players.solo
		check(local.inventory.gold==200,shape[2]+" training wallet can afford supplies")
		game.inventory_tab("shop");game.inventory_select("potion","shop")
		game.inventory_action("buy","potion",1)
		check(local.inventory.potion==4 and local.inventory.gold==190,shape[2]+" actual merchant UI completes a purchase")
		await process_frame
		var menus_inside:=true
		for child in game.screen.get_children():
			if child is Button and not safe.grow(1).encloses(child.get_global_rect()):menus_inside=false
		check(menus_inside,shape[2]+" shop buttons fit the safe viewport")
		game.close_modal();game.training_court()
		await create_timer(0.15).timeout
		check(game.world.tiles.build_count<=2 and game.world.tiles.floor_layer.get_used_cells().size()==35,"Cached tile layers build only on room changes")
		check(game.world.tiles.wall_layer.map_to_local(Vector2i(5,3))+game.world.tiles.wall_layer.position==Vector2(704,448),"Wall tile centers match authoritative obstacle footprints")
		var actor:ActorAnimation=game.world.actor_nodes.get("player_solo")
		check(actor!=null and actor.sprite_frames.get_frame_count("attack")==4 and actor.sprite_frames.get_frame_count("run")==4,shape[2]+" uses real player animation frames")
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			viewport.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/mobile-"+shape[2]+".png"))
		viewport.queue_free();await process_frame
	print("MOBILE_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
