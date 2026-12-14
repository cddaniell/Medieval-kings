extends RefCounted
## Todas as datas são dias inteiros do vale. O último dia de validade é inclusivo.
const NAMES := ["Passo dos Amieiros","Serra de Brumal","Campos de Fontel"]
const LEADERS := ["Alda de Soutelo","Conde Rui Vaz","Leonor das Eiras"]
const TRAITS := ["Mercadora • quer pão e autonomia","Ambicioso • busca trigo e a passagem","Diplomata • pede pedágios menores"]
const LEVELS := ["Pacífico","Fácil","Normal","Difícil","Muito difícil","Personalizado"]
const TREATIES := ["Trânsito","Proteção","União","Compra","Guarda"]
const POLICIES := ["Autonomia","Tributo","Integração"]
const CRESTS := ["8e3d32","3d5872","536d43"]

static func create(level: int) -> Dictionary:
	var w := {"level":level,"risk":2,"patience":2,"pressure":2,"memory":2,"planning":2,"frequency":2,
		"regions":[],"posts":[],"army":[],"war":{},"campaigns":[],"next_order":1,"fame":50,"seed":821,"grain_pact":{},"grain_traded":0,
		"experience":0,"fatigue":0,"morale":80,"last":"A Carta dos Amieiros aguarda um selo.","expenses":0,"rations":0}
	for i in 3:
		w.regions.append({"id":i,"name":NAMES[i],"level":-1,"aggression":[1,3,1][i],"trust":[48,32,56][i],
			"goods":["pão","trigo","trigo"][i],"stores":[12,19,82][i],"coins":[430,630,560][i],"people":[19,34,28][i],
			"guard":[4,9,7][i],"retinue":0,"lord":i,"control":i,"loyalty":60,"policy":0,"vassal":false,"governor":false,
			"toll":[8,5,4][i],"treaty":{},"offer":{},"truce":0,"resent":0,"gift":-10,"last_offer":-10,
			"trade":0,"income":0,"petition":false,"borders":0,"reason":"Aguardando audiência."})
	return w

static func difficulty(w: Dictionary,r: Dictionary) -> int:
	var lv: int = r.level if r.level>0 else w.level
	return w.planning if lv==5 else maxi(1,lv)

static func passage(r: Dictionary) -> bool:
	return r.lord==-1 or (not r.treaty.is_empty() and r.treaty.late==0)

static func toll(r: Dictionary) -> int:
	if r.lord==-1: return 0
	return r.treaty.rate if passage(r) else r.toll

static func ask(w: Dictionary,r: Dictionary,kind: int) -> int:
	var pressure: int = w.pressure if w.level==5 else difficulty(w,r)
	var need := 1 if r.stores<20 else 2
	return maxi(1,need+pressure-1+int(kind==1)+int(kind==4)-int(r.trust>=68))

static func price(r: Dictionary,kind: int) -> int:
	return [60,0,110,360+60*r.id,0][kind]

static func reject(s: Dictionary,r: Dictionary,kind: int) -> String:
	var w: Dictionary = s.council
	if kind<0 or kind>=TREATIES.size(): return "Sem cláusula válida."
	if r.lord==-1 or r.control!=r.lord: return "Território sem título negociável."
	if not w.war.is_empty() and w.war.id==r.id: return "Negocie a paz primeiro."
	if not r.treaty.is_empty(): return "Há um acordo vigente."
	if kind==1 and r.trust<40: return "Proteção requer confiança 40."
	if kind==2 and r.trust<50: return "União requer confiança 50."
	if kind==3 and (r.trust<55 or not s.counts.has("hall")): return "Compra exige confiança 55 e casa administrativa."
	if kind==4 and r.trust<60: return "Aliança requer confiança 60."
	return ""

