class_name Hud
extends Parchment
const Council := preload("res://scenes/interface/council.gd")
var atlas := preload("res://scenes/interface/provinces.gd").new()
var council := Council.new()
var fort: Node3D
var tracking := -1
var itinerary := PackedVector2Array()
var following := ""
var slope := 0.0
var level := 2
var bindings: Bindings
var listening := -1
var sim: Settlement
var hide_interface := false
var screen := "title"
var has_save := false
var playing := false
var aerial := false
var kind := ""
var selection := -1
var person := 0
var page := 0
var job_page := 0
var speed := 1
var hint := ""
var notice := ""
var footprint := PackedVector2Array()
var reason := ""
var debug := ""
var prefs := {}
var slots := {}
var load_demo := false
var note_timer := 0.0
const NAV_KEYS := [KEY_B,KEY_P,KEY_I,KEY_T,KEY_K,KEY_V,KEY_ESCAPE]
const NAV := [["B   Construção","build"],["P   Moradores","people"],["I   Estoque","stock"],["T   Comércio","trade"],["K   Reino","realm"],["V   Câmera","view"],["Esc   Menu","pause"]]

func toast(t: String) -> void:
	notice = t
	note_timer = 3.5

func _process(delta: float) -> void:
	note_timer -= delta
	hover = get_local_mouse_position() if Input.mouse_mode==Input.MOUSE_MODE_VISIBLE else -Vector2.ONE
	queue_redraw()

func _draw() -> void:
	if not sim: return
	buttons.clear()
	if hide_interface and screen=="": return
	var s := sim.s
	var cx := size.x/2
	if screen=="title":
		title_menu(has_save)
	elif screen=="provinces":
		atlas.draw(self,s,council)
	elif screen=="walls":
		top(s,speed)
		preload("res://scenes/interface/mason.gd").draw(self,fort)
	elif screen in ["","build","inspect"]:
		top(s,speed)
		if tracking>=0 and screen!="build":
			if aerial and itinerary.size()>1:
				draw_polyline(itinerary,Color("3f2719"),5,true)
				draw_polyline(itinerary,GOLD,2,true)
				jewel(itinerary[-1].x,itinerary[-1].y,6)
			panel(Rect2(cx-251,size.y-160,502,41))
			words(cx-246,size.y-133,following+"   •   "+bindings.label(KEY_Q)+" para soltar",15,GOLD,492,false,true)
		if aerial:
			for i in NAV.size():
				button(cx-553+i*159,size.y-57,153,40,bindings.label(NAV_KEYS[i])+"   "+NAV[i][0].get_slice("   ",1),NAV[i][1],screen=="build" and not i,15)
			if screen=="build": catalog()
			else:
				goals(s)
				button(20,299,298,38,bindings.label(KEY_M)+"   Mapa político","provinces")
			if screen=="inspect" and selection>=0: inspect(s.buildings[selection])
		else:
			if hint!="":
				panel(Rect2(cx-230,size.y-119,460,40))
				words(cx-225,size.y-93,hint,16,GOLD,450,false,true)
			panel(Rect2(cx-337,size.y-58,674,38))
			words(cx-335,size.y-33,"%s  Caminhar      %s  Construir      %s  Moradores      %s  Vista aérea      %s  Menu"%[directions(),bindings.label(KEY_B),bindings.label(KEY_P),bindings.label(KEY_V),bindings.label(KEY_ESCAPE)],15,PALE,670,false,true)
			if s.day==1 and not s.counts.has("house") and hint=="" and note_timer<=0:
				words_shadow("Erga uma casa com %s e atribua um lenhador com %s."%[bindings.label(KEY_B),bindings.label(KEY_P)],size.y-87)
		if screen=="" and debug=="" and s.has("council") and s.council.war:
			campaign(s.council)
		if debug!="":
			panel(Rect2(size.x-322,82,302,273))
			var row := 0
			for part in debug.split("\n"):
				words(size.x-308,107+row*23,part,15,GREEN)
				row += 1
	else:
		draw_rect(Rect2(Vector2.ZERO,size),Color("08140f96"))
		var offset := (size-Vector2(816,548))*0.5
		draw_set_transform(offset)
		hover -= offset
		dialog(s)
		hover += offset
		for pair in buttons: pair[0].position += offset
		draw_set_transform(Vector2.ZERO)
	if note_timer>0 and screen not in ["council","provinces"]:
		var y := 79.0 if screen in ["","build","inspect","walls"] else 20.0
		panel(Rect2(cx-288,y,576,40))
		words(cx-283,y+26,notice,16,GOLD,566,false,true)

