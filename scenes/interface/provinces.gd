extends RefCounted
## One set of border polylines drives hit-testing, tint, highlighting and rivers.
const A := Settlement.Army
const C := Settlement.Charter
const Atlas := preload("res://scenes/interface/atlas.gd")
const RELIEF := preload("res://assets/interface/relief.png")
const GOLD := Parchment.GOLD
const INK := Color("1c2119")
const PALE := Parchment.PALE
const MUTED := Parchment.MUTED
const HOME := Color("a83232")
const POINTS := [Vector2(413,278),Vector2(661,149),Vector2(689,393),Vector2(133,240)]
const SIZE := Vector2(1220,648)
var lands := []
var river := PackedVector2Array()
var offset := Vector2.ZERO

func _init() -> void:
	var northern := PackedVector2Array()
	var southern := PackedVector2Array()
	var divide := PackedVector2Array()
	for i in 135:
		var y := 4.0*i
		river.append(Vector2(257+26*sin(y*0.021)+11*cos(y*0.049)+4*sin(y*0.147),y))
		var p := Vector2(551+29*sin(y*0.016)+13*cos(y*0.058)+5*sin(y*0.22),y)
		if i<=67: northern.append(p)
		if i>=67: southern.append(p)
	for i in 88:
		var t := float(i)/87
		divide.append(northern[-1].lerp(Vector2(856,296),t)+Vector2.DOWN*sin(PI*t)*(13*cos(14*t)+6*sin(41*t)+2*sin(80*t)))
	var west := PackedVector2Array([Vector2(0,0)])+river+PackedVector2Array([Vector2(0,536)])
	var south := divide+PackedVector2Array([Vector2(856,536)])
	var east := northern+southern.slice(1)
	east.reverse()
	southern.reverse()
	var north := northern+divide.slice(1)+PackedVector2Array([Vector2(856,0)])
	lands = [river+east,north,south+southern.slice(0,-1),west]

func region(p: Vector2) -> int:
	for i in 4:
		if Geometry2D.is_point_in_polygon(p-offset,lands[i]): return i
	return -1

func action(game,op: String) -> void:
	var c = game.ui.council
	match op:
		"exit": game.change("")
		"deals","govern","orders","rivals":
			c.tab = {"deals":1,"govern":3,"orders":2,"rivals":4}[op]
			game.change("council")
		"home":
			game.ui.tracking = -1
			game.camera.overhead = true
			game.camera.focus = Catalog.HUB
			game.change("")
		"cancel": c.confirm = ""
		_:
			c.feedback = c.act(game,op)
			if op in ["hour","six"]: c.feedback = ""
			if op=="watch":
				game.camera.tilt = 0.53
				game.camera.altitude = 12

func track(h: Parchment,w: Dictionary) -> void:
	var a: Dictionary = w.war
	if not a: return
	var u := clampf(a.time/a.duration,0,1) if a.stage==1 else (0.0 if a.stage==0 else 1.0)
	if a.stage==6: u = 1.0-clampf(a.time/3.0,0,1)
	elif a.incoming: u = 1.0-u
	var via: Vector2 = POINTS[0]
	var p: Vector2 = POINTS[3].lerp(via,u if a.id==0 else minf(u*2,1))
	if a.id>0 and u>0.5: p = via.lerp(POINTS[a.id],u*2-1)
	p.y -= 55
	h.draw_line(p,p+Vector2.DOWN*25,INK,4,true)
	h.draw_line(p,p+Vector2.DOWN*25,GOLD,2,true)
	h.panel(Rect2(p.x,p.y-12,50,23),Color("214779") if a.incoming else Color("812b31"))
	h.words(p.x,p.y+5,str(a.enemy if a.incoming else w.army.size()),15,PALE,50,true,true)