static func propose(sim,r: Dictionary,kind: int,qty: int,rate: int,days: int,invited := false) -> String:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	if kind<0 or kind>=TREATIES.size() or qty<0 or qty>12 or rate<0 or rate>r.toll or days<2 or days>12: return "Cláusulas inválidas."
	var reason := reject(s,r,kind)
	if reason: return reason
	if kind==1: rate = 0
	if kind in [0,2,3]:
		qty = 0
		rate = 0
	var minimum := 0 if qty==0 and kind in [0,2,3] else ask(w,r,kind)+int(rate==0)
	var counter := qty<minimum
	r.offer = {"kind":kind,"qty":maxi(minimum,qty),"days":days,"rate":rate,"price":price(r,kind),
		"expires":s.day+(w.patience if w.level==5 else 5-difficulty(w,r)),"lord":r.lord,"serial":w.next_order}
	w.next_order += 1
	r.last_offer = s.day
	r.reason = "Pedido do conselho local." if invited else ("Contraproposta • remessa maior." if counter else "Termos aceitos. Falta seu selo.")
	return r.reason

static func sign_offer(sim,r: Dictionary) -> String:
	var s: Dictionary = sim.s
	var deal: Dictionary = r.offer
	if deal.is_empty(): return "Nenhuma proposta pendente."
	var reason := reject(s,r,deal.kind)
	if reason or r.lord!=deal.lord or s.day>deal.expires:
		r.offer = {}
		return reason if reason else "Proposta vencida. Solicite revisão."
	if s.coins<deal.price or s.stock[r.goods]<deal.qty: return "Falta cobre ou mercadoria para garantir o início."
	# No proposal locks future goods. Only the fee (or full purchase escrow) is debited.
	s.coins -= deal.price
	var escrow: int = deal.price if deal.kind==3 else 0
	r.coins += deal.price-escrow
	r.treaty = {"kind":deal.kind,"qty":deal.qty,"left":deal.days,"rate":deal.rate,"arrears":0,"late":0,
		"start":s.day+1,"escrow":escrow,"delivered":0,"serial":deal.serial}
	r.offer = {}
	r.trust = mini(100,r.trust+3)
	r.vassal = deal.kind==1
	r.reason = "Tratado em vigor."
	sim.record("%s • %s, %d dias."%[r.name,TREATIES[deal.kind],deal.days])
	return "Selo registrado. Primeira parcela amanhã."

static func terminate(sim,r: Dictionary,broken: bool) -> void:
	var s: Dictionary = sim.s
	var t: Dictionary = r.treaty
	if t.is_empty(): return
	s.coins += t.escrow
	r.trust = clampi(r.trust+(-22 if broken else 10),0,100)
	s.council.fame = clampi(s.council.fame+(-12 if broken else 4),0,100)
	r.resent = (s.council.memory if s.council.level==5 else difficulty(s.council,r))+2 if broken else 0
	r.treaty = {}
	r.vassal = false
	if not broken and t.kind==3: transfer(sim,r,true)
	r.reason = "Pacto rompido." if broken else "Compromissos cumpridos."
	sim.record(r.name+" • "+r.reason)

static func transfer(sim,r: Dictionary,peaceful: bool) -> void:
	r.lord = -1
	r.control = -1
	r.offer = {}
	r.policy = 0
	r.loyalty = 75 if peaceful else 42
	r.vassal = false
	sim.record("Título transferido ao Vale • "+r.name)

static func delivery(sim,r: Dictionary) -> void:
	var s: Dictionary = sim.s
	var t: Dictionary = r.treaty
	if t.is_empty() or s.day<t.start: return
	if t.kind==3:
		var part := ceili(float(t.escrow)/t.left)
		t.escrow -= part
		r.coins += part
	if t.left>0:
		t.arrears += t.qty
		t.left -= 1
	var sent := mini(s.stock[r.goods],t.arrears)
	s.stock[r.goods] -= sent
	r.stores += sent
	t.delivered += sent
	t.arrears -= sent
	if t.arrears>0:
		t.late += 1
		if t.late>=3: terminate(sim,r,true)
		else: sim.record("%s • faltam %d de %s."%[r.name,t.arrears,r.goods])
		return
	t.late = 0
	if t.kind==1:
		var pay := mini(14,r.coins)
		r.coins -= pay
		s.coins += pay
		r.income += pay
	if t.left<=0: terminate(sim,r,false)

