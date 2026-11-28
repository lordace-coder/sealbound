extends SceneTree
func _initialize()->void:run.call_deferred()
func run()->void:
	var viewport:=SubViewport.new();viewport.size=Vector2i(1600,720);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var splash:=LaunchScreen.new();viewport.add_child(splash);splash.size=viewport.size;splash.start(true)
	var done:Array=[false];splash.finished.connect(func():done[0]=true)
	await create_timer(0.3).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		viewport.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/launch.png"))
	await create_timer(1.0).timeout
	if not done[0]:push_error("Launch screen did not finish");quit(1);return
	print("PASS Responsive launch screen completes without a loading delay")
	quit()
