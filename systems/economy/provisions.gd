extends RefCounted
## Receipts count only goods that physically arrived at the common warehouse.
static func receipts(s: Dictionary,kind: String) -> int:
	var total := 0
	for b in s.buildings:
		if b.kind==kind: total += b.total
	return total

static func due(s: Dictionary) -> int:
	var n: int = s.people.size()
	if s.has("council"):
		n += s.council.army.size()
		for r in s.council.regions:
			if r.goods=="pão" and r.treaty:
				n += r.treaty.arrears+int(r.treaty.left>0)*r.treaty.qty
	return n

static func update(sim) -> void:
	var s: Dictionary = sim.s
	if not s.has("provisions"):
		if s.stock["pão"]>=due(s): return
		s.provisions = {"initial":receipts(s,"oven"),"flour":receipts(s,"mill"),"imported":false,"milled":false,"resolved":false}
		sim.record("O pão de amanhã • reservas insuficientes.")
	var q: Dictionary = s.provisions
	if q.resolved: return
	if not q.milled and receipts(s,"mill")>q.flour:
		q.milled = true
		sim.record("O moinho entregou farinha ao depósito.")
	if s.stock["pão"]<due(s): return
	if receipts(s,"oven")>q.initial and q.milled:
		q.resolved = true
		sim.record("O pão de amanhã • produção local recuperada.")
	elif not q.imported:
		q.imported = true
		sim.record("Refeição garantida. Confira o abastecimento local.")

static func batch(s: Dictionary,key: String) -> Vector2i:
	var result := Vector2i.ZERO
	for c in s.people:
		if c.task=="deliver": result.y += c.cargo.get(key,0)
		if c.task=="work" and c.job>=0:
			var job: Array = Catalog.JOBS[s.buildings[c.job].kind]
			if job[3]==key: result.x += job[4]
	return result

static func report(s: Dictionary,b: Dictionary) -> String:
	if b.progress<1: return "A obra ainda está em andamento."
	if b.worker<0: return "Precisamos de alguém neste posto."
	var c: Dictionary = s.people[b.worker]
	if c.state=="Sem acesso": return "O caminho está bloqueado."
	var job: Array = Catalog.JOBS[b.kind]
	if c.task=="work": return "Produzindo %d de %s."%[job[4],job[3]]
	if c.task=="deliver":
		if s.stock[job[3]]>=Ledger.capacity(s,job[3]): return "Sem espaço para descarregar."
		return "Levando %d de %s ao depósito."%[c.cargo[job[3]],job[3]]
	if c.task=="site": return "Insumos a caminho da oficina."
	if s.stock[job[3]]>=Ledger.capacity(s,job[3]): return "O depósito está cheio."
	if job[1]!="" and s.stock.get(job[1],s.nature.get(job[1],0))<job[2]:
		if b.kind=="oven":
			for m in s.buildings:
				if m.kind=="mill" and m.worker>=0: return "Aguardando farinha do moinho."
			return "Sem farinha. Moinho sem equipe."
		return "Falta "+job[1]+" no depósito."
	return c.state

static func exercise() -> Dictionary:
	var sim := Settlement.new()
	if sim.construct("oven",Vector2(-16,6),0)!="": return {}
	for i in 210: sim.tick(0.2)
	if sim.assign(0,sim.s.buildings.back().id)!="": return {}
	for i in 19:
		if Ledger.trade(sim.s,"pão",false)!="Venda concluída.": return {}
	for i in 40: sim.tick(0.2)
	sim.s.demo = true
	return sim.s