static func govern(sim,r: Dictionary) -> void:
	var s: Dictionary = sim.s
	var cost: int = 4+3*r.id+int(r.governor)*4
	var pay := mini(cost,s.coins)
	s.coins -= pay
	s.bank += pay
	var taxes := mini(r.coins,[5,18,10][r.policy])
	r.coins -= taxes
	s.coins += taxes
	r.income += taxes-pay
	var mood := [3,-5,1][r.policy] as int
	r.loyalty = clampi(r.loyalty+mood+int(r.governor)*3-7*int(cost>pay)-4*int(r.stores==0),0,100)
	if r.loyalty<30 and not r.petition:
		r.petition = true
		sim.record("Pedido de autonomia • "+r.name)
	if r.loyalty==0:
		r.lord = r.id
		r.control = r.id
		r.loyalty = 42
		r.trust = 15
		r.governor = false
		sim.record("Independência de "+r.name)

static func dawn(sim) -> void:
	var s: Dictionary = sim.s
	var w: Dictionary = s.council
	for r in w.regions:
		r.income = 0
		if r.resent>0: r.resent -= 1
		if r.offer and s.day>r.offer.expires:
			r.offer = {}
			r.reason = "A carta expirou."
		delivery(sim,r)
		# Production of local farms, winter loss and mouths outside the local valley.
		var harvest := maxi(0,int([3,4,13][r.id])-2*int(s.season==3)-ceili(r.retinue/4.0))
		var need := ceili(r.people/5.0)
		# Weather perturbs the harvest, never the stock already secured.
		w.seed = (w.seed*48271)%2147483647
		var weather := int(w.seed%3)-1
		r.stores = clampi(r.stores+maxi(0,harvest+weather)-need,0,220)
		if r.id==0 and r.stores<12 and r.toll<10:
			r.toll += 1
			sim.record("Colheita curta. Pedágio dos Amieiros • %d cobres."%r.toll)
		if r.lord==-1: govern(sim,r)
		if r.control!=r.lord or (w.war and w.war.id==r.id): continue
		# A visiting caravan pays from its own purse. No unlimited tariffs.
		var visits := maxi(0,3-int(toll(r)/4.0)-int(r.resent>0))
		var duty := mini(s.bank,visits*toll(r))
		s.bank -= duty
		r.coins += duty
		r.trade += visits
		var profit := mini(s.bank,visits*3)
		s.bank -= profit
		s.coins += profit
		r.income += profit
		if r.lord==-1: continue
		if not r.offer and not r.treaty and s.day-r.last_offer>=4 and r.stores<16 and r.trust>=40:
			propose(sim,r,1,ask(w,r,1),2,6,true)
			sim.record("Chegou uma proposta de "+r.name)
	# Brumal buys the grain that Fontel can actually spare.
	var buyer: Dictionary = w.regions[1]
	var seller: Dictionary = w.regions[2]
	if buyer.lord==-1 or seller.lord==-1 or buyer.control!=buyer.lord or seller.control!=seller.lord:
		w.grain_pact = {}
		return
	var horizon := difficulty(w,buyer)
	var threshold := 9+horizon*5
	if not w.grain_pact and buyer.stores<threshold and seller.stores>=30 and buyer.coins>=12:
		w.grain_pact = {"left":1+horizon,"rate":3 if seller.stores>60 else 4,"amount":mini(6,2+horizon)}
		sim.record("Fontel concede trigo a Brumal por %d dias."%w.grain_pact.left)
	if w.grain_pact:
		var t: Dictionary = w.grain_pact
		var units := mini(t.amount,mini(maxi(0,seller.stores-24),floori(float(buyer.coins)/t.rate)))
		buyer.stores += units
		seller.stores -= units
		seller.coins += t.rate*units
		buyer.coins -= t.rate*units
		w.grain_traded += units
		t.left -= 1
		if t.left<=0 or units<t.amount: w.grain_pact = {}
