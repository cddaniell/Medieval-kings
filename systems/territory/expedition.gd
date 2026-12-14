extends RefCounted
const Charter := preload("res://systems/diplomacy/charter.gd")
const STEPS := ["Reunião","Marcha","Encontro","Disputa","Ocupação","Revés","Retorno"]
const OBJECTIVES := ["Cessão do título","Tributo","Livre passagem"]

static func eligible(c: Dictionary) -> bool:
	return c.job<0 and c.cargo.is_empty() and c.task not in ["levy","return"]

static func gather(sim,amount: int,commander: int) -> String:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	if w.level==0 or w.army or amount<1 or amount>s.people.size(): return "Convocação indisponível."
	if w.war and (not w.war.incoming or w.war.stage>1): return "Aguarde o retorno ao vale."
	var ids := []
	if commander>=0 and commander<s.people.size() and eligible(s.people[commander]): ids.append(commander)
	for c in s.people:
		if eligible(c) and not ids.has(c.id): ids.append(c.id)
	if ids.size()<amount: return "Libere trabalhadores sem carga em Moradores."
	if s.stock["pão"]<s.people.size()+amount or s.coins<amount*3: return "Preserve a refeição de amanhã e o soldo."
	w.army = ids.slice(0,amount)
	w.expenses = 0
	w.rations = 0
	w.morale = s.mood
	w.fatigue = 0
	for id in w.army:
		var c: Dictionary = s.people[id]
		c.timer = 0.0
		Work.go(c,Catalog.HUB,"levy","Reunindo a companhia")
	pay(sim)
	sim.record("Companhia de %s • %d pessoas."%[s.people[w.army.front()].name,amount])
	return "Convocação registrada."

static func pay(sim) -> void:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	var n: int = w.army.size()
	if n==0: return
	var paid := mini(s.coins,n*3)
	var bread := mini(maxi(0,s.stock["pão"]-s.people.size()),n)
	s.stock["pão"] -= bread
	s.eaten += bread
	s.coins -= paid
	# Wages are held by individuals, independent of the public chest.
	for i in n:
		var c: Dictionary = s.people[w.army[i]]
		c.purse = c.get("purse",0)+clampi(paid-i*3,0,3)
	w.expenses += paid
	w.rations += bread
	w.morale = clampi(w.morale+(3 if paid==n*3 and bread==n else -25),0,100)
	if bread<n or paid<3*n: sim.record("Faltou soldo ou pão para a companhia.")

static func release(sim) -> String:
	var s: Dictionary = sim.s
	if s.council.war: return "Ordene o retorno antes de dispensar."
	for id in s.council.army:
		var c: Dictionary = s.people[id]
		Work.go(c,s.buildings[c.home].door,"walk","Voltando para casa")
	s.council.army.clear()
	return "Companhia dispensada."

static func charge_rival(r: Dictionary) -> void:
	r.retinue = mini(r.guard,mini(r.stores,floori(r.coins/3.0)))
	r.coins -= 3*r.retinue
	r.stores -= r.retinue
	r.wages = r.get("wages",0)+3*r.retinue

static func can_declare(s: Dictionary,r: Dictionary,incoming: bool) -> String:
	var w: Dictionary = s.council
	if w.level==0: return "O mundo está em modo Pacífico."
	if w.war: return "Conclua a campanha anterior."
	if r.lord==-1 or r.treaty or r.truce>=s.day: return "Título, trégua ou pacto impede a declaração."
	if not incoming:
		if w.army.is_empty(): return "Reúna uma companhia."
		if r.id!=0 and not Charter.passage(w.regions[0]): return "Obtenha passagem nos Amieiros."
	return ""

static func declare(sim,r: Dictionary,objective: int,incoming := false) -> String:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	var error := can_declare(s,r,incoming)
	if error: return error
	if objective<0 or objective>=3: return "Objetivo inválido."
	r.offer = {}
	r.trust = maxi(0,r.trust-25)
	charge_rival(r)
	w.seed = (w.seed*48271)%2147483647
	w.war = {"id":r.id,"incoming":incoming,"objective":objective,"stage":1 if incoming else 0,"day":s.day,
		"elapsed":0.0,"time":0.0,"duration":6.0+4*r.id+2*int(s.season==3),"roll":int(w.seed%13)-6,
		"ally":0,"score":0.0,"paused":false,"outcome":"Disputa aberta","enemy":r.retinue}
	if incoming:
		for ally in w.regions:
			if ally.treaty and ally.treaty.kind==4 and ally.treaty.late==0:
				charge_rival(ally)
				w.war.ally += ally.retinue
				ally.retinue = 0
	w.last = ("Avanço rival • " if incoming else "Declaração • ")+r.name
	sim.record(w.last)
	return w.last

static func order_home(sim,reason: String) -> String:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	if not w.war or w.war.stage==6: return "Nenhuma ordem ofensiva."
	var r: Dictionary = w.regions[w.war.id]
	r.control = r.lord
	r.retinue = 0
	r.truce = s.day+4
	w.war.outcome = reason
	w.war.stage = 6
	w.war.time = 0.0
	w.war.paused = false
	for id in w.army: Work.go(s.people[id],Catalog.HUB,"levy","Retorno ao Vale")
	w.last = reason+" • retorno ao Vale"
	sim.record(w.last)
	return w.last

