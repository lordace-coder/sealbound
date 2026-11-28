extends SceneTree
func _initialize()->void:run.call_deferred()
func run()->void:
	create_timer(8).timeout.connect(func():push_error("VFX smoke timeout");quit(1))
	var game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame
	game.start_as("Mage")
	var s:SealSimulation=game.sim
	var at:Vector2=s.state.players.solo.pos
	s.add_player("archer","Archer")
	s.shot(at+Vector2(45,0),Vector2(360,0),10,"solo",80,0)
	s.shot(at+Vector2(45,25),Vector2(500,0),10,"archer",0,0)
	s.shot(at+Vector2(45,-25),Vector2(250,0),10,"enemy",0,0)
	s.zone(at+Vector2(140,0),70,0.8,0,"enemy","danger")
	s.zone(at+Vector2(250,0),130,0.8,0,"enemy","ring",70)
	s.zone(at+Vector2(0,100),70,0.8,0,"solo","magic")
	s.state.summons.append({"pos":at+Vector2(-40,0),"owner":"solo","life":3.0,"power":1.0,"cd":1.0})
	for kind in ["slash","heal","dash","hit","damage","magic"]:s.fx(at,kind,1.0,85,"12" if kind=="damage" else "")
	await create_timer(0.25).timeout
	game.reduced_flashes=true
	await create_timer(0.15).timeout
	print("VFX_SMOKE_COMPLETE")
	quit()
