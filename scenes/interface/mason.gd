extends RefCounted
const Plan := Settlement.Walls

static func draw(h: Parchment,f) -> void:
	var x := (h.size.x-1092)*0.5
	var y := h.size.y-152
	var ink := h.BAD if f.reason else h.GREEN
	if f.projected.size()>1 and not f.confirm:
		h.draw_polyline(f.projected,Color("20231d"),5,true)
		h.draw_polyline(f.projected,ink,2,true)
		for at in [f.projected[0],f.projected[-1]]:
			h.draw_circle(at,11,Color("1d221adc"))
			h.draw_arc(at,11,0,TAU,24,ink,2,true)
			h.jewel(at.x,at.y,5,ink)
	h.panel(Rect2(x,y,1092,137))
	h.words(x+18,y+34,"Fortificações",24,h.GOLD,-1,true)
	h.words(x+213,y+32,"Altura",15,h.MUTED)
	h.words(x+470,y+32,"Curvatura",15,h.MUTED)
	h.button(x+708,y+8,156,34,"Operar portões","fort/operate",f.operating,14)
	for i in 3:
		h.button(x+17+126*i,y+50,118,42,Plan.NAMES[i],"fort/"+str(i),f.selection==i,16)
	for k in 2:
		var dx := x+285+271*k
		var label: String = "%.1f m"%Plan.HEIGHTS[f.tier] if k==0 else ["−2","−1","Reta","+1","+2"][f.bend+2]
		h.button(dx,y+8,39,34,"−",("fort/lower" if k==0 else "fort/left") if k==0 or f.selection!=2 else "")
		h.words(dx+40,y+31,label,15,h.PALE,58,false,true)
		h.button(dx+99,y+8,39,34,"+",("fort/raise" if k==0 else "fort/right") if k==0 or f.selection!=2 else "")
	h.button(x+874,y+8,202,34,"Voltar às construções","build",false,14)
	h.button(x+411,y+50,149,42,"Novo traçado","fort/cut")
	var exists: bool = not h.sim.s.get("ramparts",[]).is_empty()
	h.button(x+568,y+50,215,42,"Confirmar remoção" if f.confirm else "Remover último trecho","fort/remove" if exists else "",f.confirm,15)
	if f.operating:
		h.words(x+20,y+119,"Clique em Abrir ou Fechar sobre cada portão. Use Novo traçado para voltar a construir.",15,h.GOLD)
		for id in f.gates:
			var pos: Vector2 = f.gates[id]
			var shut: bool = h.sim.s.ramparts[id].get("closed",false)
			h.button(pos.x-47,pos.y-18,94,36,"Abrir" if shut else "Fechar","fort/toggle"+str(id),shut)
		return
	if f.confirm:
		h.words(x+20,y+119,"Recupere metade dos materiais, arredondada para baixo. Use %s para cancelar."%h.bindings.label(KEY_Q),16,h.BAD)
		return
	var advice := "Clique no início e no fim do trecho. Aproxime as pontas para encaixar."
	if f.current.has("a"):
		var cost := Plan.bill(f.current)
		h.words(x+799,y+76,"%.1f m  ·  %d pedra  ·  %d madeira"%[Plan.length_built(f.current),cost.pedra,cost.madeira],15,h.GOLD)
		advice = f.reason if f.reason else "Clique para erguer e continuar o traçado."
	h.words(x+20,y+119,advice,15,ink if f.current.has("a") else h.PALE)
	h.words(x+635,y+119,"Botão direito   Girar e inclinar    •    Roda   Zoom    •    %s   Sair"%h.bindings.label(KEY_Q),14,h.MUTED)
