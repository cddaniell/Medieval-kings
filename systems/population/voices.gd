extends RefCounted

static func reply(c: Dictionary, s: Dictionary) -> String:
	if c.task=="levy": return "Estou a serviço da guarda."
	if c.task=="return": return "Estou voltando da campanha."
	if c.cargo:
		if c.cargo.size()>1: return "Levo materiais para a obra."
		var item: String = c.cargo.keys()[0]
		return "Levo %d de %s."%[c.cargo[item],item]
	if c.job<0:
		if c.state=="Descanso": return "É hora de descansar."
		if s.buildings[c.home].kind=="camp": return "Ainda vivo no acampamento. Procuro trabalho."
		return "Tenho casa, mas preciso de um ofício."
	var b: Dictionary = s.buildings[c.job]
	if b.progress<1: return "A obra está em %d%%."%roundi(b.progress*100)
	if not Catalog.JOBS.has(b.kind): return "Trabalho em "+Catalog.ITEMS[b.kind][0]+"."
	var recipe: Array = Catalog.JOBS[b.kind]
	if c.task=="work": return "Estou produzindo %s."%recipe[3]
	if c.state=="Descanso": return "Meu turno acabou por hoje."
	if s.stock[recipe[3]]>=Ledger.capacity(s,recipe[3]): return "Não há espaço para mais %s."%recipe[3]
	var item: String = recipe[1]
	if item!="":
		var available: int = s.nature.get(item,s.stock.get(item,0))
		if available<recipe[2]:
			if item=="floresta": return "Faltam árvores para cortar."
			if item=="jazida": return "A jazida já não rende pedra."
			return "Falta %s para produzir %s."%[item,recipe[3]]
	return "Meu ofício é produzir %s."%recipe[3]
