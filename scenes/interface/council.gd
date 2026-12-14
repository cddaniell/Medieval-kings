extends RefCounted
const C := Settlement.Charter
const A := Settlement.Army
const Atlas := preload("res://scenes/interface/atlas.gd")
const GOLD := Parchment.GOLD
const PALE := Parchment.PALE
const MUTED := Parchment.MUTED
const GREEN := Parchment.GREEN
const BAD := Parchment.BAD
const TABS := ["Mapa","Tratados","Exércitos","Governo","Rivais"]
var tab := 0
var id := 0
var kind := 1
var qty := 4
var rate := 2
var days := 6
var size := 6
var captain := 0
var objective := 0
var confirm := ""
var feedback := ""

func act(game,op: String) -> String:
	var sim: Settlement = game.sim
	var s := sim.s
	var w: Dictionary = s.council
	var r: Dictionary = w.regions[id]
	var old := confirm
	confirm = ""
	if op.begins_with("tab"):
		tab = op.right(1).to_int()
		return ""
	if op.begins_with("select"):
		id = op.right(1).to_int()
		rate = mini(rate,w.regions[id].toll)
		return ""
	if op.begins_with("level"):
		var level := op.right(1).to_int()
		if level==0 and (w.war or w.army):
			confirm = "peaceful"
			return ""
		w.level = level
		return "Novas decisões seguem o perfil "+C.LEVELS[level]+"."
	match op:
		"visit","watch":
			game.camera.overhead = true
			game.camera.focus = Vector2(66,-14) if op=="visit" else Catalog.HUB
			game.ui.tracking = w.army.front() if op=="watch" and w.army else -1
			game.change("")
		"hour","six":
			for i in (50 if op=="hour" else 300): sim.tick(0.2)
			game.valley.sync(sim.sites())
			game.valley.sun(s.hour)
			return s.history[0]
		"gift":
			if s.day-r.gift<3 or r.lord==-1 or (w.war and w.war.id==id): return "Presente indisponível. Intervalo de três dias."
			if s.coins<40: return "Faltam cobres."
			s.coins -= 40
			r.coins += 40
			r.gift = s.day
			r.trust = mini(100,r.trust+12)
			return "O presente elevou a confiança em 12 pontos."
		"kind": kind = (kind+1)%C.TREATIES.size()
		"qty": qty = qty%12+1
		"rate": rate = (rate+1)%(r.toll+1)
		"days": days = (days-1)%11+2
		"offer": return C.propose(sim,r,kind,qty,rate,days)
		"seal": return C.sign_offer(sim,r)
		"refuse":
			r.offer = {}
			r.reason = "Carta retirada."
		"break","attack","withdraw","settle","free","peaceful":
			if old!=op:
				confirm = op
				return ""
			match op:
				"break": C.terminate(sim,r,true)
				"attack": return A.declare(sim,r,objective)
				"withdraw":
					if w.war and (w.war.incoming or w.war.stage==5): return A.peace(sim)
					return A.order_home(sim,"Retirada")
				"settle": return A.peace(sim)
				"free":
					r.lord = id
					r.control = id
					r.trust = 72
					r.governor = false
					sim.record("Autonomia restaurada • "+r.name)
				"peaceful":
					if w.war: A.order_home(sim,"Armistício")
					else: A.release(sim)
					w.level = 0
		"more": size = mini(size+1,s.people.size())
		"less": size = maxi(size-1,1)
		"captain":
			for i in s.people.size():
				captain = (captain+1)%s.people.size()
				if A.eligible(s.people[captain]): break
		"gather": return A.gather(sim,size,captain)
		"dismiss": return A.release(sim)
		"halt":
			if w.war and w.war.stage==1 and not w.war.incoming: w.war.paused = not w.war.paused
		"objective": objective = (objective+1)%3
		"policy":
			r.policy = (r.policy+1)%3
			if r.policy==0: r.petition = false
		"governor": r.governor = not r.governor
		"override": r.level = -1 if r.level==4 else maxi(1,r.level+1)
		"aggression": r.aggression = (r.aggression+1)%5
		"planning","risk","patience","pressure","memory","frequency":
			w[op] = (w[op]+1)%5
			if op not in ["frequency","risk"]: w[op] = maxi(1,w[op])
	return ""

