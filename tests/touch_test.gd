extends SceneTree
var failures:=0
func check(value:bool,description:String)->void:
	print("PASS " if value else "FAIL ",description)
	if not value:failures+=1
func touch(index:int,pos:Vector2,pressed:bool)->InputEventScreenTouch:
	var e:=InputEventScreenTouch.new()
	e.index=index
	e.position=pos
	e.pressed=pressed
	return e
func drag(index:int,pos:Vector2)->InputEventScreenDrag:
	var e:=InputEventScreenDrag.new()
	e.index=index
	e.position=pos
	return e
func _initialize()->void:
	run.call_deferred()
func run()->void:
	var left:=TouchStick.new()
	left.position=Vector2(20,500)
	left.size=Vector2(235,235)
	root.add_child(left)
	var right:=TouchStick.new()
	right.position=Vector2(1000,500)
	right.size=Vector2(235,235)
	right.aim_stick=true
	root.add_child(right)
	await process_frame
	left._input(touch(0,Vector2(137,617),true))
	left._input(drag(0,Vector2(210,617)))
	right._input(touch(1,Vector2(1117,617),true))
	right._input(drag(1,Vector2(1117,540)))
	check(left.finger==0 and right.finger==1,"Independent finger capture")
	check(left.vector.x>0.9 and right.vector.y< -0.9,"Simultaneous movement and aiming")
	right._input(touch(1,Vector2(1117,540),false))
	check(right.vector==Vector2.ZERO and left.vector.x>0.9,"Releasing aim stops fire without stopping movement")
	left._input(touch(0,Vector2(210,617),false))
	check(left.vector==Vector2.ZERO,"Releasing movement stops movement")
	right._input(touch(2,Vector2(1117,617),true))
	check(right.vector==Vector2.ZERO,"Aim deadzone prevents accidental firing on tap")
	var b:=TouchAction.new()
	b.position=Vector2(900,500)
	b.size=Vector2(70,70)
	root.add_child(b)
	var activated:Array=[false]
	b.activated.connect(func():activated[0]=true)
	b._input(touch(3,Vector2(935,535),true))
	check(activated[0] and b.pressed and right.finger==2,"Third finger can dodge while aiming")
	print("TOUCH_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
