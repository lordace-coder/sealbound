extends SceneTree
var failures:=0
func _initialize()->void:run.call_deferred()
func check(ok:bool,title:String)->void:
	if ok:print("PASS ",title)
	else:failures+=1;push_error(title)
func run()->void:
	for shape in [[Vector2i(1280,720),Vector4.ZERO],[Vector2i(1600,720),Vector4(48,0,0,24)],[Vector2i(1280,960),Vector4(0,24,0,20)]]:
		var viewport:=SubViewport.new();viewport.size=shape[0];root.add_child(viewport)
		var game=load("res://main.tscn").instantiate();game.safe_area_override=shape[1];viewport.add_child(game)
		game.show_jobs();await process_frame;await process_frame;await process_frame
		var picker:HeroSelect=game.hero_view
		check(picker._grid.get_child_count()==9,"Nine heroes appear at "+str(shape[0]))
		var active:=0;var contained:=true
		for card in picker._grid.get_children():
			var button:Button=card.find_child("Select_*",true,false)
			if button!=null and not button.disabled:active+=1
			var rect:Rect2=card.get_global_rect()
			if rect.position.x<picker._scroll.global_position.x-1 or rect.end.x>picker._scroll.get_global_rect().end.x+1:contained=false
		check(active==3,"Only implemented heroes are selectable")
		check(contained and game.layout_metrics().safe.grow(1).encloses(picker._scroll.get_global_rect()),"Hero grid stays inside safe viewport")
		picker._scroll.scroll_vertical=100000;await process_frame
		var last:Control=picker._grid.get_child(8)
		check(last.get_global_rect().end.y<=picker._scroll.get_global_rect().end.y+2,"Last hero can be reached by scrolling")
		game.show_signin();await process_frame
		check(not is_instance_valid(game.hero_view) and game.signin_view.fields.size()==2,"Normal sign-in has only email and password")
		game.close_modal();viewport.queue_free();await process_frame
	print("HERO_LAYOUT_TEST_FAILURES=",failures);quit(1 if failures else 0)
