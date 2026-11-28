class_name MobileLanguage
extends RefCounted
static func pattern(code:String)->String:
	var words:PackedStringArray=[]
	for token in code:words.append("Strike" if token=="L" else "Burst")
	return "  ›  ".join(words)