func directions() -> String:
	return bindings.label(KEY_W)+bindings.label(KEY_A)+bindings.label(KEY_S)+bindings.label(KEY_D)

func words_shadow(t: String,y: float) -> void:
	var width := ThemeDB.fallback_font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+38
	draw_rect(Rect2((size.x-width)*0.5,y-23,width,32),Color("101913c9"))
	words(0,y,t,16,PALE,size.x,false,true)

func goals(s: Dictionary) -> void:
	panel(Rect2(20,86,298,200))
	words(40,119,"Vale do Trigo",24,GOLD,-1,true)
	line(40,133,256)
	var done := [s.counts.has("house"),s.buildings.any(func(b: Dictionary) -> bool: return b.kind=="wood" and b.total>0),s.sales>0,s.expanded,s.people.size()>=50]
	var lines := ["Construir uma casa","Entregar madeira do lenhador","Vender mercadorias","Adquirir a Margem Leste","Acolher 50 moradores"]
	for i in 5:
		jewel(46,155+i*26,4,GREEN if done[i] else LINE)
		words(60,161+i*26,lines[i],15,GREEN if done[i] else PALE)
	words_shadow(directions()+"   Mover mapa     •     Roda   Zoom     •     Clique em uma construção para inspecionar",size.y-80)

func inspect(b: Dictionary) -> void:
	var x := size.x-331
	panel(Rect2(x,87,310,395))
	words(x+19,121,Catalog.ITEMS[b.kind][0],21,GOLD,-1,true)
	line(x+19,135,270)
	words(x+19,164,"Obra   %d%%      •      Dia %d"%[b.progress*100,b.day])
	var c: Dictionary = sim.s.people[b.worker] if b.worker>=0 else {}
	words(x+19,193,c.name if c else "Sem trabalhador")
	words(x+19,220,c.state if c else "Em repouso",16,MUTED)
	if b.progress<1:
		words(x+19,249,phase(b),16,GOLD)
	elif Catalog.JOBS.has(b.kind):
		words(x+19,249,"Entregas   %d %s"%[b.total,Catalog.JOBS[b.kind][3]],16,GREEN)
		words(x+19,275,Settlement.Food.report(sim.s,b),14,MUTED,276)
		button(x+18,290,274,41,"Organizar trabalho","people",true)
		if c: button(x+18,341,274,41,"Seguir a entrega","follow/"+str(c.id))
	else:
		words(x+19,249,"Camas   %d"%Catalog.ITEMS[b.kind][5])
		button(x+18,280,274,43,"Voltar","back")

	if b.id>=Catalog.START.size():
		button(x+18,415,274,41,"Cancelar obra" if b.progress<1 else "Demolir","remove")
	elif b.kind=="mill": button(x+18,415,274,41,"Cadeia do pão","bread")

func phase(b: Dictionary) -> String:
	if b.progress>=1: return "Materiais incorporados"
	if b.reserved: return "Materiais reservados"
	if b.progress<0.3: return "Carga em trânsito"
	return "Materiais incorporados"

