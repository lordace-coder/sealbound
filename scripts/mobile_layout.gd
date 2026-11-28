class_name MobileLayout
extends RefCounted
## Coordinates are logical viewport pixels; safe insets are converted once.
static func measure(view:Vector2,insets:Vector4=Vector4.ZERO)->Dictionary:
	var safe:=Rect2(Vector2(insets.x+16,insets.y+12),view-Vector2(insets.x+insets.z+32,insets.y+insets.w+24))
	var scale_value:float=minf(safe.size.x/1280.0,safe.size.y/800.0)
	return {"safe":safe,"menu_scale":scale_value,"menu_origin":safe.get_center()-Vector2(640,400)*scale_value,
		"move":Rect2(safe.position+Vector2(0,safe.size.y-216),Vector2(208,208)),
		"aim":Rect2(safe.end-Vector2(208,216),Vector2(208,208)),
		"player":Rect2(safe.position,Vector2(302,106)),
		"map":Rect2(safe.end.x-174,safe.position.y+80,174,108)}

static func device_insets(view:Vector2)->Vector4:
	if OS.get_name() not in ["Android","iOS"]:return Vector4.ZERO
	var physical:Vector2=DisplayServer.window_get_size()
	if physical.x<=0 or physical.y<=0:return Vector4.ZERO
	var safe:Rect2=DisplayServer.get_display_safe_area()
	var ratio:Vector2=view/physical
	return Vector4(safe.position.x*ratio.x,safe.position.y*ratio.y,maxf(0,physical.x-safe.end.x)*ratio.x,maxf(0,physical.y-safe.end.y)*ratio.y)
