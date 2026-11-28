class_name WayLinks
extends Control
var active_rank:=0
var passive_rank:=0
func _draw()->void:
	for branch in range(2):
		var y:float=80+branch*165
		draw_line(Vector2(25,160),Vector2(80,y),Color("36565c"),2,true)
		for i in range(2):
			var owned:bool=(active_rank if branch==0 else passive_rank)>i
			draw_line(Vector2(125+i*145,y),Vector2(225+i*145,y),Color("69dfc2") if owned else Color("36565c"),3,true)
	draw_circle(Vector2(25,160),16,Color("183b41"))
	draw_arc(Vector2(25,160),16,0,TAU,32,Color("d5b777"),2)