func catalog() -> void:
	if footprint.size()>2:
		draw_polyline(footprint,Color("143622ac"),5,true)
		draw_polyline(footprint,Color("c9fa91") if not reason else BAD,2.4,true)
		if kind not in ["road","bridge"]:
			jewel(footprint[0].x,footprint[0].y,7)
	panel(Rect2(20,81,286,510))
	words(38,115,"Projetos",23,GOLD,-1,true)
	button(151,90,138,36,"Muralhas","walls",true,16)
	for i in 8:
		var id: String = Catalog.ITEMS.keys()[page*8+i]
		button(37,134+i*47,252,41,Catalog.ITEMS[id][0],"plan/"+id,kind==id)
	button(37,524,252,46,"Mais projetos   ›" if page==0 else "‹   Primeiros projetos","flip")
	var x := size.x-393
	panel(Rect2(x,84,373,226))
	words(x+16,116,Catalog.ITEMS[kind][0],21,GOLD,-1,true)
	words(x+16,146,Catalog.price_tag(kind),15,PALE)
	words(x+16,173,Catalog.ITEMS[kind][6],14,MUTED)
	words(x+16,199,"1 construtor automático" if kind!="road" else "Execução imediata",14,MUTED)
	var cost := Catalog.cost(kind)
	var left := PackedStringArray()
	for key in cost:
		if cost[key]: left.append("%d %s"%[sim.s.stock[key]-cost[key],key])
	words(x+16,229,"Saldo   "+"  ·  ".join(left),14,PALE)
	words(x+16,256,"Desnível %.2f m   •   Entrada no losango"%slope,14,MUTED)
	words(x+16,286,"Clique para construir" if not reason else reason,16,GREEN if not reason else BAD)
	panel(Rect2(size.x/2-278,size.y-112,556,40))
	words(size.x/2-275,size.y-86,"%s   Mover    •    %s   Girar    •    Roda   Zoom    •    %s   Cancelar"%[directions(),bindings.label(KEY_R),bindings.label(KEY_Q)],15,PALE,550,false,true)

