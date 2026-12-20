extends Parchment
var bout
var keys: Bindings

func _draw() -> void:
	if not bout.active: return
	var cx := size.x*0.5
	for i in 2:
		var x := 32.0 if i==0 else size.x-308.0
		var f = bout.team[i]
		panel(Rect2(x,26,276,77))
		words(x+14,52,"Companhia do vale" if not i else "Guarda do passo",17,PALE,-1,true)
		for j in 2:
			var y := 64+j*15
			draw_rect(Rect2(x+14,y,248,9),Color("383a30"))
			draw_rect(Rect2(x+14,y,2.48*(f.stamina if j else f.health),9),GREEN if j else Color("cb6951"))
	var note: String = bout.result if bout.result else (bout.note if bout.timer>0 else "Pátio de treino")
	panel(Rect2(cx-154,26,308,51))
	words(cx-150,59,note,21,GOLD,300,true,true)
	panel(Rect2(cx-463,size.y-75,926,49))
	var help := "Clique esquerdo   Golpe     •     %s / %s   Lado     •     Direito   Escudo     •     %s   Esquiva     •     %s   Sair"%[keys.label(KEY_A),keys.label(KEY_D),keys.label(KEY_SPACE),keys.label(KEY_G)]
	if bout.result: help = "Enter   Novo duelo      •      %s   Voltar ao vale"%keys.label(KEY_G)
	words(cx-460,size.y-44,help,17,PALE,920,false,true)
