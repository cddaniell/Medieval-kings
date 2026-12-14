extends RefCounted
## The saved primitive is the chord and its signed bend. The masonry, navigation
## mask, preview and material ledger all derive from the same centreline.
const HEIGHTS := [3.6,5.2,6.8]
const NAMES := ["Cortina","Torre final","Portão"]

static func design(a: Vector2,b: Vector2,kind: int,level: int,bend: int) -> Dictionary:
	return {"a":a,"b":b,"type":kind,"tier":level,"bend":0 if kind==2 else bend}

static func length_of(w: Dictionary) -> float:
	return w.a.distance_to(w.b)

static func point(w: Dictionary,u: float) -> Vector2:
	var v: Vector2 = w.b-w.a
	return w.a+v*u+v.orthogonal()*(0.46*w.bend*u*(1.0-u))

static func length_built(w: Dictionary) -> float:
	var total := 0.0
	for i in 12: total += point(w,i/12.0).distance_to(point(w,(i+1)/12.0))
	return total

static func bill(w: Dictionary) -> Dictionary:
	var meters := length_built(w)
	return {"pedra":ceili(meters*(1.0+0.38*w.tier)/4.5)+[0,3,5][w.type],
		"madeira":ceili(meters/6.0)+[0,1,4][w.type]}

static func valid(w: Variant) -> bool:
	if not w is Dictionary: return false
	for key in ["a","b"]:
		if not w.get(key) is Vector2 or not w[key].is_finite(): return false
		if maxf(absf(w[key].x),absf(w[key].y))>490: return false
	for field in ["tier","type","bend"]:
		if not w.get(field) is int: return false
	if w.type not in [0,1,2] or w.tier not in [0,1,2] or w.bend< -2 or w.bend>2: return false
	if w.type==2 and w.bend!=0: return false
	if w.has("closed") and (not w.closed is bool or w.type!=2): return false
	return length_of(w)>=(12.0 if w.type==2 else 4.0) and length_of(w)<=64.0

static func snap_to(list: Array,p: Vector2) -> Vector2:
	var best := 2.25
	var result := p.snapped(Vector2.ONE*0.2)
	for w in list:
		for end in [w.a,w.b]:
			var distance := p.distance_to(end)
			if distance<best:
				best = distance
				result = end
	return result

static func mask(w: Dictionary) -> Dictionary:
	var cells := {}
	var n := ceili(length_built(w)*1.65)
	for i in n+1:
		var u := float(i)/n
		var offset := absf(u-0.5)*length_of(w)
		if w.type==2 and offset<3.1 and not w.get("closed",false): continue
		var r := 1.18
		if w.type==1 and i==n: r = 2.42
		if w.type==2 and absf(offset-4.25)<0.34: r = 2.08
		var p := point(w,u)
		for x in range(ceili(p.x-r),floori(p.x+r)+1):
			for z in range(ceili(p.y-r),floori(p.y+r)+1):
				if p.distance_squared_to(Vector2(x,z))<=r*r: cells[Vector2i(x,z)] = true
	return cells

static func reason(sim,w: Dictionary,commit := false) -> String:
	if not valid(w): return "Portão reto de 12 a 64 m" if w.type==2 else "Use de 4 a 64 m dentro do vale"
	var s: Dictionary = sim.s
	if not Ledger.can_pay(s.stock,bill(w)): return "Materiais insuficientes"
	var cells := mask(w)
	var places: Array = sim.sites()
	for p in cells:
		var v := Vector2(p)
		if maxf(absf(v.x),absf(v.y))>490: return "Limite do vale"
		if absf(v.x-Land.RIVER)<9: return "Proteja a margem do rio"
		if v.x>Land.RIVER:
			var near_pass := v.distance_to(Vector2(69,-14))<26
			if near_pass and s.has("council"):
				if s.council.regions[0].lord!=-1: return "Terras dos Amieiros"
			elif not s.expanded: return "Adquira a Margem Leste"
			if absf(v.y+14)<2 and v.x<62: return "Reserve o caminho da companhia"
		if v.distance_to(Catalog.HUB)<2 or v.distance_to(s.player)<1.2: return "Área de circulação"
		if sim.routes.walls.has(p) and minf(v.distance_to(w.a),v.distance_to(w.b))>2.65: return "Traçado sobre outra muralha"
		for b in places:
			if v.distance_to(b.pos)<float(Catalog.ITEMS[b.kind][1])+0.1 or v.distance_to(b.door)<1: return "Edificação no trajeto"
		if v.y>=-12 and v.y<=9 and v.x==roundf(Land.path_x(v.y)): return "Use um portão sobre a estrada"
	for c in s.people:
		if cells.has(Vector2i(c.pos.round())) or cells.has(Vector2i(c.target.round())): return "Morador no trajeto"
	if commit and not sim.routes.connected(cells,places,s.people,s.player): return "Mantenha uma saída com portão"
	return ""

static func place(sim,w: Dictionary) -> String:
	var error := reason(sim,w,true)
	if error: return error
	var s: Dictionary = sim.s
	if not s.has("ramparts"): s.ramparts = []
	var incorporated := {}
	if not Ledger.move(s.stock,incorporated,bill(w)): return "Sem materiais"
	s.ramparts.append(w.duplicate())
	sim.routes.add_wall(mask(w))
	reset_paths(s)
	if s.ramparts.size()==1: sim.record("Primeira muralha do Vale do Trigo.")
	sim.changed.emit()
	return ""

static func reset_paths(s: Dictionary) -> void:
	for c in s.people:
		c.route = PackedVector2Array()
		c.step = 0

static func undo(sim) -> String:
	var s: Dictionary = sim.s
	if not s.get("ramparts",[]): return "Nenhum trecho erguido"
	var salvage := bill(s.ramparts.back())
	for key in salvage:
		salvage[key] = floori(salvage[key]*0.5)
		if s.stock[key]+salvage[key]>Ledger.capacity(s,key): return "Depósito cheio"
	s.ramparts.pop_back()
	Ledger.move(salvage.duplicate(),s.stock,salvage)
	sim.rebuild_routes()
	reset_paths(s)
	sim.changed.emit()
	return "Recuperados %d pedra e %d madeira"%[salvage.pedra,salvage.madeira]

static func toggle(sim,id: int) -> String:
	var s: Dictionary = sim.s
	if id<0 or id>=s.get("ramparts",[]).size(): return "Portão ausente."
	var w: Dictionary = s.ramparts[id]
	if w.type!=2: return "Este trecho não tem portão."
	var close: bool = not w.get("closed",false)
	if close:
		var proposed := w.duplicate()
		proposed.closed = true
		var blocked := mask(proposed)
		if blocked.has(Vector2i(s.player.round())): return "Saia da passagem para fechar."
		if not sim.routes.connected(blocked,sim.sites(),s.people,s.player):
			return "Passagem ocupada ou única saída do vale."
	w.closed = close
	sim.rebuild_routes()
	reset_paths(s)
	sim.changed.emit()
	return "Portão fechado." if close else "Portão aberto."