func dialog(s: Dictionary) -> void:
	var titles := {"visual":"Imagem e desempenho","keys":"Teclas","remove":"Liberar terreno?","bread":"O pão de amanhã","council":"Carta dos Amieiros","difficulty":"Novo reino","pause":"Partida em pausa","people":"Moradores e trabalho","realm":"Governo do vale","trade":"Mercado do vale","stock":"Estoque comunal","load":"Carregar partida","settings":"Configurações","help":"Guia do povoado","credits":"Créditos","confirm":"Encerrar a partida?"}
	panel(Rect2(0,0,816,548))
	draw_texture_rect(CREST,Rect2(30,20,38,44),false)
	words(86,52,titles.get(screen,""),28,GOLD,-1,true)
	button(680,22,111,40,"Voltar   "+bindings.label(KEY_Q),"back")
	line(28,81,760)
	match screen:
		"remove":
			var b: Dictionary = s.buildings[selection]
			words(45,160,"%s   •   %s"%[Catalog.ITEMS[b.kind][0],phase(b)],21,GOLD,-1,true)
			words(45,212,Catalog.price_tag(b.kind),17,PALE)
			var reason_text := sim.removal_reason(selection)
			var consequence := "Os materiais incorporados serão perdidos."
			if b.reserved: consequence = "A reserva inteira voltará ao depósito."
			elif b.progress<0.3: consequence = "O trabalhador levará os materiais de volta ao depósito."
			words(45,278,reason_text if reason_text else consequence,18,BAD)
			button(102,384,270,49,"Manter","inspect")
			button(425,384,270,49,"Confirmar remoção","remove_ok" if not reason_text else "")
		"bread": provisions(s)
		"council": council.draw(self,sim)
		"difficulty":
			words(40,145,"Dificuldade dos governantes",24,GOLD,-1,true)
			for i in 6: button(40+245*(i%3),185+69*floori(i/3.0),226,52,Settlement.Charter.LEVELS[i],"level/"+str(i),level==i)
			words(40,363,"O modo Pacífico preserva comércio e diplomacia. Personalize em Reino › Conselho.",16)
			button(242,407,320,56,"Fundar o vale","new",true,18)
		"pause":
			var rows := [["Continuar","back"],["Salvar partida","save"],["Carregar partida","load"],["Configurações","settings"],["Enciclopédia","help"],["Menu principal","confirm"]]
			for i in rows.size(): button(222,109+i*68,372,51,rows[i][0],rows[i][1],i==0,18)
		"confirm":
			words(0,212,"Alterações desde o último salvamento serão perdidas.",20,PALE,816,true,true)
			button(151,282,245,51,"Cancelar","pause")
			button(419,282,245,51,"Voltar ao início","title",true)
		"load":
			button(246,477,324,43,"Ver campanhas" if load_demo else "Ver partidas de demonstração","switch_slots")
			words(68,109,"Demonstrações" if load_demo else "Campanhas",16,GOLD)
			var i := 0
			for key in slots:
				var info: String = slots[key]
				button(67,127+i*88,682,63,info if info else "Espaço vazio","restore/"+key if info else "")
				i+=1
		"keys":
			for i in Bindings.KEYS.size():
				var x := 29+385*floori(i/14.0)
				var y := 94+31*(i%14)
				words(x,y+20,Bindings.LABELS[i],15)
				button(x+165,y,192,28,"Pressione uma tecla" if listening==i else bindings.label(Bindings.KEYS[i]),"listen/"+str(i),listening==i,14)
			button(431,22,226,40,"Restaurar padrões","defaults")
		"visual":
			var labels := ["Largura da janela","Escala 3D","Materiais PBR","Detalhe 3D¹","Visão (m)","Moradores (m)","Limite de FPS","Sincronização","Reflexo do céu","Ondas finas","Clima","Partículas de clima","Correção de cor","Campo de visão (°)","Sobre o ombro"]
			var options := ["size","scale","surface","lod","range","crowd","limit","vsync","reflection","ripples","climate","particles","grade","fov","shoulder"]
			for i in options.size():
				var key: String = options[i]
				var item: Variant = prefs[key]
				var caption := str(item)
				if item is bool: caption = "Sim" if item else "Não"
				if key=="climate": caption = ["Natural","Limpo","Chuva","Neve"][item]
				if key=="scale": caption = "%d%%"%roundi(item*100)
				if key=="size" and not item: caption = "Atual"
				if key=="limit" and not item: caption = "Livre"
				var x := 31+int(i/8.0)*390
				var y := 97+i%8*48
				words(x,y+25,labels[i],15)
				button(x+188,y,165,39,caption,"set/"+key)
			words(32,507,"¹ Menor valor preserva mais detalhes. Perfil sugerido pelo adaptador  •  "+Profile.NAMES[Profile.recommended()],15,GOLD)
		"settings":
			button(290,22,130,40,"Imagem","visual")
			button(431,22,226,40,"Alterar teclas","keys")
			var settings := [["Qualidade gráfica","quality",Profile.NAMES[prefs.quality]],["Distância das sombras","shadow",str(prefs.shadow)+" m"],["Grama","grass","Ligada" if prefs.grass else "Desligada"],["Suavização de bordas","aa","2×" if prefs.aa else "Desligada"],["Tela cheia","fullscreen","Sim" if prefs.fullscreen else "Não"],["Salvar automaticamente","auto",str(prefs.auto)+" min" if prefs.auto else "Não"],["Som e música","audio","Ligados" if prefs.audio else "Desligados"]]
			for i in settings.size():
				words(70,136+i*60,settings[i][0],19)
				button(478,104+i*60,263,45,settings[i][2],"set/"+settings[i][1])
		"people": roster(s)
		"stock":
			var i := 0
			for key in s.stock:
				words(64,136+i*50,key.capitalize(),19)
				words(305,136+i*50,"%d   /   %d"%[s.stock[key],Ledger.capacity(s,key)],18,GOLD)
				i+=1
			words(501,136,"Reservas naturais",19,GOLD,-1,true)
			words(501,183,"Floresta    %d"%s.nature.floresta)
			button(488,276,268,44,"O pão de amanhã","bread",true)
			words(501,222,"Jazida       %d"%s.nature.jazida)
			words(64,502,"Consumo diário   •   %d pães para %d moradores"%[s.people.size(),s.people.size()],18,GREEN)
		"trade":
			words(42,134,"Tesouro   %d cobres      •      Caravana   %d cobres"%[s.coins,s.bank],19,GOLD,-1,true)
			var i := 0
			for key in s.prices:
				var y := 194+i*122
				words(43,y,"%s     •     No vale  %d     /     Na caravana  %d"%[key.capitalize(),s.stock[key],s.merchant[key]],17)
				button(43,y+18,338,47,"Comprar 5  ·  %d cobres"%((s.prices[key]+1)*5),"buy/"+key)
				button(403,y+18,338,47,"Vender 5  ·  %d cobres"%(s.prices[key]*5),"sell/"+key)
				i+=1
			words(43,467,"As cotações mudam a cada amanhecer conforme o estoque.",16,MUTED)
		"realm":
			words(35,128,"Vale do Trigo   •   "+("Aldeia" if s.won else "Acampamento"),23,GOLD,-1,true)
			words(35,168,"Margem Leste   •   "+("Integrada" if s.expanded else "Requer casa administrativa"))
			if not s.expanded: button(506,134,275,48,"Adquirir   ·   500 cobres","expand",true)
			button(505,190,277,41,"Conselho e exércitos","council",true)
			words(35,221,"Livro das crônicas",20,GOLD,-1,true)
			for i in mini(7,s.history.size()): words(35,260+34*i,s.history[i],16)
			words(35,516,"Meta   •   50 moradores, 50 pães, fazenda, moinho e padaria ativos, caminho, venda e expansão.",15,MUTED)
		"help","credits":
			var lines := [
				"%s   Andar ou mover mapa. %s   Correr. %s   Saltar."%[directions(),bindings.label(KEY_SHIFT),bindings.label(KEY_SPACE)],
				"Mouse   Olhar. %s   Duelo de treino. %s ou %s   Vista aérea. %s   Mapa."%[bindings.label(KEY_G),bindings.label(KEY_V),bindings.label(KEY_TAB),bindings.label(KEY_M)],
				"%s   Construir. %s   Girar. %s   Voltar. Clique numa obra para cancelá-la."%[bindings.label(KEY_B),bindings.label(KEY_R),bindings.label(KEY_Q)],
				"%s   Escolha um morador livre e uma vaga. A produção segue para o centro."%bindings.label(KEY_P),
				"O lenhador e o moinho já estão disponíveis. %s   Estoque e cadeia do pão."%bindings.label(KEY_I),
				"Erga fazenda e padaria. Atribua lavrador, moleiro e padeiro para repor o pão.",
				"%s   Negociar. %s   Conselho, terras e crônicas. %s   Inspecionar."%[bindings.label(KEY_T),bindings.label(KEY_K),bindings.label(KEY_E)],
				"%s–%s   Tempo. %s   Interface. %s   Diagnóstico. %s   Salvar. %s   Pausa."%[bindings.label(KEY_1),bindings.label(KEY_4),bindings.label(KEY_F2),bindings.label(KEY_F3),bindings.label(KEY_F5),bindings.label(KEY_ESCAPE)],
				"Famílias chegam à meia-noite com camas, pão e ânimo de pelo menos 60%."]
			if screen=="credits": lines = ["KINGS MEDIEVAL     •     Da aldeia à coroa","Direção e concepção   •   Documento mestre Kings Medieval","Desenvolvimento assistido por Codex","Modelos, materiais, paisagem e brasão criados para o projeto.","Motor Godot 4.7.2   •   godotengine.org/license","Tipografia DejaVu Serif   •   Licença Bitstream Vera","Licenças completas acompanham a distribuição."]
			for i in lines.size(): words(39,130+i*45,lines[i],16,PALE)