static func peace(sim) -> String:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	if not w.war or w.war.stage==6: return "Sem disputa aberta."
	var a: Dictionary = w.war
	var r: Dictionary = w.regions[a.id]
	var result := "Paz negociada"
	if a.stage==4:
		match a.objective:
			0:
				Charter.transfer(sim,r,false)
				result = "Cessão de "+r.name
			1:
				var payment := mini(120,r.coins)
				r.coins -= payment
				s.coins += payment
				result = "Tributo de %d cobres"%payment
			2:
				r.treaty = {"kind":0,"qty":0,"left":8,"rate":0,"arrears":0,"late":0,"start":s.day+1,"escrow":0,"delivered":0,"serial":w.next_order}
				w.next_order += 1
				result = "Passagem por oito dias"
	elif a.stage==5 or a.incoming:
		var compensation := mini(80,s.coins)
		s.coins -= compensation
		r.coins += compensation
		result = "Paz • reparação de %d cobres"%compensation
	return order_home(sim,result)

static func dawn(sim) -> void:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	pay(sim)
	if w.war:
		var a: Dictionary = w.war
		var r: Dictionary = w.regions[a.id]
		if a.stage==6: return
		w.fatigue = mini(70,w.fatigue+8)
		if a.stage==4:
			var expense := mini(18,s.coins)
			s.coins -= expense
			s.bank += expense
			w.expenses += expense
			if expense<18 or w.morale<25: order_home(sim,"Ocupação sem recursos")
		elif a.stage<4:
			charge_rival(r)
			a.enemy = mini(r.retinue,a.enemy)
			if a.enemy==0 and a.incoming: order_home(sim,r.name+" pediu paz")
		return
	if w.level==0 or w.frequency==0 or s.day%maxi(1,4-w.frequency)!=0: return
	for r in w.regions:
		if can_declare(s,r,true): continue
		var lv := Charter.difficulty(w,r)
		var risk: int = w.risk if w.level==5 else 2
		var grievance: bool = r.resent>0 or (r.id==1 and Charter.passage(w.regions[0]) and not Charter.passage(r))
		if grievance and r.aggression>0:
			# A secure supply route reduces the value of Brumal's claim.
			# Higher planning levels project upkeep and winter demand before committing.
			var alternative: bool = r.id==1 and w.grain_pact and w.grain_pact.left>1
			var pressure := maxi(1,r.aggression*3+(lv-2)-int(alternative and lv>=3)*4)
			r.trust = maxi(0,r.trust-pressure)
			r.reason = "Reivindica a travessia." if r.id==1 else "Lembra a promessa rompida."
			var reserve := ceili(r.people/5.0)*maxi(1,lv-1)
			var enough: bool = r.stores>=r.guard+reserve and r.coins>=r.guard*3*maxi(1,lv-1)
			if not enough:
				r.reason = "Reservas locais insuficientes."
				continue
			if r.trust<=6+r.aggression*3 and risk>0:
				declare(sim,r,1,true)
				return

# Reserve distinct walkable arrival cells. Near a built-up border, fan out
# around the meeting place. A blocked crossing must never trap a campaign.
static func muster(routes: Routes,amount: int) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var candidates: Array[Vector2] = []
	if amount>=6: candidates.append(Vector2(55,-14))
	for x in range(53 if amount>=6 else 56,46,-1):
		for y in [-15,-14,-13]: candidates.append(Vector2(x,y))
	for y in [-16,-12,-17,-11,-18,-10]:
		for x in range(54,45,-1): candidates.append(Vector2(x,y))
	for p in candidates:
		if routes.blocked(p) or routes.route(Catalog.HUB,p).is_empty(): continue
		result.append(p)
		if result.size()==amount: break
	return result

static func advance(sim,dt: float) -> void:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	var a: Dictionary = w.war
	if a and a.paused:
		a.elapsed += dt/10
		return
	var arrived := true
	for id in w.army:
		var c: Dictionary = s.people[id]
		if c.pos!=c.target and not Work.advance(c,sim.routes,dt): arrived = false
		elif c.pos==c.target: c.state = "Em serviço"
	if a.is_empty(): return
	var r: Dictionary = w.regions[a.id]
	a.elapsed += dt/10
	a.time += dt/10
	match a.stage:
		0:
			if not arrived: return
			a.stage = 1
			a.time = 0.0
			var positions := muster(sim.routes,w.army.size())
			if positions.size()!=w.army.size():
				order_home(sim,"Sem espaço para a companhia")
				return
			for i in w.army.size():
				Work.go(s.people[w.army[i]],positions[i],"levy","Marcha para "+r.name)
		1:
			if not a.incoming and a.id!=0 and not Charter.passage(w.regions[0]):
				order_home(sim,"Fronteira fechada")
				return
			if a.time>=a.duration and (a.incoming or arrived):
				a.stage = 2
				a.time = 0.0
				w.fatigue += 4+3*r.id
				sim.record("Encontro com "+r.name)
		2:
			if a.time<1: return
			a.stage = 3
			a.time = 0.0
		3:
			var force: float = (w.army.size()+a.ally)*(0.5+0.006*w.morale+0.002*s.mood+0.02*w.experience-0.006*w.fatigue)
			var rival: float = a.enemy*(1.0+0.002*r.loyalty+0.01*a.roll)
			a.score += (force-rival)*dt
			if a.time<2: return
			var won: bool = a.score>0 and not w.army.is_empty()
			a.stage = 4 if won else 5
			if won: r.control = -1
			w.experience = mini(8,w.experience+1)
			s.mood = maxi(0,s.mood-(2 if won else 8))
			w.last = "Controle provisório. Negocie a paz." if won else "Revés. Negocie ou recue."
			sim.record(w.last)
		6:
			if not arrived or a.time<1: return
			w.campaigns.append({"name":r.name,"start":a.day,"end":s.day,"people":w.army.duplicate(),"outcome":a.outcome,
				"cost":w.expenses,"bread":w.rations,"hours":a.elapsed,"objective":a.objective,"enemy":a.enemy,"ally":a.ally})
			w.war = {}
			release(sim)
			sim.record("Regresso da companhia ao vale.")
