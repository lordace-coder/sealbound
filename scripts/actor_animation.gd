class_name ActorAnimation
extends AnimatedSprite2D
## Atlas regions are actual authored frames, not a rotated still.
var last_position:=Vector2.ZERO
var moving_until:=0.0
var previous_attack:=0.0
var is_enemy:=false
var pivots:Array=[]
var frame_cell:=Vector2.ZERO

func configure_player(texture:Texture2D)->void:
	var frames:=SpriteFrames.new();frames.remove_animation("default")
	var names:Array=["idle","run","attack","dodge"]
	var cell:=texture.get_size()/4.0
	frame_cell=cell
	var registrations=JSON.parse_string(FileAccess.get_file_as_string("res://data/animation_pivots.json"))
	var job:String=texture.resource_path.get_file().trim_suffix("-frames.png")
	pivots=registrations.get(job,[])
	frame_changed.connect(apply_pivot)
	for row in range(4):
		var name:String=names[row]
		frames.add_animation(name);frames.set_animation_speed(name,6 if row==0 else (12 if row==1 else 18));frames.set_animation_loop(name,row<2)
		for column in range(4):
			var frame_texture:=AtlasTexture.new();frame_texture.atlas=texture
			var a:=Vector2(floor(column*cell.x),floor(row*cell.y))
			var b:=Vector2(floor((column+1)*cell.x),floor((row+1)*cell.y))
			frame_texture.region=Rect2(a,b-a)
			frames.add_frame(name,frame_texture)
	sprite_frames=frames
	scale=Vector2.ONE*(138.0/cell.x)
	offset=Vector2(cell.x*0.15,0) # Hood pivot is left of weapon-inclusive canvas center.
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	play("idle")
	apply_pivot()

func apply_pivot()->void:
	var row:int=["idle","run","attack","dodge"].find(animation)
	var index:int=row*4+frame
	if index>=0 and index<pivots.size():offset=frame_cell*(Vector2(0.5,0.5)-Vector2(pivots[index][0],pivots[index][1]))

func configure_enemy(texture:Texture2D,row:int,width:float)->void:
	is_enemy=true
	var cutout:=Shader.new();cutout.code="shader_type canvas_item; void fragment(){ COLOR.a=smoothstep(0.40,0.78,COLOR.a); }"
	var cutout_material:=ShaderMaterial.new();cutout_material.shader=cutout;material=cutout_material
	var frames:=SpriteFrames.new();frames.remove_animation("default")
	var cell:Vector2=texture.get_size()/Vector2(6,5)
	var columns:Dictionary={"idle":[0],"run":[1,2],"attack":[3,4,5],"dodge":[2]}
	for name in columns:
		frames.add_animation(name);frames.set_animation_speed(name,10 if name=="run" else 12);frames.set_animation_loop(name,name in ["idle","run"])
		for column in columns[name]:
			var frame_texture:=AtlasTexture.new();frame_texture.atlas=texture
			var a:=Vector2(floor(column*cell.x),floor(row*cell.y));var b:=Vector2(floor((column+1)*cell.x),floor((row+1)*cell.y))
			frame_texture.region=Rect2(a,b-a);frames.add_frame(name,frame_texture)
	sprite_frames=frames;scale=Vector2.ONE*(width/cell.x);texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	play("idle")

func update_player(p:Dictionary,at:Vector2,clock:float)->void:
	if position.distance_to(at)>0.12:moving_until=clock+0.16
	position=at;rotation=Vector2(p.aim).angle();visible=not p.dead
	var next:String="dodge" if float(p.dodge)>0 else ("attack" if float(p.attack_cd)>0.001 else ("run" if clock<moving_until else "idle"))
	if animation!=next:play(next)
	if next=="attack" and float(p.attack_cd)>previous_attack+0.03:stop();play("attack")
	previous_attack=float(p.attack_cd)
	modulate=Color("ffe9d2") if float(p.hit_flash)>0 else Color.WHITE

func update_enemy(e:Dictionary,at:Vector2,clock:float,target:Vector2)->void:
	if position.distance_to(at)>0.12:moving_until=clock+0.18
	position=at;rotation=at.direction_to(target).angle();visible=float(e.hp)>0
	var attack_time:float=float(e.get("attack_time",0))
	if attack_time>0:
		if animation!="attack":animation="attack"
		stop()
		var progress:float=1.0-attack_time/maxf(0.01,float(e.get("attack_total",1)))
		frame=0 if progress<0.45 else (1 if progress<0.75 else 2)
	else:
		var next:String="run" if clock<moving_until else "idle"
		if animation!=next or not is_playing():play(next)
	modulate=Color("fff0d6") if float(e.flash)>0 else Color.WHITE
