class_name DungeonTiles
extends Node2D
## Three cached tile layers: paving, navigational inlays, and blocking masonry.
## Collisions still come from the same authoritative room obstacle rectangles.
var floor_layer:TileMapLayer
var inlay_layer:TileMapLayer
var wall_layer:TileMapLayer
var props:Node2D
var pillar_texture:Texture2D
var cached_room:=-1
var build_count:=0

func _ready()->void:
	var texture:Texture2D=load("res://assets/painted-floor.png")
	var tiles:=TileSet.new()
	tiles.tile_size=Vector2i(128,128)
	var atlas:=TileSetAtlasSource.new()
	atlas.texture=texture
	atlas.texture_region_size=Vector2i(texture.get_size())
	atlas.create_tile(Vector2i.ZERO)
	# Texture is rendered at the tile's footprint rather than its source resolution.
	atlas.get_tile_data(Vector2i.ZERO,0).texture_origin=Vector2i.ZERO
	tiles.add_source(atlas,0)
	floor_layer=TileMapLayer.new()
	floor_layer.tile_set=tiles
	floor_layer.scale=Vector2.ONE*384.0/float(texture.get_width())
	tiles.tile_size=Vector2i(texture.get_size())
	floor_layer.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	floor_layer.collision_enabled=false
	floor_layer.navigation_enabled=false
	floor_layer.position=Vector2.ZERO
	add_child(floor_layer)
	# Inlays and walls use a separate 128-unit tile set with code-native painted SVG.
	var detail_set:=TileSet.new();detail_set.tile_size=Vector2i(128,128)
	for i in range(2):
		var source:=TileSetAtlasSource.new()
		source.texture=load("res://assets/"+("inlay-tile.svg" if i==0 else "wall-tile.svg"))
		source.texture_region_size=Vector2i(128,128);source.create_tile(Vector2i.ZERO)
		detail_set.add_source(source,i)
	inlay_layer=TileMapLayer.new();inlay_layer.tile_set=detail_set;inlay_layer.collision_enabled=false;inlay_layer.navigation_enabled=false
	wall_layer=TileMapLayer.new();wall_layer.tile_set=detail_set;wall_layer.collision_enabled=false;wall_layer.navigation_enabled=false
	inlay_layer.position=Vector2.ZERO;wall_layer.position=Vector2.ZERO
	add_child(inlay_layer);add_child(wall_layer)
	props=Node2D.new();add_child(props)
	pillar_texture=load("res://assets/painted-pillar.png")

func build(room:int,obstacles:Array)->void:
	if cached_room==room:return
	cached_room=room;build_count+=1
	floor_layer.clear();inlay_layer.clear();wall_layer.clear()
	for child in props.get_children():child.queue_free()
	for y in range(0,5):
		for x in range(0,7):
			floor_layer.set_cell(Vector2i(x,y),0,Vector2i.ZERO)
	for x in range(2,19,4):inlay_layer.set_cell(Vector2i(x,6),0,Vector2i.ZERO)
	for obstacle in obstacles:
		var rect:=Rect2(obstacle[0],obstacle[1],obstacle[2],obstacle[3])
		for y in range(int(rect.position.y/128),int(ceil(rect.end.y/128))):
			for x in range(int(rect.position.x/128),int(ceil(rect.end.x/128))):
				# Exact obstacle art is drawn over these masonry foundations.
				wall_layer.set_cell(Vector2i(x,y),1,Vector2i.ZERO)
				var cap:=Sprite2D.new();cap.texture=pillar_texture;cap.position=Vector2(x*128+64,y*128+64)
				cap.scale=Vector2.ONE*160.0/pillar_texture.get_width();cap.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
				props.add_child(cap)
	floor_layer.modulate=Color("c4d3cf") if room!=2 else Color("a2c0ba")
