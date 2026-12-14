class_name Settlement
extends RefCounted

const Walls := preload("res://systems/construction/ramparts.gd")
const Food := preload("res://systems/economy/provisions.gd")
const Charter := preload("res://systems/diplomacy/charter.gd")
const Army := preload("res://systems/territory/expedition.gd")
var s: Dictionary
var routes := Routes.new()
var elapsed_us := 0
signal changed
signal message(note: String)

func _init(saved: Dictionary = {}) -> void:
	if not saved.is_empty():
		s = saved
		load_routes()
		return
	s = {"stock":Catalog.STOCK.duplicate(),"nature":{"floresta":9000,"jazida":5000},"coins":1000,
		"merchant":{"pão":300,"madeira":400},"bank":6000,"prices":{"pão":7,"madeira":5},
		"day":1,"hour":9.0,"season":0,"mood":80,"eaten":0,"buildings":[],"people":[],"counts":{},
		"expanded":false,"sales":0,"finished":[],"history":["Dia 1   •   Dez viajantes fundaram Vale do Trigo."],
		"player":Vector2(1,11),"yaw":0.0,"played":0.0,"won":false}
	for row in Catalog.START:
		var b := building(row[0],Vector2(row[1],row[2]),row[3])
		b.progress = 1.0
		s.buildings.append(b)
		routes.add(b)
		count(b)
	for i in 10: s.people.append(Work.citizen(i,int(i/2.0)))

func load_routes() -> void:
	for b in sites(): routes.add(b)
	for w in s.get("ramparts",[]): routes.add_wall(Walls.mask(w))

func rebuild_routes() -> void:
	routes = Routes.new()
	load_routes()

func sites() -> Array:
	var active: Array = s.buildings.filter(func(b: Dictionary) -> bool: return b.progress>=0)
	if s.has("council"): active.append_array(s.council.posts)
	return active

func open_council(level := 2) -> void:
	if s.has("council"): return
	s.council = Charter.create(level)
	for row in [["market",62,-20,0.0],["house",73,-21,0.2],["hall",69,-6,PI],["house",81,-6,-2.7]]:
		var pos := Vector2(row[1],row[2])
		if s.player.distance_to(pos)<6 or s.buildings.any(func(b: Dictionary) -> bool: return b.pos.distance_to(pos)<11): continue
		var b := building(row[0],pos,row[3])
		b.id = 1000000+s.council.posts.size()
		b.progress = 1.0
		s.council.posts.append(b)
		routes.add(b)
	for c in s.people:
		c.route = PackedVector2Array()
		c.step = 0
	changed.emit()

func building(kind: String, pos: Vector2, yaw: float) -> Dictionary:
	var door := pos+Vector2(sin(yaw),cos(yaw))*(float(Catalog.ITEMS[kind][1])+0.55)
	if kind=="bridge": door = Vector2(28,pos.y)
	return {"kind":kind,"pos":pos,"yaw":yaw,"door":door.round(),"id":s.buildings.size(),
		"progress":0.02,"worker":-1,"reserved":{},"total":0,"day":s.day}

func count(b: Dictionary) -> void:
	s.counts[b.kind] = s.counts.get(b.kind,0)+1

func record(note: String) -> void:
	s.history.push_front("Dia %d   •   %s"%[s.day,note])
	message.emit(note)

func free_worker() -> int:
	for c in s.people:
		if c.job<0 and c.task not in ["return","levy"]: return c.id
	return -1

