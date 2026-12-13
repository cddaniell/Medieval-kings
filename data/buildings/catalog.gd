class_name Catalog
extends RefCounted

# id: [nome, raio de reserva, madeira, pedra, tábuas, camas, descrição]
const ITEMS := {
	"house":["Casa camponesa",4.3,12,4,2,5,"Acolhe uma família de 5 pessoas."],
	"camp":["Acampamento",3.2,6,0,0,2,"Abrigo provisório para 2 pessoas."],
	"wood":["Lenhador",3.5,8,2,0,0,"Colhe 6 madeiras da reserva florestal."],
	"saw":["Serraria",4.2,12,4,0,0,"Converte 3 madeiras em 6 tábuas."],
	"quarry":["Pedreira",3.7,8,0,0,0,"Extrai 4 pedras da jazida."],
	"store":["Armazém",4.4,10,4,3,0,"Amplia o limite de cada produto em 200."],
	"barn":["Celeiro",4.2,8,2,4,0,"Aumenta em 300 o espaço para trigo."],
	"farm":["Fazenda",4.7,10,2,1,0,"Cultiva até 8 trigos por ciclo. Prefere a várzea."],
	"mill":["Moinho",4.0,12,6,4,0,"Transforma 4 trigos em 6 farinhas."],
	"oven":["Padaria",4.1,8,8,3,0,"Assa 8 pães com 4 farinhas."],
	"market":["Mercado",3.4,8,2,2,0,"Negocie pão e madeira com os viajantes."],
	"well":["Poço",2.1,3,5,0,0,"Irrigação local. +2 trigos num raio de 25 m."],
	"inn":["Taverna",4.8,15,8,5,3,"Hospeda 3 pessoas e melhora o ânimo."],
	"hall":["Casa administrativa",4.9,16,10,6,0,"Permite adquirir a Margem Leste."],
	"bridge":["Ponte",2.0,12,4,6,0,"Clique no rio para ligar as margens."],
	"road":["Caminho de terra",1.0,0,1,0,0,"Trecho de 5 m. Acelera a circulação."],
}
const JOBS := {
	"wood":["Lenhador","floresta",6,"madeira",6],
	"saw":["Serrador","madeira",3,"tábuas",6],
	"quarry":["Mineiro","jazida",4,"pedra",4],
	"farm":["Lavrador","",0,"trigo",8],
	"mill":["Moleiro","trigo",4,"farinha",6],
	"oven":["Padeiro","farinha",4,"pão",8]
}
const STOCK := {"madeira":100,"pedra":40,"tábuas":30,"trigo":50,"farinha":0,"pão":100,"ferramentas":20}
const SEASONS := ["Primavera","Verão","Outono","Inverno"]
const HUB := Vector2(0,4)
const START := [
	["camp",-5,6,0.7], ["camp",7,10,-0.9], ["camp",-6,13,1.7],
	["camp",7,17,-1.9], ["camp",-6,20,2.4],
	["wood",-6,-2,0.85], ["inn",7,-3,-0.86], ["market",6,4,-1.3],
	["mill",-8,-25,0.32], ["bridge",38,-14,0.0]
]

static func cost(id: String) -> Dictionary:
	var entry: Array = ITEMS[id]
	return {"madeira":entry[2],"pedra":entry[3],"tábuas":entry[4]}

static func price_tag(id: String) -> String:
	var parts := PackedStringArray()
	var bill := cost(id)
	for key in bill:
		if bill[key]: parts.append("%d %s"%[bill[key],key])
	return "   ·   ".join(parts)