func draw(h: Parchment,sim: Settlement) -> void:
	var s := sim.s
	var w: Dictionary = s.council
	var r: Dictionary = w.regions[id]
	h.words(394,39,"Dia %d  •  %02dh     %d cobres"%[s.day,s.hour,s.coins],16,GOLD)
	h.words(394,63,"%d pães     %d moradores"%[s.stock["pão"],s.people.size()],15,MUTED)
	for i in 5: h.button(28+i*153,94,147,38,TABS[i],"d/tab"+str(i),tab==i)
	if confirm:
		var prompts := {"attack":["Declarar uma disputa?","Objetivo • "+A.OBJECTIVES[objective]+" em "+r.name,"A confiança cairá 25 pontos. Cada pessoa consome 1 pão e 3 cobres por dia."],
			"break":["Romper este compromisso?","Confiança −22 e reputação −12. O saldo em garantia voltará ao tesouro.","O vizinho poderá reivindicar reparação."],
			"settle":["Selar a paz?", "Na vitória, vale o objetivo declarado. Um revés custa até 80 cobres.","A companhia volta ao vale e as partes terão quatro dias de trégua."],
			"withdraw":["Retirar a companhia?","A ocupação termina. Em defesa ou após revés, pague até 80 cobres.","Os moradores voltarão ao vale."],
			"peaceful":["Entrar em modo Pacífico?","Um armistício devolve ocupações, interrompe ordens e traz a companhia de volta.","Acordos já assinados continuam válidos."],
			"free":["Reconhecer independência?","A receita e o controle local voltarão ao senhor de "+r.name+".","As propriedades existentes serão preservadas."]}
		var p: Array = prompts[confirm]
		for i in 3: h.words(34,217+i*45,p[i],23 if not i else 16,GOLD if not i else PALE,748,i==0,true)
		h.button(143,366,244,46,"Cancelar","d/cancel")
		h.button(420,366,244,46,"Confirmar","d/"+confirm,true)
		return
	if tab!=0:
		for i in 3: h.button(28+i*256,146,249,35,C.NAMES[i],"d/select"+str(i),id==i,15)
	match tab:
		0:
			Atlas.draw(h,w,id)
			h.words(537,175,r.name,21,GOLD,-1,true)
			h.words(537,205,C.LEADERS[id],17)
			h.words(537,229,C.TRAITS[id],14,MUTED)
			h.line(536,246,246)
			h.words(537,273,"Confiança  %d    •    Taxa  %d"%[r.trust,C.toll(r)],16)
			h.words(537,301,"Título  •  "+("Vale" if r.lord==-1 else "Senhor local"),16)
			h.words(537,328,"Controle  •  "+("Vale" if r.control==-1 else "Senhor local"),16)
			h.words(537,354,"Visitável no vale" if id==0 else "Região distante",15,GREEN)
			h.button(536,372,248,39,"Carta recebida" if r.offer else "Negociar","d/tab1",true)
			h.button(536,422,248,38,"Ver a travessia" if not id else "Ver governo","d/visit" if not id else "d/tab3")
		1: treaties(h,s,r)
		2: army(h,s,w,r)
		3: government(h,s,w,r)
		4: settings(h,w,r)
	h.line(28,480,760)
	var msg: String = feedback if feedback else (w.last if w.war else r.reason)
	h.words(30,518,msg,15,GOLD,484)
	h.button(525,494,123,37,"+ 1 hora","d/hour")
	h.button(657,494,130,37,"+ 6 horas","d/six")

