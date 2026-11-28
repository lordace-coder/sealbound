extends SceneTree
func _initialize()->void:
	run.call_deferred()

func run()->void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await create_timer(0.4).timeout
	game.start_as("Mage")
	for entry in [[1,"combat"],[2,"darkness"],[4,"boss"]]:
		game.sim.enter_room(entry[0])
		game.sim.state.players.solo.pos=Vector2(1450,850)
		game.visual_positions.clear()
		game.show_notice("QA capture · "+entry[1])
		await create_timer(0.25).timeout
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		var target:=ProjectSettings.globalize_path("res://evidence/"+entry[1]+".png")
		DirAccess.make_dir_recursive_absolute(target.get_base_dir())
		image.save_png(target)
		print("CAPTURE ",target)
	quit()