func draw(h,s: Dictionary,c) -> void:
	offset = ((h.size-SIZE)*0.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("0c1414cc"))
	h.draw_set_transform(offset)
	h.hover -= offset
	var w: Dictionary = s.council
	var a: Dictionary = w.war
	var r: Dictionary = w.regions[c.id]
	h.panel(Rect2(-12,-12,1244,672))
	h.draw_texture_rect(RELIEF,Rect2(0,0,856,536),false)
	var hot := region(h.hover+offset)
	for i in 4:
		var ours: bool = i==3 or w.regions[i].lord==-1
		var colour := HOME if ours else Color(C.CRESTS[i])
		h.draw_colored_polygon(lands[i],Color(colour,0.39 if ours else 0.13))
		if i!=3 and not ours and w.regions[i].control==-1:
			h.draw_colored_polygon(lands[i],Color(HOME,0.33))
		var line: PackedVector2Array = lands[i].duplicate()
		line.append(line[0])
		h.draw_polyline(line,Color("1e251acb"),4,true)
		h.draw_polyline(line,colour.lightened(0.35),1.6,true)
	h.draw_polyline(river,Color("253837"),9,true)
	h.draw_polyline(river,Color("739ca4"),6,true)
	h.draw_polyline(river,Color("bbd6ca"),1.3,true)
	for i in [c.id,hot]:
		if i<0: continue
		var line: PackedVector2Array = lands[i].duplicate()
		line.append(line[0])
		h.draw_colored_polygon(line.slice(0,-1),Color("ffde791c"))
		h.draw_polyline(line,Color("ffde87") if i==c.id else PALE,2.7,true)
	for i in [3,2,1]:
		h.draw_dashed_line(POINTS[0],POINTS[i],Color("272317b0"),5,8,true,true)
		h.draw_dashed_line(POINTS[0],POINTS[i],Color("fae7b3"),2,8,true,true)
	for i in 4:
		var p: Vector2 = POINTS[i]
		var caption: String = "Vale do Trigo" if i==3 else C.NAMES[i]
		var home: bool = i==3 or w.regions[i].lord==-1
		Atlas.badge(h,p,3 if home else i,i==c.id or i==hot)
		var width: int = [184,155,172,142][i]
		var start := p.x-width*0.5
		h.panel(Rect2(start,p.y+31,width,32),Color("5d2425f4") if home else Color("19231df2"))
		h.words(start,p.y+53,caption,16,PALE,width,true,true)
		if not home and w.regions[i].control==-1:
			h.words(start,p.y+80,"OCUPAÇÃO",13,PALE,width,true,true)
	track(h,w)
	h.panel(Rect2(19,17,266,64),Color("101c19e0"))
	h.words(34,45,"Os quatro domínios",22,GOLD,-1,true)
	h.words(34,67,"Dia %d   •   %02dh   •   %s"%[s.day,s.hour,C.LEVELS[w.level]],15,PALE)
	h.panel(Rect2(16,489,355,31),Color("17201cef"))
	h.words(28,510,"Vinho   Seu reino     •     Ouro   Área em foco",14,PALE)
	h.panel(Rect2(871,0,349,536))
	var x := 890
	h.words(x,32,"C O N S E L H O    D O    V A L E",13,MUTED)
	h.words(x,69,r.name,25,GOLD,-1,true)
	h.words(x,96,"Domínio do Vale" if r.lord==-1 else C.LEADERS[c.id],17)
	h.words(x,125,"%d moradores     •     %d na guarda"%[r.people,r.guard],16)
	h.words(x,150,"Lealdade  %d    •    Confiança  %d"%[r.loyalty,r.trust],15,MUTED)
	h.line(x,164,310)
	h.button(x,181,150,38,"Diplomacia","map/deals")
	h.button(x+161,181,150,38,"Governo","map/govern")
	h.words(x,257,"Companhia do Vale",21,GOLD,-1,true)
	h.words(x,284,"%d convocados   •   Moral %d   •   Fadiga %d"%[w.army.size(),w.morale,w.fatigue],15,PALE)
	h.words(x,310,"Pão  %d    •    Tesouro  %d cobres"%[s.stock["pão"],s.coins],15,MUTED)
	if a:
		h.words(x,345,A.STEPS[a.stage]+"   ·   "+C.NAMES[a.id],16,GOLD)
		h.words(x,371,"%s    •    Guarda  %d"%[A.OBJECTIVES[a.objective],a.enemy],15)
		h.button(x,391,150,40,"Ver tropas","map/watch" if w.army else "map/visit",true)
		h.button(x+161,391,150,40,"Selar a paz","map/settle" if a.stage!=6 else "")
	else:
		h.words(x,345,"Objetivo   •   "+A.OBJECTIVES[c.objective],16,GOLD)
		h.words(x,371,"Recrutamento suspenso" if w.level==0 else "Custo diário por pessoa   •   1 pão e 3 cobres",14)
		h.button(x,391,150,40,"Convocar %d"%c.size if not w.army else "Ver tropas",("map/gather" if not w.army else "map/watch") if w.level else "",true)
		h.button(x+161,391,150,40,"Declarar disputa","map/attack" if w.level and w.army and r.lord!=-1 else "",false,15)
	h.button(x,442,311,36,"Ordens e composição","map/orders")
	h.button(x,487,311,34,"Dificuldade dos rivais","map/rivals",false,14)
	h.line(0,554,1220)
	var note: String = c.feedback if c.feedback else (w.last if a else "Selecione um domínio. O tempo avança com os botões abaixo.")
	if c.confirm:
		note = "Declarar disputa? Confiança −25. Objetivo • "+A.OBJECTIVES[c.objective] if c.confirm=="attack" else "Encerrar a campanha? Pode custar até 80 cobres."
		h.button(699,584,141,42,"Confirmar","map/"+c.confirm,true)
		h.button(848,584,140,42,"Cancelar","map/cancel")
	else:
		h.button(699,584,141,42,"+ 1 hora","map/hour")
		h.button(848,584,140,42,"+ 6 horas","map/six")
	h.words(12,611,note,16,GOLD,675)
	h.button(1005,584,209,42,"Voltar ao mundo","map/exit")
	h.hover += offset
	for pair in h.buttons: pair[0].position += offset
	h.draw_set_transform(Vector2.ZERO)