func treaties(h: Parchment,s: Dictionary,r: Dictionary) -> void:
	h.words(31,215,"Confiança  %d     •     %s no vale  %d     •     Pedágio  %d"%[r.trust,r.goods.capitalize(),s.stock[r.goods],C.toll(r)],16,GOLD)
	h.button(570,190,217,34,"Presente  ·  40 cobres","d/gift",false,15)
	if r.treaty:
		var t: Dictionary = r.treaty
		h.words(32,270,C.TREATIES[t.kind]+"   •   acordo selado",22,GREEN,-1,true)
		h.words(32,309,"Restam %d parcelas   •   %d de %s por dia   •   Garantia de compra %d"%[t.left,t.qty,r.goods,t.escrow])
		h.words(32,346,"Entregue %d   •   Pendente %d   •   Atraso %d / 3 dias   •   Não agressão"%[t.delivered,t.arrears,t.late])
		h.words(32,384,"O terceiro atraso seguido encerra o tratado. Remessas em atraso suspendem a isenção.",15,MUTED)
		h.button(32,410,265,42,"Romper acordo","d/break")
		return
	h.button(30,242,182,38,C.TREATIES[kind]+"  ›","d/kind",true)
	var regular := kind in [1,4]
	h.button(221,242,183,38,"%d de %s / dia"%[qty,r.goods] if regular else "%d cobres"%C.price(r,kind),"d/qty" if regular else "")
	h.button(414,242,173,38,"Pedágio  %d"%(rate if kind==4 else 0),"d/rate" if kind==4 else "")
	h.button(597,242,189,38,"%d dias  ›"%days,"d/days")
	var details := ["Isenção e não agressão. Taxa paga ao selar.","Proteção e tributo de até 14 cobres/dia por remessas. Sem pedágio.","União aduaneira bilateral e não agressão. Exige confiança 50.","Reserva integral agora. Título após a última parcela. Confiança 55 e casa administrativa.","Pacto defensivo e não agressão. Apoio local se o vale for atacado. Confiança 60."]
	h.words(31,310,details[kind],15,MUTED)
	var o: Dictionary = r.offer
	if o:
		h.words(31,351,"%s até o dia %d   •   Oferta para selar"%[C.TREATIES[o.kind],o.expires],18,GOLD,-1,true)
		h.words(31,386,"%d de %s/dia  •  %d dias  •  %d cobres  •  Pedágio %d  •  Não agressão"%[o.qty,r.goods,o.days,o.price,o.rate],16)
	else:
		h.words(31,358,"Clique nos termos para editar. Reveja a resposta do senhor antes de selar.",16)
	h.button(30,417,278,40,"Contrapropor" if o else "Enviar carta","d/offer",not o)
	h.button(322,417,222,40,"Retirar carta","d/refuse" if o else "")
	h.button(558,417,227,40,"Selar acordo","d/seal" if o else "",not o.is_empty())

func army(h: Parchment,s: Dictionary,w: Dictionary,r: Dictionary) -> void:
	var a: Dictionary = w.war
	if w.level==0:
		h.words(32,280,"O modo Pacífico mantém os contingentes em casa.",19,GOLD)
		h.button(32,324,240,42,"Ver dificuldade","d/tab4")
		return
	if not w.army and (not a or (a.incoming and a.stage<2)):
		var available: Array = s.people.filter(A.eligible)
		if available and not A.eligible(s.people[captain]): captain = available[0].id
		h.words(32,223,"Convocação   •   %d pessoas livres"%available.size(),19,GOLD,-1,true)
		h.button(30,245,51,38,"−","d/less")
		h.words(86,271,str(size),17,PALE,62,false,true)
		h.button(154,245,51,38,"+","d/more")
		h.button(227,245,336,38,"Comando  ·  "+s.people[captain].name,"d/captain")
		h.button(581,245,204,38,"Reunir","d/gather",true)
		h.words(31,326,"Soldo diário  %d   •   Pães extras  %d   •   Reserva após convocar  %d"%[size*3,size,s.stock["pão"]-size])
		h.words(31,359,"Somente moradores livres e sem carga podem partir. O primeiro pagamento é imediato.",15,MUTED)
		if a: h.words(31,414,"Avanço de "+C.NAMES[a.id]+"! Reúna o vale ou negocie.",16,BAD)
		else: h.words(31,416,"Escolha o domínio acima. Reunir a companhia ainda preserva a paz.",16,GREEN)
		return
	var n: int = w.army.size()
	h.words(30,220,"%d pessoas     •     Moral %d     •     Fadiga %d     •     Experiência %d"%[n,w.morale,w.fatigue,w.experience],18,GOLD)
	h.words(30,254,"Gastos   %d cobres e %d pães     •     Soldo diário   %d"%[w.expenses,w.rations,n*3])
	if not a:
		h.button(30,287,357,43,A.OBJECTIVES[objective]+"   ›","d/objective",true)
		h.button(402,287,383,43,"Declarar disputa","d/attack")
		var why := A.can_declare(s,r,false)
		h.words(32,367,why if why else "Estimativa rival  %d a %d pessoas. Nenhum pacto impede a marcha."%[maxi(0,r.guard-2),r.guard+1],16,BAD if why else PALE)
		h.button(30,411,216,42,"Dispensar","d/dismiss")
	else:
		h.words(30,301,C.NAMES[a.id]+"   •   "+A.STEPS[a.stage]+"   •   "+A.OBJECTIVES[a.objective],19,GOLD,-1,true)
		h.words(30,338,"%d h de campanha   •   Rivais %d   •   Aliados %d   •   %s"%[a.elapsed,a.enemy,a.ally,"Defesa do vale" if a.incoming else "Expedição"])
		if a.stage!=6:
			h.button(30,411,162,42,"Recuar","d/withdraw")
			h.button(205,411,179,42,"Selar a paz","d/settle",true)
		if a.stage==1 and not a.incoming: h.button(395,411,132,42,"Prosseguir" if a.paused else "Esperar","d/halt")
	h.button(548,411,237,42,"Ver companhia","d/watch" if n else "")

