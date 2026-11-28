class_name CombatVFX
extends Node2D
## Presentation only. Every projectile, radius and lifetime comes from shared state.
var game:Node
var font:Font=ThemeDB.fallback_font
const TEAL=Color("73e3d1")
const FIRE=Color("ffb264")
const ICE=Color("9cdafa")
const DANGER=Color("ff7969")
const GOLD=Color("e5c58a")

func _ready()->void:
	var shader:=Shader.new();shader.code="shader_type canvas_item; render_mode unshaded;"
	var effect_material:=ShaderMaterial.new();effect_material.shader=shader;material=effect_material

func _process(_dt:float)->void:
	visible=game!=null and game.mode=="play"
	if visible:queue_redraw()

func color_for(owner:String,status:String="",magic:bool=false)->Color:
	match status:
		"burn":return FIRE
		"root","slow","stun":return ICE
		"exposed","knockback":return GOLD
		"pull":return Color("bca3ef")
	if owner=="enemy":return DANGER
	var p:Dictionary=game.current_state().players.get(owner,{})
	if magic and p.get("cd",{}).get("fireball",0)>0:return FIRE
	return TEAL

func _draw()->void:
	if game==null or game.mode!="play":return
	var s:Dictionary=game.current_state()
	var limit:int=mini(40,int(game.effect_limit))
	for zone in s.zones.slice(0,limit):draw_zone(zone)
	for shot in s.shots.slice(0,limit):draw_projectile(shot,s)
	for summon in s.summons.slice(0,12):draw_familiar(summon,float(s.time))
	for effect in s.effects.slice(-limit):draw_effect(effect)

func halo(at:Vector2,radius:float,color:Color,alpha:float)->void:
	var reduction:float=0.55 if game.reduced_flashes else 1.0
	draw_circle(at,radius,Color(color,alpha*0.12*reduction),true,-1,true)
	draw_circle(at,radius*0.6,Color(color,alpha*0.19*reduction),true,-1,true)

func rune(at:Vector2,size_value:float,angle:float,color:Color)->void:
	var points:=PackedVector2Array()
	for i in range(4):points.append(at+Vector2.from_angle(angle+i*PI/2)*size_value)
	points.append(points[0]);draw_polyline(points,color,1.5,true)
	draw_circle(at,1.3,color,true,-1,true)

func draw_zone(z:Dictionary)->void:
	var enemy:bool=z.owner=="enemy"
	var color:Color=color_for(z.owner,str(z.get("status","")),z.kind=="magic")
	var at:Vector2=z.pos
	var radius:float=z.radius
	var progress:float=clampf(1-float(z.delay)/maxf(0.001,float(z.total)),0,1)
	var inner:float=float(z.get("inner",0))
	if enemy:
		if inner>0:
			draw_arc(at,(radius+inner)*0.5,0,TAU,96,Color(color,0.10+progress*0.09),radius-inner,true)
			draw_arc(at,inner,0,TAU,96,Color(color,0.75),2,true)
		else:draw_circle(at,radius,Color(color,0.06+progress*0.09),true,-1,true)
		draw_arc(at,radius,0,TAU,96,Color(color,0.65),1.5,true)
		draw_arc(at,radius-3,-PI/2,-PI/2+TAU*progress,96,Color(color,0.95),3,true)
		# Four stationary marks make the real footprint readable while the timer fills.
		for i in range(4):
			var dir:=Vector2.from_angle(i*PI/2)
			draw_line(at+dir*(radius-8),at+dir*(radius+3),Color(color,0.7),2,true)
	elif z.kind=="slash":
		var p:Dictionary=game.current_state().players.get(z.owner,{})
		var aim:Vector2=p.get("aim",Vector2.RIGHT)
		draw_arc(at-aim*28,radius*0.75,aim.angle()-0.8,aim.angle()+0.8,48,Color(color,0.3),2,true)
	else:
		draw_arc(at,radius,0,TAU,72,Color(color,0.3),1.5,true)
		for i in range(4):rune(at+Vector2.from_angle(i*PI/2)*radius*0.84,5,i*PI/2,Color(color,0.4))