func roster(s: Dictionary) -> void:
	var c: Dictionary = s.people[person]
	var count := ceili(s.people.size()/8.0)
	for i in 8:
		var id := page*8+i
		if id>=s.people.size(): break
		var other: Dictionary = s.people[id]
		button(26,98+i*47,316,40,other.name+"   ·   "+("Livre" if Settlement.Army.eligible(other) else "Ocupado"),"person/"+str(id),id==person,15)
	button(26,482,316,42,"Lista   %d / %d     ›"%[page+1,count],"more")
	words(377,125,c.name,23,GOLD,-1,true)
	var label := "Sem profissão"
	if c.job>=0:
		var b: Dictionary = s.buildings[c.job]
		label = Catalog.ITEMS[b.kind][0]
	words(377,161,label+"   •   "+c.state,16)
	words(377,191,"Moradia   •   "+Catalog.ITEMS[s.buildings[c.home].kind][0]+"  Nº "+str(c.home+1),15,MUTED)
	line(377,210,400)
	if c.task in ["levy","return"]:
		words(377,248,"Em serviço. Aguarde o retorno.",16,MUTED)
	elif c.job>=0:
		button(377,236,395,48,"Dispensar do trabalho","assign/-1",true)
	else:
		var jobs := []
		for site in s.buildings:
			if site.worker<0 and site.progress>=1 and Catalog.JOBS.has(site.kind): jobs.append(site)
		words(377,242,"Vagas disponíveis   •   %d"%jobs.size(),17,GOLD)
		for i in 4:
			if job_page*4+i>=jobs.size(): break
			var site: Dictionary = jobs[job_page*4+i]
			button(377,257+i*52,395,44,"Atribuir   •   "+Catalog.JOBS[site.kind][0]+"   Nº "+str(site.id+1),"assign/"+str(site.id),i==0)
		if jobs.size()>4: button(377,473,395,46,"Outras vagas   ›","jobs/"+str(ceili(jobs.size()/4.0)))

