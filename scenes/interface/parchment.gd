class_name Parchment
extends Control
const SERIF := preload("res://assets/interface/title.ttf")
const CREST := preload("res://assets/interface/crest.svg")
const GOLD := Color("e5bf7e")
const PALE := Color("faedce")
const MUTED := Color("c1b99e")
const WINE := Color("772f32")
const DARK := Color("171d1af5")
const LINE := Color("a58653")
const GREEN := Color("aed18c")
const BAD := Color("ffa991")
var buttons := []
var hover := Vector2.ZERO
var fade := GradientTexture2D.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	fade.gradient = Gradient.new()
	fade.gradient.offsets = PackedFloat32Array([0,0.42,1])
	fade.gradient.colors = PackedColorArray([Color("091412fa"),Color("101d19e8"),Color("0e201900")])

func words(x: float,y: float,t: String,sz := 16,col := PALE,w := -1.0,serif := false,center := false) -> void:
	var font := SERIF if serif else ThemeDB.fallback_font
	draw_string(font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,w,sz,col)

func line(x: float,y: float,w: float) -> void:
	draw_line(Vector2(x,y),Vector2(x+w,y),Color(LINE,0.57))

func jewel(x: float,y: float,r: float,col := GOLD) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),col)

func panel(r: Rect2, col := DARK) -> void:
	draw_rect(r.grow(3),Color("0f0e0c75"))
	draw_rect(r,col)
	draw_rect(r,Color(LINE,0.85),false,1)
	for p in [r.position,r.end,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y)]:
		jewel(p.x,p.y,2.6)

func button(x: float,y: float,w: float,h: float,caption: String,action: String,selected := false,fs := 16) -> void:
	var r := Rect2(x,y,w,h)
	var hot := r.has_point(hover) and action!=""
	if action!="": buttons.append([r,action])
	draw_rect(r,Color("974438") if hot else (WINE if selected else Color("303731e8")))
	draw_rect(r,GOLD if hot or selected else Color("766849"),false,1)
	words(x,y+h/2+fs*0.35,caption,fs,(PALE if action!="" else MUTED.darkened(0.34)),w,selected,true)

func clicked(p: Vector2) -> String:
	for pair in buttons:
		if pair[0].has_point(p): return pair[1]
	return ""

func title_menu(continuable: bool) -> void:
	draw_texture_rect(fade,Rect2(0,0,760,size.y),false)
	var y := size.y*0.5-294
	draw_texture_rect(CREST,Rect2(197,y,70,80),false)
	line(80,y+55,100)
	line(284,y+55,100)
	jewel(80,y+55,4)
	jewel(384,y+55,4)
	words(0,y+144,"KINGS",65,GOLD,464,true,true)
	words(0,y+185,"M E D I E V A L",33,PALE,464,true,true)
	words(0,y+221,"D A   A L D E I A   À   C O R O A",12,GOLD,464,false,true)
	var rows := [["Continuar","continue" if continuable else ""],["Novo reino","difficulty"],["Carregar partida","load"],["Configurações","settings"],["Enciclopédia","help"],["Créditos","credits"],["Sair","quit"]]
	for i in rows.size():
		button(87,y+258+i*46,290,39,rows[i][0],rows[i][1],i==int(not continuable),18)
	words(26,size.y-20,str(ProjectSettings.get_setting("application/config/version"))+"     /     EDIÇÃO DE DESENVOLVIMENTO",12,MUTED)
	button(size.x-264,size.y-178,232,43,"A cidadela do vale","citadel",true,16)
	button(size.x-264,size.y-125,232,43,"O pão de amanhã","bread_demo")
	button(size.x-264,size.y-72,232,45,"Visitar vila demonstrativa","demo",true,16)

func icon(x: float,y: float,key: String) -> void:
	var p := Vector2(x,y)
	match key:
		"Moradores":
			draw_circle(p+Vector2(0,-6),4,GOLD)
			draw_arc(p+Vector2(0,7),7,PI,TAU,12,GOLD,4,true)
		"Cobres":
			draw_circle(p,9,GOLD)
			draw_circle(p,6,Color("9f6036"),false,1.6,true)
			jewel(x,y,3,WINE)
		"Pão":
			draw_set_transform(p,-0.4,Vector2(1.35,0.83))
			draw_circle(Vector2.ZERO,8,Color("edb462"))
			for i in [-4,0,4]: draw_line(Vector2(i,-5),Vector2(i-2,0),Color("985533"),1.4)
			draw_set_transform(Vector2.ZERO)
		"Madeira","Tábuas":
			for i in 2:
				var a := p+Vector2(-7,7-i*8)
				draw_line(a,a+Vector2(14,-6),Color("bf7845"),7)
				draw_circle(a,3.4,GOLD)
		"Pedra":
			draw_colored_polygon(PackedVector2Array([p+Vector2(-10,6),p+Vector2(-5,-7),p+Vector2(4,-9),p+Vector2(10,6)]),Color("c6c5b9"))
			draw_colored_polygon(PackedVector2Array([p+Vector2(-10,6),p+Vector2(4,-9),p+Vector2(10,6)]),Color("909289"))
		_: jewel(x,y,7,GREEN)

func top(s: Dictionary, speed: int) -> void:
	draw_rect(Rect2(0,0,size.x,63),DARK)
	line(0,62,size.x)
	draw_texture_rect(CREST,Rect2(22,8,38,44),false)
	var labels := ["Moradores","Cobres","Pão","Madeira","Pedra","Tábuas","Ânimo"]
	var values := [s.people.size(),s.coins,s.stock["pão"],s.stock.madeira,s.stock.pedra,s.stock["tábuas"],str(s.mood)+"%"]
	for i in labels.size():
		var x := 91.0+i*(size.x-368)/7
		icon(x,32,labels[i])
		words(x+20,24,labels[i],13,MUTED)
		words(x+20,48,str(values[i]),20,PALE,100,true)
	words(size.x-252,25,"%s   •   Dia %d"%[Catalog.SEASONS[s.season],s.day],16,GOLD,235,true,true)
	words(size.x-252,48,"%02d:%02d      |      %d×"%[int(s.hour),int(fmod(s.hour,1)*60),speed],16,PALE,235,false,true)
