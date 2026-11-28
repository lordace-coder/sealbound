extends SceneTree
func _initialize()->void:run.call_deferred()
func run()->void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await create_timer(0.2).timeout
	game.start_as("Mage")
	var p:Dictionary=game.sim.state.players.solo
	p.inventory.gold=150
	for slot in ["weapon","armor","charm"]:
		p.bag.append(InventorySystem.new_item(game.sim,slot,6 if slot!="armor" else 0,0.06 if slot=="armor" else 0,"Choir-forged "+slot,"rare",12))
	for tab in ["bag","vault","shop"]:
		game.inventory_tab(tab)
		if tab=="bag":game.inventory_select(p.bag[0].id,"bag")
		if tab=="shop":game.inventory_select("potion","shop")
		await create_timer(0.12).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/"+tab+".png"))
	game.show_ways()
	await create_timer(0.12).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/ways.png"))
	print("MENU_RENDER_COMPLETE")
	quit()