func government(h: Parchment,s: Dictionary,w: Dictionary,r: Dictionary) -> void:
	h.words(31,221,"Prestígio %d   •   Lealdade %d   •   Receita líquida do dia %d"%[w.fame,r.loyalty,r.income],18,GOLD)
	h.words(31,255,"População local %d     •     Visitas comerciais %d     •     Trégua %s"%[r.people,r.trade,"até dia "+str(r.truce) if r.truce>=s.day else "—"])
	if r.lord==-1:
		h.button(30,277,224,38,C.POLICIES[r.policy]+"  ›","d/policy",true)
		h.button(268,277,260,38,"Dispensar administrador" if r.governor else "Nomear administrador","d/governor")
		h.button(542,277,243,38,"Libertar domínio","d/free")
		h.words(31,345,"Autonomia +3, tributo −5, integração +1 de lealdade/dia. Administrador +3 por 4 cobres.",15,MUTED)
	else:
		h.words(31,309,"Proteção tributária" if r.vassal else "O senhor local mantém o título.",18,GREEN)
	h.line(31,364,748)
	h.words(31,397,"Última campanha",18,GOLD,-1,true)
	if w.campaigns:
		var a: Dictionary = w.campaigns.back()
		h.words(31,427,"Dias %d–%d   •   %s   •   %d cobres, %d pães"%[a.start,a.end,a.outcome,a.cost,a.bread])
	else: h.words(31,430,"Ainda não há expedições encerradas.",16,MUTED)
	h.words(31,459,"Fontel → Brumal   •   %d trigos negociados   •   %d dias de contrato"%[w.grain_traded,w.grain_pact.get("left",0)],15,MUTED)

func settings(h: Parchment,w: Dictionary,r: Dictionary) -> void:
	h.words(31,216,"Dificuldade geral dos governantes rivais",18,GOLD,-1,true)
	for i in 6: h.button(30+127*i,233,121,38,C.LEVELS[i],"d/level"+str(i),w.level==i,14)
	h.button(30,290,302,36,"Perfil local   •   "+(C.LEVELS[r.level] if r.level>0 else "Herdado"),"d/override",false,15)
	h.button(342,290,219,36,"Agressividade   %d / 4"%r.aggression,"d/aggression",false,15)
	h.button(572,290,213,36,"Frequência   %d / 4"%w.frequency,"d/frequency",false,15)
	if w.level==5:
		var labels := ["Previsão","Risco","Paciência","Exigência","Memória"]
		var ops := ["planning","risk","patience","pressure","memory"]
		for i in 5: h.button(30+153*i,351,143,36,labels[i]+"  "+str(w[ops[i]]),"d/"+ops[i],false,14)
	else:
		h.words(31,376,"O perfil altera exigências, prazo das cartas e planejamento de reservas.",16)
	h.words(31,424,"Pacífico vale para todos. As alterações se aplicam às próximas decisões.",15,MUTED)
	h.words(31,450,"Frequência zero suspende novas iniciativas rivais. Cada governo tem recursos limitados.",15,MUTED)
