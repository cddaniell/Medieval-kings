class_name Archive
extends RefCounted
const FORMAT := 1

static func path(slot: String) -> String:
	return "user://"+slot+".km"

static func read(file: String) -> Dictionary:
	var stream := FileAccess.open(file,FileAccess.READ)
	if stream==null or stream.get_length()<68 or stream.get_length()>64000000: return {}
	if stream.get_32()!=FORMAT: return {}
	var checksum := stream.get_buffer(64).get_string_from_ascii()
	var payload := stream.get_buffer(stream.get_length()-68)
	if digest(payload)!=checksum: return {}
	var data: Variant = bytes_to_var(payload)
	if not data is Dictionary or not data.has_all(["stock","people","buildings","player","day","history"]): return {}
	return data

static func digest(data: PackedByteArray) -> String:
	var sha := HashingContext.new()
	sha.start(HashingContext.HASH_SHA256)
	sha.update(data)
	return sha.finish().hex_encode()

static func restore(slot: String) -> Dictionary:
	for suffix in ["",".tmp",".bak"]:
		var data := read(path(slot)+suffix)
		if not data.is_empty(): return data
	return {}

static func save(slot: String, state: Dictionary) -> bool:
	var file := path(slot)
	var tmp := file+".tmp"
	if read(file).is_empty() and not read(tmp).is_empty():
		if DirAccess.rename_absolute(tmp,file)!=OK: return false
	var stream := FileAccess.open(tmp,FileAccess.WRITE)
	if stream==null: return false
	var data := var_to_bytes(state)
	stream.store_32(FORMAT)
	stream.store_buffer(digest(data).to_ascii_buffer())
	stream.store_buffer(data)
	stream.close()
	if read(tmp).is_empty(): return false
	if not read(file).is_empty():
		if DirAccess.rename_absolute(file,file+".bak")!=OK: return false
	return DirAccess.rename_absolute(tmp,file)==OK

static func latest() -> String:
	var latest_slot := ""
	var stamp := -1
	for slot in ["rapido","manual","auto","auto2"]:
		var modified := FileAccess.get_modified_time(path(slot)) if FileAccess.file_exists(path(slot)) else 0
		if modified>stamp and not restore(slot).is_empty():
			stamp = modified
			latest_slot = slot
	return latest_slot
