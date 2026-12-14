class_name Work
extends RefCounted
const NAMES := ["Leonor","Martim","Inês","Tomé","Beatriz","Gil","Alda","Vicente","Dinis","Clara"]
const HOUSES := ["do Vale","Mourão","Barros","Ferraz","do Prado","Souto","Pereira","Lopes","Pires","Rocha"]

static func citizen(i: int, home: int) -> Dictionary:
	return {"id":i,"name":NAMES[i%10]+" "+HOUSES[int(i/2.0)%10]+(" II" if i>=20 else "")+("I" if i>=40 else ""),
		"pos":Vector2(roundf(Land.path_x(i*2-10)),i*2-10) if i<10 else Catalog.HUB,"home":home,"job":-1,"state":"Livre","task":"idle","timer":0.0,
		"cargo":{},"route":PackedVector2Array(),"step":0,"target":Catalog.HUB}

static func go(c: Dictionary, to: Vector2, task: String, label: String) -> void:
	c.target = to
	c.route = PackedVector2Array()
	c.step = 0
	c.task = task
	c.state = label

static func advance(c: Dictionary, routes: Routes, dt: float) -> bool:
	var path: PackedVector2Array = c.route
	if path.is_empty():
		path = routes.route(c.pos,c.target)
		c.route = path
		if path.is_empty():
			c.state = "Sem acesso"
			return false
	var travel := dt*(2.9 if routes.on_road(c.pos) else 2.2)
	while c.step<path.size() and travel>0:
		var dist: float = c.pos.distance_to(path[c.step])
		c.pos = c.pos.move_toward(path[c.step],travel)
		travel -= dist
		if c.pos==path[c.step]: c.step += 1
	return c.step==path.size()

static func tick(s: Dictionary, c: Dictionary, routes: Routes, dt: float) -> void:
	if c.timer>0:
		c.timer -= dt
		return
	if c.task=="return":
		if not advance(c,routes,dt): return
		for key in c.cargo:
			if c.cargo[key]+s.stock[key]>Ledger.capacity(s,key):
				c.state = "Depósito cheio"
				c.timer = 1.0
				return
		Ledger.move(c.cargo,s.stock,c.cargo.duplicate())
		c.cargo = {}
		go(c,Catalog.HUB,"idle","Livre")
		return
	if c.job<0:
		if c.task=="idle" or advance(c,routes,dt):
			var night: bool = s.hour<6 or s.hour>20
			var destination: Vector2 = s.buildings[c.home].door
			if not night and c.target==destination:
				var z: int = (c.id*7+s.day)%22-12
				destination = Vector2(roundf(Land.path_x(z)),z)
				if routes.walls and routes.route(c.pos,destination).is_empty(): destination = Catalog.HUB
			go(c,destination,"walk","Descanso" if night else "Livre")
			c.timer = 1.0+c.id%5
		return
	var b: Dictionary = s.buildings[c.job]
	if c.task=="build":
		b.progress = minf(1,b.progress+dt/5.0)
		if b.progress>=1:
			c.job = -1
			b.worker = -1
			go(c,Catalog.HUB,"idle","Livre")
			s.finished.append(b.id)
		return
	if c.task=="work":
		var recipe: Array = Catalog.JOBS[b.kind]
		var amount: int = recipe[4]
		if b.kind=="farm":
			if not Land.field(b.pos): amount -= 2
			if s.season==3: amount -= 4
			for other in s.buildings:
				if other.kind=="well" and other.progress>=1 and b.pos.distance_to(other.pos)<25:
					amount += 2
					break
		c.cargo = {recipe[3]:amount}
		go(c,Catalog.HUB,"deliver","Levando "+recipe[3])
		return
	if not advance(c,routes,dt): return
	match c.task:
		"collect":
			if b.progress<1:
				c.cargo = b.reserved
				b.reserved = {}
				b.progress = 0.15
				go(c,b.door,"site","Levando materiais")
				return
			var recipe: Array = Catalog.JOBS[b.kind]
			var key: String = recipe[1]
			if s.hour<6+c.id%3*0.25 or s.hour>21:
				c.state = "Descanso"
				c.timer = 1.0
				return
			if s.stock[recipe[3]]>=Ledger.capacity(s,recipe[3]):
				c.state = "Depósito cheio"
				c.timer = 2.0
				return
			if key!="" and not Ledger.move(s.nature if key in s.nature else s.stock,c.cargo,{key:recipe[2]}):
				c.state = "Falta "+key
				c.timer = 1.0
				return
			go(c,b.door,"site","A caminho")
		"site":
			c.cargo = {}
			if b.progress<1:
				c.task = "build"
				c.state = "Construindo"
				b.progress = 0.3
			else:
				c.task = "work"
				c.state = "Produzindo"
				c.timer = 5.0
		"deliver":
			var key: String = c.cargo.keys()[0]
			var amount := mini(c.cargo[key],Ledger.capacity(s,key)-s.stock[key])
			if amount<=0:
				c.state = "Depósito cheio"
				c.timer = 1.0
				return
			Ledger.move(c.cargo,s.stock,{key:amount})
			b.total += amount
			if c.cargo[key]==0:
				c.cargo = {}
				go(c,Catalog.HUB,"collect","Buscando insumos")
