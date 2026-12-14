class_name Archive
extends RefCounted
const FORMAT := 3

static func path(slot: String) -> String:
	return "user://"+slot+".km"

static func read(file: String) -> Dictionary:
	var stream := FileAccess.open(file,FileAccess.READ)
	if stream==null or stream.get_length()<68 or stream.get_length()>64000000: return {}
	if stream.get_32() not in [1,2,FORMAT]: return {}
	var checksum := stream.get_buffer(64).get_string_from_ascii()
	var payload := stream.get_buffer(stream.get_length()-68)
	if digest(payload)!=checksum: return {}
	var data: Variant = bytes_to_var(payload)
	if not data is Dictionary or not valid(data): return {}
	return data

static func digest(data: PackedByteArray) -> String:
	var sha := HashingContext.new()
	sha.start(HashingContext.HASH_SHA256)
	sha.update(data)
	return sha.finish().hex_encode()

static func valid(d: Dictionary) -> bool:
	for key in ["stock","nature","merchant","prices","counts"]:
		if not d.get(key) is Dictionary: return false
		for n in d[key].values():
			if not n is int or n<0: return false
	if not d.stock.has_all(Catalog.STOCK.keys()) or not d.nature.has_all(["floresta","jazida"]): return false
	for key in ["merchant","prices"]:
		if not d[key].has_all(["pão","madeira"]): return false
	for key in ["people","buildings","finished","history"]:
		if not d.get(key) is Array: return false
	for key in ["bank","coins","day","season","mood","eaten","sales"]:
		if not d.get(key) is int or d[key]<0: return false
	for key in ["yaw","hour","played"]:
		if typeof(d.get(key)) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(d[key]): return false
	if not d.get("expanded") is bool or not d.get("won") is bool or not d.get("player") is Vector2 or not d.player.is_finite(): return false
	if d.has("ramparts"):
		if not d.ramparts is Array: return false
		for w in d.ramparts:
			if not Settlement.Walls.valid(w): return false
	if d.has("demo") and not d.demo is bool: return false
	if d.has("provisions") and (not d.provisions is Dictionary or not d.provisions.has_all(["resolved","milled","imported","initial","flour"])): return false
	if d.hour<0 or d.hour>=24 or d.season>3 or d.people.is_empty() or not d.finished.is_empty(): return false
	for line in d.history:
		if not line is String: return false
	for i in d.buildings.size():
		var b: Variant = d.buildings[i]
		if not b is Dictionary or b.get("id")!=i or not Catalog.ITEMS.has(b.get("kind")): return false
		if not b.get("pos") is Vector2 or not b.get("door") is Vector2 or not b.pos.is_finite() or not b.door.is_finite(): return false
		if not b.get("worker") is int or b.worker< -1 or b.worker>=d.people.size(): return false
		if not b.get("reserved") is Dictionary or not b.get("total") is int or not b.get("day") is int: return false
		for field in ["progress","yaw"]:
			if typeof(b.get(field)) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(b[field]): return false
	for i in d.people.size():
		var c: Variant = d.people[i]
		if not c is Dictionary or c.get("id")!=i or not c.get("job") is int or not c.get("home") is int: return false
		if c.job< -1 or c.job>=d.buildings.size() or c.home<0 or c.home>=d.buildings.size(): return false
		if d.buildings[c.home].progress<1 or (c.job>=0 and d.buildings[c.job].worker!=i): return false
		if not c.get("pos") is Vector2 or not c.get("target") is Vector2 or not c.pos.is_finite() or not c.target.is_finite(): return false
		if not c.get("route") is PackedVector2Array or not c.get("step") is int or c.step<0 or c.step>c.route.size(): return false
		if not c.get("cargo") is Dictionary or typeof(c.get("timer")) not in [TYPE_INT,TYPE_FLOAT]: return false
		for key in ["name","state","task"]:
			if not c.get(key) is String: return false
		if c.task not in ["idle","walk","collect","work","site","deliver","build","levy","return"]: return false
		if (c.task in ["collect","work","site","deliver","build"])!=(c.job>=0): return false
		if c.task=="deliver" and (c.cargo.size()!=1 or not d.stock.has(c.cargo.keys()[0])): return false
		if c.task=="levy" and not d.has("council"): return false
		if not valid_cargo(c.cargo): return false
	for b in d.buildings:
		if b.worker>=0 and d.people[b.worker].job!=b.id: return false
		if not valid_cargo(b.reserved) or b.progress>1: return false
		if b.progress>=0 and b.progress<1 and b.worker<0: return false
		if b.progress>=1 and b.worker>=0 and not Catalog.JOBS.has(b.kind): return false
	return not d.has("council") or valid_council(d)

