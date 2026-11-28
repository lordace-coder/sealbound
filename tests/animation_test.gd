extends SceneTree
var failures:=0
func check(value:bool,title:String)->void:
	if value:print("PASS ",title)
	else:failures+=1;push_error(title)
func _initialize()->void:run.call_deferred()
func run()->void:
	for job in ["warrior","archer","mage"]:
		var actor:=ActorAnimation.new();actor.configure_player(load("res://assets/"+job+"-frames.png"));root.add_child(actor)
		actor.play("run");var initial:int=actor.frame
		await create_timer(0.12).timeout
		check(actor.frame!=initial,job+" movement advances through authored frames")
		actor.play("attack")
		await create_timer(0.19).timeout
		check(actor.frame>=2,job+" attack reaches strike/recovery frames")
		check(actor.pivots.size()==16 and actor.offset.length()<actor.frame_cell.length()*0.4,job+" frames use registered actor pivots")
		actor.queue_free()
	var enemy:=ActorAnimation.new();enemy.configure_enemy(load("res://assets/enemy-frames.png"),0,84);root.add_child(enemy)
	var e:Dictionary={"pos":Vector2.ZERO,"hp":50,"attack_time":0.7,"attack_total":0.8,"cooldown":1.4,"flash":0.0}
	enemy.update_enemy(e,Vector2.ZERO,0,Vector2.RIGHT)
	check(enemy.animation=="attack" and enemy.frame==0,"Enemy windup follows server attack phase")
	e.attack_time=0.1;enemy.update_enemy(e,Vector2.ZERO,0,Vector2.RIGHT)
	check(enemy.frame==2,"Enemy recovery follows the same authoritative attack")
	enemy.queue_free()
	print("ANIMATION_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
