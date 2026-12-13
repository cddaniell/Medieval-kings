class_name Ledger
extends RefCounted

static func can_pay(stock: Dictionary, bill: Dictionary) -> bool:
	for key in bill:
		if bill[key]<0 or stock.get(key,0)<bill[key]: return false
	return true

static func move(source: Dictionary, dest: Dictionary, bill: Dictionary) -> bool:
	if not can_pay(source,bill): return false
	for key in bill:
		source[key] -= bill[key]
		dest[key] = dest.get(key,0)+bill[key]
	return true

static func trade(s: Dictionary, key: String, buy: bool) -> String:
	if not key in ["madeira","pão"]: return "Mercadoria desconhecida."
	var src: Dictionary = s.merchant if buy else s.stock
	var dst: Dictionary = s.stock if buy else s.merchant
	var total := (int(s.prices[key])+int(buy))*5
	if src[key]<5: return "Saldo de mercadorias insuficiente."
	if (s.coins if buy else s.bank)<total: return "Cobre insuficiente."
	if buy and dst[key]+5>capacity(s,key): return "Depósito lotado."
	move(src,dst,{key:5})
	s.coins += -total if buy else total
	s.bank += total if buy else -total
	s.sales += int(not buy)
	return "Compra concluída." if buy else "Venda concluída."

static func capacity(s: Dictionary, key: String) -> int:
	return 200+200*s.counts.get("store",0)+(300*s.counts.get("barn",0) if key=="trigo" else 0)

static func daily(s: Dictionary) -> void:
	var need: int = s.people.size()
	var eaten := mini(need,s.stock["pão"])
	s.stock["pão"] -= eaten
	s.eaten += eaten
	s.mood = clampi(s.mood+(2+s.counts.get("inn",0) if need==eaten else -15),0,100)
	for key in s.prices:
		var target := clampi(12-int(s.stock[key]/12.0),2,12)
		s.prices[key] += signi(target-int(s.prices[key]))