static func valid_cargo(cargo: Dictionary) -> bool:
	for key in cargo:
		if not Catalog.STOCK.has(key) and key not in ["floresta","jazida"]: return false
		if not cargo[key] is int or cargo[key]<0: return false
	return true

static func matches(record: Variant,schema: Dictionary) -> bool:
	if not record is Dictionary: return false
	for key in schema:
		if typeof(record.get(key))!=typeof(schema[key]): return false
	return true

static func valid_council(d: Dictionary) -> bool:
	var template := preload("res://systems/diplomacy/charter.gd").create(2)
	if not matches(d.council,template): return false
	var w: Dictionary = d.council
	if w.level<0 or w.level>5 or w.regions.size()!=3: return false
	var ids := {}
	for id in w.army:
		if not id is int or id<0 or id>=d.people.size() or ids.has(id): return false
		if d.people[id].task!="levy" or not d.people[id].cargo.is_empty(): return false
		ids[id] = true
	for c in d.people:
		if c.task=="levy" and not ids.has(c.id): return false
	for i in w.posts.size():
		var b: Variant = w.posts[i]
		if not matches(b,d.buildings[0]) or b.id!=1000000+i or not Catalog.ITEMS.has(b.kind): return false
	for i in 3:
		var r: Variant = w.regions[i]
		if not matches(r,template.regions[i]) or r.id!=i or r.goods!=template.regions[i].goods: return false
		if r.level not in [-1,1,2,3,4] or r.policy<0 or r.policy>2 or r.coins<0 or r.stores<0: return false
		if r.lord not in [-1,i] or r.control not in [-1,i] or (r.treaty and r.offer): return false
		for deal in [r.treaty,r.offer]:
			if deal and (not matches(deal,{"kind":0,"qty":0,"rate":0,"serial":0}) or deal.kind<0 or deal.kind>4 or deal.qty<0): return false
		if r.treaty and not matches(r.treaty,{"left":0,"start":0,"late":0,"escrow":0,"arrears":0,"delivered":0}): return false
		if r.offer and not matches(r.offer,{"expires":0,"lord":0,"price":0,"days":0}): return false
	if w.grain_pact and not matches(w.grain_pact,{"left":0,"rate":0,"amount":0}): return false
	if w.war:
		var a: Dictionary = w.war
		if not matches(a,{"id":0,"incoming":false,"day":0,"time":0.0,"elapsed":0.0,"duration":0.0,"stage":0,
				"objective":0,"enemy":0,"ally":0,"roll":0,"score":0.0,"paused":false,"outcome":""}): return false
		if a.stage<0 or a.stage>6 or a.id<0 or a.id>2 or a.objective<0 or a.objective>2 or a.duration<=0: return false
	for entry in w.campaigns:
		if not matches(entry,{"start":0,"end":0,"cost":0,"bread":0,"outcome":""}): return false
	return true

static func resolve(slot: String) -> Dictionary:
	for suffix in ["",".tmp",".bak"]:
		var file: String = path(slot)+suffix
		var data := read(file)
		if not data.is_empty():
			return {"data":data,"stamp":FileAccess.get_modified_time(file),"suffix":suffix}
	return {"data":{},"stamp":-1,"suffix":""}

static func restore(slot: String) -> Dictionary:
	return resolve(slot).data

static func next_auto(prefix := "") -> int:
	return int(resolve(prefix+"auto").stamp>resolve(prefix+"auto2").stamp)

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
		var modified: int = resolve(slot).stamp
		if modified>stamp:
			stamp = modified
			latest_slot = slot
	return latest_slot
