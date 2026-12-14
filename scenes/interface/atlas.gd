extends RefCounted
## Local coordinates on a hand-drawn chart. The markers are also hit targets.
const C := Settlement.Charter
const GOLD := Parchment.GOLD
const INK := Color("493825")
const PLACES := [Vector2(254,292),Vector2(376,194),Vector2(408,389),Vector2(101,315)]

static func badge(h: Parchment,p: Vector2,id: int,selected := false) -> void:
	var hue := Color(C.CRESTS[id]) if id<3 else Color("75432f")
	var outline := PackedVector2Array()
	for d in [Vector2(-16,-17),Vector2(16,-17),Vector2(15,3),Vector2(9,13),Vector2(0,19),Vector2(-9,13),Vector2(-15,3),Vector2(-16,-17)]: outline.append(p+d)
	if selected:
		h.draw_circle(p,26,Color("fff2ba77"))
		h.draw_arc(p,26,0,TAU,40,INK,1.6,true)
	h.draw_colored_polygon(outline,hue)
	h.draw_polyline(outline,INK,5,true)
	h.draw_polyline(outline,GOLD,2,true)
	if id==0:
		h.draw_arc(p+Vector2.DOWN*6,9,PI,TAU,12,GOLD,3,true)
		h.draw_line(p+Vector2(-11,-7),p+Vector2(11,-7),GOLD,3)
	elif id==1:
		for dx in [-5,5]: h.draw_polyline(PackedVector2Array([p+Vector2(dx-6,4),p+Vector2(dx,-8),p+Vector2(dx+6,4)]),GOLD,3,true)
	elif id==2:
		for dx in [-6,6]:
			h.jewel(p.x+dx,p.y-6,4)
			h.draw_line(p+Vector2(dx,-4),p+Vector2(0,7),GOLD,2)
	else: h.draw_texture_rect(h.CREST,Rect2(p-Vector2(10,14),Vector2(20,24)),false)

static func draw(h: Parchment,w: Dictionary,id: int) -> void:
	var map := Rect2(28,152,486,308)
	h.panel(map,Color("dbbf88"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 642
	var river := PackedVector2Array()
	var border := PackedVector2Array()
	for i in 43:
		var t := float(i)/42
		river.append(Vector2(179+19*sin(5*t)+6*sin(16*t),154+t*304))
		border.append(Vector2(314+13*sin(t*7)+4*cos(36*t),154+t*304))
	h.draw_colored_polygon(PackedVector2Array([Vector2(309,154),Vector2(512,154),Vector2(512,312),Vector2(428,295),Vector2(326,245)]),Color("8c8f7658"))
	h.draw_colored_polygon(PackedVector2Array([Vector2(326,245),Vector2(428,295),Vector2(512,312),Vector2(512,458),Vector2(322,458)]),Color("81934f61"))
	h.draw_colored_polygon(PackedVector2Array([Vector2(30,154),Vector2(179,154),Vector2(195,292),Vector2(160,458),Vector2(30,458)]),Color("64734d46"))
	for i in 670:
		var p := Vector2(rng.randf_range(32,509),rng.randf_range(155,456))
		h.draw_line(p,p+Vector2(rng.randf_range(1,4),0.4),Color("6a4c2821"),1)
	for i in 30:
		var p := Vector2(47+rng.randf()*108,196+rng.randf()*70)
		if i>16: p = Vector2(219+rng.randf()*68,366+rng.randf()*66)
		h.draw_line(p,p+Vector2.DOWN*5,INK,1.4)
		h.draw_colored_polygon(PackedVector2Array([p+Vector2(-5,1),p+Vector2(0,-11),p+Vector2(5,1)]),Color("526443"))
	for i in 11:
		var p := Vector2(202+i*9,182+sin(i*4)*7)
		h.draw_polyline(PackedVector2Array([p+Vector2(-9,9),p+Vector2(0,-7-i%3*4),p+Vector2(12,9)]),Color("725b39"),1.5,true)
		h.draw_line(p+Vector2(2,-4),p+Vector2(3,6),Color("84684496"),3)
	h.draw_polyline(river,Color("526658"),9,true)
	h.draw_polyline(river,Color("7c9ca1"),6,true)
	h.draw_polyline(border,Color("8f573a"),1.6,true)
	h.draw_polyline(PackedVector2Array([Vector2(326,245),Vector2(428,295),Vector2(512,312)]),Color("8f573a"),1.6,true)
	for i in [1,2,3]:
		h.draw_dashed_line(PLACES[0],PLACES[i],INK,2,6)
	h.words(45,398,"N",14,INK,-1,true)
	h.jewel(51,420,9,INK)
	h.draw_line(Vector2(51,402),Vector2(51,438),INK,2)
	h.draw_line(Vector2(36,420),Vector2(66,420),INK,2)
	for i in 4:
		var p: Vector2 = PLACES[i]
		var caption: String = ["Amieiros","Brumal","Fontel","Vale do Trigo"][i]
		var bounds := Rect2(p-Vector2(58,25),Vector2(116,73))
		badge(h,p,3 if i<3 and w.regions[i].lord==-1 else i,i==id or bounds.has_point(h.hover))
		h.draw_rect(Rect2(p+Vector2(-55,26),Vector2(110,22)),Color("463722eb"))
		h.words(p.x-55,p.y+42,caption,14,Parchment.PALE,110,true,true)
		h.buttons.append([bounds,"d/select"+str(i) if i<3 else "realm"])
	if w.war:
		var a: Dictionary = w.war
		var fraction := clampf(a.time/a.duration,0,1) if a.stage==1 else (0.0 if a.stage==0 else 1.0)
		if a.incoming or a.stage==6: fraction = 1.0-fraction
		var mid: Vector2 = PLACES[3].lerp(PLACES[a.id],fraction)
		h.jewel(mid.x,mid.y,9,Color("421d1c"))
		h.jewel(mid.x,mid.y,6,Color("fff4bd"))