func draw_projectile(b:Dictionary,s:Dictionary)->void:
	var at:Vector2=b.pos
	var dir:Vector2=Vector2(b.velocity).normalized()
	var side:Vector2=dir.orthogonal()
	var owner:Dictionary=s.players.get(b.owner,{})
	var fireball:bool=float(b.blast)>0
	var arrow:bool=owner.get("job","")=="Archer" and not fireball
	var color:Color=color_for(b.owner,str(b.get("status","")),fireball)
	if arrow:
		draw_line(at-dir*30,at-dir*2,Color("26323c"),4,true)
		draw_line(at-dir*30,at-dir*2,GOLD,2,true)
		draw_colored_polygon(PackedVector2Array([at+dir*5,at-dir*4+side*4,at-dir*4-side*4]),Color("e8f3e9"))
		for sign_value in [-1,1]:draw_line(at-dir*25,at-dir*32+side*sign_value*5,Color("a2cbb7"),2,true)
		draw_line(at-dir*50,at-dir*34,Color(color,0.22),2,true)
	else:
		if fireball:color=FIRE if str(b.get("status","")) not in ["root","slow","stun"] else ICE
		var radius:float=9 if fireball else (5 if b.owner=="enemy" else 6)
		halo(at,radius*2.7,color,0.85)
		for i in range(4):
			var trail_at:Vector2=at-dir*(9+i*8)+side*sin(float(i)*1.9+float(s.time)*5)*2
			draw_circle(trail_at,radius*(0.8-i*0.15),Color(color,0.55-i*0.12),true,-1,true)
		draw_circle(at,radius,Color(color,0.88),true,-1,true)
		draw_circle(at-dir*1.5,radius*0.4,Color("fff1cb") if fireball else Color("d9fff8"),true,-1,true)
		if not fireball:rune(at,8,float(s.time)*3,Color(color,0.65))

func draw_familiar(w:Dictionary,time:float)->void:
	var at:Vector2=w.pos
	var alpha:float=minf(1,float(w.life)/1.5)
	halo(at,24,TEAL,alpha)
	var wing:float=sin(time*9)*3
	draw_colored_polygon(PackedVector2Array([at+Vector2(0,-9),at+Vector2(14,-6-wing),at+Vector2(8,4),at+Vector2(0,7),at+Vector2(-8,4),at+Vector2(-14,-6-wing)]),Color(TEAL,alpha*0.7))
	draw_circle(at,5,Color("d6fff0",alpha),true,-1,true)
	draw_arc(at,17,time*0.8,time*0.8+PI*1.4,48,Color(GOLD,alpha*0.65),1.5,true)

func draw_effect(e:Dictionary)->void:
	var at:Vector2=e.pos
	var remaining:float=clampf(float(e.life)/maxf(0.001,float(e.total)),0,1)
	var progress:float=1-remaining
	var radius:float=e.radius
	var kind:String=e.kind
	var color:Color=DANGER if kind in ["danger","hit"] else (GOLD if kind=="damage" else TEAL)
	var strong:float=0.6 if game.reduced_flashes else 1.0
	match kind:
		"slash":
			# A narrow moving crescent instead of a complete ring around the fighter.
			var aim:Vector2=Vector2.RIGHT
			var nearest:float=1e9
			for p in game.current_state().players.values():
				var distance:float=Vector2(p.pos).distance_squared_to(at)
				if distance<nearest:nearest=distance;aim=p.aim
			var angle:float=aim.angle()
			var arc_radius:float=radius*(0.48+progress*0.35)
			draw_arc(at-aim*20,arc_radius,angle-1.05+progress*0.4,angle+0.5+progress*0.55,60,Color(GOLD,remaining*0.28),10,true)
			draw_arc(at-aim*20,arc_radius,angle-0.95+progress*0.4,angle+0.45+progress*0.55,60,Color("e4fff2",remaining*strong),3,true)
		"heal":
			draw_arc(at,radius*(0.35+progress*0.5),0,TAU,72,Color(TEAL,remaining*0.6),2,true)
			for i in range(6):
				var spark:Vector2=at+Vector2.from_angle(i*TAU/6)*radius*0.45+Vector2(0,-progress*28)
				draw_line(spark-Vector2(3,0),spark+Vector2(3,0),Color(TEAL,remaining),1.5,true)
				draw_line(spark-Vector2(0,3),spark+Vector2(0,3),Color(TEAL,remaining),1.5,true)
		"dash":
			for i in range(3):draw_arc(at,8+i*9+progress*18,PI*0.7,PI*1.3,32,Color(TEAL,remaining*(0.6-i*0.15)),2,true)
		"hit","damage":
			for i in range(5):
				var dir:=Vector2.from_angle(i*TAU/5+0.3)
				draw_line(at+dir*(5+progress*12),at+dir*(10+progress*18),Color(color,remaining*strong),2,true)
		_:
			var reach:float=radius*(0.25+progress*0.75)
			halo(at,reach,color,remaining*0.7)
			draw_arc(at,reach,0,TAU,80,Color(color,remaining*0.55),2,true)
			for i in range(8):
				var angle:float=i*TAU/8+0.15
				var spark:Vector2=at+Vector2.from_angle(angle)*reach
				rune(spark,3+remaining*3,angle,Color(color,remaining*0.8))
	if str(e.get("label",""))!="":
		var text:String=str(e.label)
		var font_size:int=16 if kind in ["damage","hit"] else 13
		var width:float=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		draw_string(font,at+Vector2(-width/2,-28-progress*28),text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color(color,remaining))