func validate(kind: String, p: Vector2, yaw: float, force := false) -> String:
	if kind not in Catalog.ITEMS or not p.is_finite() or not is_finite(yaw): return "Projeto inválido"
	var r: float = Catalog.ITEMS[kind][1]
	if maxf(absf(p.x),absf(p.y))>490: return "Fora do vale"
	if routes.walls:
		for x in range(floori(p.x-r),ceili(p.x+r)+1):
			for y in range(floori(p.y-r),ceili(p.y+r)+1):
				if routes.walls.has(Vector2i(x,y)) and Vector2(x,y).distance_to(p)<r+0.1: return "Muralha no terreno"
	if kind=="bridge":
		if p.x!=Land.RIVER: return "Posicione sobre o rio"
		for b in sites():
			if b.kind=="bridge" and absf(p.y-b.pos.y)<5: return "Ponte próxima"
			if absf(p.x-b.pos.x)<13 and absf(p.y-b.pos.y)<6: return "Margem ocupada"
	else:
		var at_pass := p.distance_to(Vector2(69,-14))<26
		var domain: bool = s.has("council") and s.council.regions[0].lord==-1
		if at_pass and s.has("council") and not domain: return "Terras do Passo dos Amieiros"
		if p.x>Land.RIVER and not s.expanded and not (at_pass and domain): return "Adquira a Margem Leste"
		if absf(p.x-Land.RIVER)<r+8: return "Muito perto do rio"
		if kind!="road":
			if p.distance_to(s.player)<r or p.distance_to(Catalog.HUB)<r+2: return "Área de circulação"
			for c in s.people:
				if p.distance_to(c.pos)<r+0.5: return "Morador no terreno"
			for axis in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
				if absf(Land.height(p+axis*r)-Land.height(p))>0.65: return "Terreno íngreme"
			if absf(p.x-Land.path_x(p.y))<r+1 or (p.x>-7 and absf(p.y+14)<r+1): return "Caminho principal"
		for b in sites():
			if b.kind=="bridge":
				if absf(p.x-Land.RIVER)<11+r and absf(p.y-b.pos.y)<r+1.5: return "Acesso à ponte"
				continue
			if kind=="road" and b.kind=="road":
				if p.distance_to(b.pos)<0.5: return "Caminho existente"
				continue
			if p.distance_to(b.pos)<r+float(Catalog.ITEMS[b.kind][1])+0.75: return "Terreno ocupado"
			if kind!="road" and p.distance_to(b.door)<r+1: return "Entrada bloqueada"
		var door: Vector2 = building(kind,p,yaw).door
		if kind!="road" and routes.blocked(door): return "Entrada bloqueada"
	if not routes.accessible(building(kind,p,yaw),sites(),s.people,force): return "Sem acesso ao depósito"
	if not Ledger.can_pay(s.stock,Catalog.cost(kind)): return "Materiais insuficientes"
	if kind!="road" and free_worker()<0: return "Libere um trabalhador"
	return ""

func construct(kind: String, p: Vector2, yaw: float) -> String:
	var reason := validate(kind,p,yaw,true)
	if reason!="": return reason
	var b := building(kind,p,yaw)
	Ledger.move(s.stock,b.reserved,Catalog.cost(kind))
	s.buildings.append(b)
	if kind=="road":
		b.progress = 1.0
		b.reserved = {}
		count(b)
	else:
		var c: Dictionary = s.people[free_worker()]
		c.job = b.id
		b.worker = c.id
		c.timer = 0.0
		Work.go(c,Catalog.HUB,"collect","Buscando materiais")
	routes.add(b)
	for c in s.people:
		c.route = PackedVector2Array()
		c.step = 0
	changed.emit()
	return ""

func removal_reason(id: int) -> String:
	if id<Catalog.START.size() or id>=s.buildings.size(): return "Estrutura original protegida."
	var b: Dictionary = s.buildings[id]
	if b.progress<0: return "Lote já está livre."
	if b.progress>=1:
		if b.kind=="bridge": return "Travessia em serviço."
		if b.worker>=0: return "Dispense o trabalhador primeiro."
		for c in s.people:
			if c.home==id: return "Moradia ocupada."
		for key in s.stock:
			var loss := 200*int(b.kind=="store")+300*int(b.kind=="barn" and key=="trigo")
			if s.stock[key]>Ledger.capacity(s,key)-loss: return "Esvazie o depósito primeiro."
	for key in b.reserved:
		if s.stock[key]+b.reserved[key]>Ledger.capacity(s,key): return "Libere espaço para os materiais."
	return ""