func provisions(s: Dictionary) -> void:
	var need := Settlement.Food.due(s)
	var stable: bool = s.stock["pão"]>=need
	words(36,124,"%d pães prontos    •    %d necessários até amanhã"%[s.stock["pão"],need],21,GREEN if stable else BAD,-1,true)
	words(36,156,"Prontos no depósito, em produção e em transporte são lotes separados.",16,MUTED)
	for i in 3:
		var y := 206+87*i
		var kind_id: String = ["farm","mill","oven"][i]
		var goods: String = Catalog.JOBS[kind_id][3]
		var amounts := Settlement.Food.batch(s,goods)
		var chosen := {}
		for b in s.buildings:
			if b.kind==kind_id and b.progress>=0:
				chosen = b
				if b.worker>=0: break
		line(36,y-26,744)
		words(36,y,"%s  %d     •     Preparo  %d     •     A caminho  %d"%[goods.capitalize(),s.stock[goods],amounts.x,amounts.y],16,GOLD)
		words(36,y+30,Settlement.Food.report(s,chosen) if chosen else "Construa "+Catalog.ITEMS[kind_id][0].to_lower()+".",16)
		if chosen and chosen.worker>=0:
			button(520,y-11,252,44,"Seguir  ·  "+s.people[chosen.worker].name,"follow/"+str(chosen.worker),false,15)
		else: button(520,y-11,252,44,"Atribuir trabalhador" if chosen else "Construir","people" if chosen else "build")
	button(36,455,234,48,"Importar pão","trade")
	button(294,455,234,48,"Moradores","people")
	button(551,455,225,48,"Estoque","stock")

func campaign(w: Dictionary) -> void:
	var x := size.x-313
	var a: Dictionary = w.war
	var stage: String = Settlement.Army.STEPS[a.stage]
	panel(Rect2(x,83,293,158))
	words(x+15,112,w.regions[a.id].name,20,GOLD,-1,true)
	words(x+15,139,"%s   ·   %d do Vale   ·   %d rivais"%[stage,w.army.size(),a.enemy],14)
	words(x+15,163,"Moral %d    •    Fadiga %d    •    Apoio %d"%[w.morale,w.fatigue,a.ally],14,MUTED)
	var balance := 0.5+0.48*tanh(a.score/40.0)
	if a.stage<2: balance = 0.0 if a.stage==0 else clampf(a.time/a.duration,0,1)
	if a.stage==4: balance = 1
	if a.stage==5: balance = 0
	if a.stage!=6:
		draw_rect(Rect2(x+15,177,263,5),Color("496389"))
		draw_rect(Rect2(x+15,177,263*balance,5),Color("d06154"))
	var label := "Negociar a paz" if a.stage in [4,5] else "Abrir mapa político"
	if aerial: button(x+15,194,263,34,label,"provinces",a.stage in [4,5],15)
	else: words(x+15,219,bindings.label(KEY_M)+"    "+label,15,GOLD)
