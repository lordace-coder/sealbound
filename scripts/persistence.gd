class_name AdventureStore
extends RefCounted
## Offline development persistence, never a production trust boundary.
const ROOT = "user://adventures/"

static func list_saves() -> Array:
	DirAccess.make_dir_recursive_absolute(ROOT)
	var result: Array = []
	for file in DirAccess.get_files_at(ROOT):
		if file.ends_with(".sav"):
			var loaded := load_save(file.trim_suffix(".sav"))
			if not loaded.is_empty():
				result.append({"id":file.trim_suffix(".sav"),"floor":loaded.floor,"room":loaded.room,"ended":loaded.ended,"players":loaded.players.size(),"seals":loaded.seals})
	return result

static func save(id: String, state: Dictionary) -> Error:
	if not id.is_valid_identifier():
		return ERR_INVALID_PARAMETER
	DirAccess.make_dir_recursive_absolute(ROOT)
	var temp := ROOT + id + ".tmp"
	var f := FileAccess.open(temp,FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_var({"format":1,"state":state},false)
	f.flush()
	f.close()
	# Keep a last-known-good backup. Rename is on the same filesystem.
	var target := ROOT + id + ".sav"
	if FileAccess.file_exists(target):
		var backup := ROOT + id + ".bak"
		if FileAccess.file_exists(backup):
			DirAccess.remove_absolute(backup)
		DirAccess.rename_absolute(target,backup)
	return DirAccess.rename_absolute(temp,target)

static func load_save(id: String) -> Dictionary:
	if not id.is_valid_identifier():
		return {}
	for ext in [".sav",".bak"]:
		var path: String = ROOT + id + ext
		if not FileAccess.file_exists(path):
			continue
		var f := FileAccess.open(path,FileAccess.READ)
		if f == null or f.get_length() > 8000000:
			continue
		var envelope = f.get_var(false)
		if typeof(envelope) == TYPE_DICTIONARY and envelope.get("format",0) == 1:
			var s = envelope.get("state",{})
			if typeof(s) == TYPE_DICTIONARY and s.get("schema",0) == 1 and s.has("players") and s.has("room"):
				return s
	return {}
