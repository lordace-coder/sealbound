extends SceneTree
var failures := 0
func check(value:bool,description:String)->void:
	if not value:
		failures+=1
		push_error(description)
	else:
		print("PASS ",description)

func _init()->void:
	var s:=SealSimulation.new()
	check(s.add_player("a","Warrior"),"Starting Warrior")
	check(not s.add_player("bad","Guardian"),"Unreleased starting jobs rejected")
	var p:Dictionary=s.state.players.a
	check(s.submit("a",{"seq":1,"move":Vector2(100,0),"aim":Vector2.RIGHT}),"Accept valid input")
	check(not s.submit("a",{"seq":1,"move":Vector2.ZERO,"aim":Vector2.RIGHT}),"Reject replayed sequence")
	s.tick(1.0/60)
	check(p.pos.x<245,"Oversized movement normalized")
	check(not s.submit("a",{"seq":2,"move":Vector2(INF,0),"aim":Vector2.RIGHT}),"Reject non-finite input")
	p.points=20
	check(s.learn("a","fireball"),"Cross-Way skill acquisition")
	check(p.points==16 and "fireball" in p.slots,"Correct cross-Way price and equip")
	check(s.cast(p,"fireball"),"Manual cast consumes resource")
	check(not s.cast(p,"fireball"),"Cooldown enforced")
	p.fatigue=100.0
	p.rest=true
	s.commands.clear()
	for i in range(900):
		s.tick(1.0/60)
	check(p.fatigue<0.1,"Catch Your Breath clears fatigue in 15 seconds")
	s.enter_room(1)
	check(s.state.enemies.size()==6,"Authored encounter spawned")
	check(not s.learn("a","volley"),"Skill learning requires sanctuary")
	p.dodge=0.2
	var hp:float=p.hp
	s.hurt_player(p,30)
	check(p.hp==hp,"Dodge provides temporary invulnerability")
	p.dodge=0.0
	s.hurt_player(p,30)
	check(p.hp<hp,"Damage resolves outside dodge")
	s.enter_room(4)
	var boss:Dictionary=s.state.enemies[0]
	boss.hp=boss.max_hp*0.3
	s.boss_tick(boss,p,0.1)
	check(boss.phase==3 and s.state.enemies.size()==3,"Boss transforms and summons in final phase")
	s.state.players.a.online=false
	var xp:int=p.xp
	s.award_xp(30)
	check(p.xp==xp,"Absent players earn no EXP")
	p.online=true
	for i in range(3):
		p.dead=true
		s.wipe()
	check(s.state.seals==0 and not s.state.ended,"Three Seals allow three recoveries")
	p.dead=true
	s.wipe()
	check(s.state.ended,"Fourth wipe archives adventure")
	check(AdventureStore.save("test_adventure",s.state)==OK,"Save commits")
	var loaded:=AdventureStore.load_save("test_adventure")
	check(loaded.get("ended",false) and loaded.players.a.level==p.level,"State round trip preserves progress")
	check(AdventureStore.load_save("../escape").is_empty(),"Path traversal rejected")
	print("SIMULATION_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