func remove_site(id: int) -> String:
	var block := removal_reason(id)
	if block: return block
	var b: Dictionary = s.buildings[id]
	var label := "Materiais incorporados perdidos."
	if b.progress>=1:
		s.counts[b.kind] -= 1
		if not s.counts[b.kind]: s.counts.erase(b.kind)
	else:
		var c: Dictionary = s.people[b.worker]
		c.job = -1
		c.timer = 0.0
		if c.cargo:
			Work.go(c,Catalog.HUB,"return","Devolvendo carga")
			label = "Carga em devolução."
		else:
			Work.go(c,Catalog.HUB,"idle","Livre")
			if b.reserved:
				Ledger.move(b.reserved,s.stock,b.reserved.duplicate())
				b.reserved.clear()
				label = "Reserva devolvida."
	b.worker = -1
	b.progress = -1.0
	rebuild_routes()
	for c in s.people:
		c.route = PackedVector2Array()
		c.step = 0
	record("%s nº %d removido. %s"%[Catalog.ITEMS[b.kind][0],id+1,label])
	changed.emit()
	return ""

func assign(person: int, site: int) -> String:
	if person<0 or person>=s.people.size() or site< -1 or site>=s.buildings.size(): return "Identificador inválido."
	var c: Dictionary = s.people[person]
	if c.task in ["return","levy"]: return "Morador em serviço."
	if c.job>=0:
		var old: Dictionary = s.buildings[c.job]
		if old.worker!=person: return "Vínculo inválido."
		if old.progress<1: return "Aguarde a conclusão da obra."
		if c.task=="work" or not c.cargo.is_empty(): return "Aguarde a entrega da carga."
	if site>=0:
		var b: Dictionary = s.buildings[site]
		if b.worker>=0 or not Catalog.JOBS.has(b.kind) or b.progress<1: return "Vaga indisponível."
		b.worker = person
	if c.job>=0: s.buildings[c.job].worker = -1
	c.job = site
	c.timer = 0.0
	Work.go(c,Catalog.HUB,"collect" if site>=0 else "idle","A caminho" if site>=0 else "Livre")
	return ""

func expand() -> String:
	if s.expanded: return "A terra já pertence ao vale."
	if not s.counts.has("hall"): return "Construa uma casa administrativa."
	if s.coins<500: return "São necessários 500 cobres."
	s.coins -= 500
	s.bank += 500
	s.expanded = true
	record("A Margem Leste foi incorporada.")
	return ""

func new_day() -> void:
	s.day += 1
	s.season = int((s.day-1)/5.0)%4
	Ledger.daily(s)
	if s.has("council"):
		Charter.dawn(self)
		Army.dawn(self)
	if s.stock["pão"]<Food.due(s):
		record("Pouco pão para amanhã. Compre ou produza mais.")
	elif s.mood>=60 and s.people.size()<50:
		for b in s.buildings:
			var beds: int = Catalog.ITEMS[b.kind][5]
			if beds==0 or b.progress<1: continue
			for c in s.people:
				if c.home==b.id: beds -= 1
			if beds>0:
				var n := mini(mini(50-s.people.size(),beds),s.stock["pão"]-Food.due(s))
				if n<=0: break
				for i in n: s.people.append(Work.citizen(s.people.size(),b.id))
				record("Chegaram %d novos moradores."%n)
				changed.emit()
				break
	if not s.won and s.people.size()>=50 and s.expanded and s.sales>0 and s.counts.has("road") and s.stock["pão"]>=50:
		var active := {}
		for b in s.buildings:
			if b.worker>=0 and b.total>0: active[b.kind] = true
		if active.has_all(["farm","mill","oven"]):
			s.won = true
			record("Vale do Trigo alcançou o título de aldeia!")

func tick(dt: float) -> void:
	var start := Time.get_ticks_usec()
	s.hour += dt/10.0
	if s.hour>=24:
		s.hour -= 24
		new_day()
	routes.usec = 0
	if s.has("council"): Army.advance(self,dt)
	for c in s.people:
		if c.task!="levy": Work.tick(s,c,routes,dt)
	for id in s.finished:
		var b: Dictionary = s.buildings[id]
		if b.kind=="bridge": routes.add(b)
		count(b)
		record("%s concluída no vale."%Catalog.ITEMS[b.kind][0])
		changed.emit()
	s.finished.clear()
	if not s.get("provisions",{}).get("resolved",false): Food.update(self)
	elapsed_us = Time.get_ticks_usec()-start
