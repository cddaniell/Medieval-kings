extends Node3D
## Small local animation flocks. These are scenery, not resources for the economy.
const HERD := preload("res://assets/animals/pastures.glb")
const PLACES := [
	["Hen",1.8,6.6],["Hen",0.9,7.1],["Hen",3.2,7.4],
	["Courser",11.1,6.3],["Cat",2.4,1.6],["Hound",-2.1,-3.7],
	["Ewe",-10.7,-6.8],["Ewe",-9.9,-9.4],["Ewe",-12.6,-5.3],
	["Goat",11.6,-7.9],["Goat",14.0,-9.2],["Courser",20,-9],
	["Cow",22.4,4.3],["Cow",23,1.2],["Sow",-10.4,17.5],["Sow",-11.9,19.3],
	["Buck",14,-32],["Buck",-24,-35],["Hare",-13,10.2],["Hare",46,7],
	["Mallard",38,-9],["Mallard",36,-10],["Goose",39,-20],["Goose",40,-23],
	["Swallow",0,-2],["Swallow",5,-6],["Swallow",-6,-5],["Swallow",-2,-16]
]
var buildings := []
var wall_cells := {}
var quality := 2
var flock := []
var elapsed := 0.0

func _ready() -> void:
	var collection := HERD.instantiate()
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/materials/cloth.gdshader")
	material.set_shader_parameter("textile",false)
	material.set_shader_parameter("weave",preload("res://assets/characters/weave.png"))
	for i in PLACES.size():
		var row: Array = PLACES[i]
		var species: String = row[0]
		var animal := collection.get_node(species).duplicate() as Node3D
		add_child(animal)
		var legs := []
		for limb in ["FL","FR","HL","HR"]:
			var joint := animal.get_node_or_null(species+limb) as Node3D
			if joint: legs.append([joint,joint.get_child(0) if joint.get_child_count() else null])
		var origin := Vector2(row[1],row[2])
		flock.append({"model":animal,"species":species,"origin":origin,"legs":legs,
			"head":animal.get_node_or_null(species+"Neck"),"tail":animal.get_node_or_null(species+"Tail"),
			"angle":i*1.23,"phase":i*4.91,"pos":origin,"direction":i*1.23,
			"rest":0.4+0.4*(i%6),"stride":float(i),"speed":0.0,"walk":0.0,"cycles":0,"pending":0.0,"wet":species in ["Goose","Mallard"],"flying":species=="Swallow"})
		for part: MeshInstance3D in animal.find_children("*","MeshInstance3D",true,false):
			part.visibility_range_end = 108
			part.material_override = material
	collection.free()
	animate(0.0,Vector2.ZERO)

func crowded(p: Vector2) -> bool:
	if wall_cells.has(Vector2i(p.round())): return true
	for b in buildings:
		if b.kind not in ["road","bridge"] and p.distance_squared_to(b.pos)<pow(Catalog.ITEMS[b.kind][1]-0.4,2): return true
	return false

func animate(dt: float, focus: Vector2) -> void:
	elapsed += dt
	for i in flock.size():
		var f: Dictionary = flock[i]
		if f.get("ridden",false): continue
		var model: Node3D = f.model
		var d := focus.distance_to(f.origin)
		model.visible = d < 30+quality*18 and (quality>0 or i%2==0)
		if not model.visible: continue
		f.pending += dt
		if dt>0 and d>31 and (Engine.get_process_frames()+i)%4!=0: continue
		var t: float = elapsed+f.phase
		var step: float = f.pending
		f.pending = 0.0
		var center: Vector2 = f.origin
		if f.flying:
			var arc := t*0.71+0.17*sin(t*0.84)
			var dir := Vector2(-sin(arc)*9,cos(arc)*5.4)
			model.position = Vector3(center.x+cos(arc)*9,6.8+1.87*sin(arc*0.64)+i%3,center.y+sin(arc)*5.4)
			model.rotation = Vector3(0.28+0.19*sin(arc*1.64), -dir.angle(),cos(arc*0.64)*0.2)
			var wing := sin(t*26+sin(t*2.0))*0.81*smoothstep(-0.58,0.21,cos(t*1.9))+0.09
			for j in 2: f.legs[j][0].rotation.x = (-1 if j==0 else 1)*wing
			continue
		if f.wet:
			var swim := t*0.32+0.17*sin(t*1.25)
			model.position = Vector3(center.x+cos(swim)*1.35,-0.705+sin(t*2.35)*0.016,center.y+sin(swim)*2.1)
			model.rotation.x = 0.061*sin(t*2.27)
			model.rotation.y = -Vector2(-sin(swim)*1.35,cos(swim)*2.1).angle()
			f.head.rotation.z = sin(t*1.41)*0.17
			continue
		for iteration in maxi(1,ceili(step/0.06)):
			roam(f,step/maxi(1,ceili(step/0.06)),t)
		pose_animal(f,model,t)

# Gait depends on actual displacement. A turn precedes each short walk.
# Staggered stops leave time to graze, peck, look around and flick a tail.
func roam(f: Dictionary, dt: float, t: float) -> void:
	var small: bool = f.species in ["Hen","Cat","Hare"]
	var pace := (0.43 if small else 0.64)*(0.93+0.12*cos(t*1.73))
	var pos: Vector2 = f.pos
	f.rest -= dt
	if f.rest<=0 and f.walk<=0:
		f.cycles += 1
		var a: float = f.angle+f.cycles*2.398
		var goal: Vector2 = f.origin+Vector2.from_angle(a)*(0.59 if small else 1.14)
		if crowded(goal):
			goal = f.origin+Vector2.from_angle(a+1.83)
		f.direction = (goal-pos).angle()
		f.walk = pos.distance_to(goal)
	var diff := angle_difference(f.angle,f.direction)
	var turn_rate := 3.3 if small else 1.85
	f.angle = wrapf(f.angle+clampf(diff*(1.0-exp(-dt*4.3)),-turn_rate*dt,turn_rate*dt),-PI,PI)
	var target := pace*(1.0-smoothstep(0.23,1.4,absf(diff)))*smoothstep(0.0,0.31,f.walk)
	f.speed = move_toward(f.speed,target,dt*1.06)
	var moved: float = f.speed*dt
	var next := pos+Vector2.from_angle(f.angle)*moved
	var obstructed := false
	if founder_xz.is_finite() and next.distance_squared_to(founder_xz)<3.25:
		var radii: Vector2 = HULLS.get(f.species,Vector2(.47,.37))
		var delta := ((founder_xz-next).rotated(-f.angle)/radii).length_squared()
		obstructed = delta<1.0 and delta<((founder_xz-pos).rotated(-f.angle)/radii).length_squared()
	if not obstructed and (not crowded(next) or crowded(pos)):
		f.pos = next
		f.walk -= moved
		var size := 0.41 if small else (1.8 if f.species in ["Courser","Cow","Buck"] else 1.09)
		f.stride += TAU*moved/size
	else: f.walk = 0
	if f.walk<0.054 and f.rest<=0:
		f.walk = 0
		f.rest = 2.6+1.5*sin(t*1.33+f.phase)
		f.direction = f.angle+0.32*cos(t*1.74)

func pose_animal(f: Dictionary,model: Node3D,t: float) -> void:
	var moving := smoothstep(0.0,0.42,f.speed)
	var cycle: float = f.stride
	model.visible = not crowded(f.pos)
	model.position = Land.at(f.pos)
	model.rotation.y = -f.angle
	model.rotation.x = moving*sin(cycle)*0.034
	model.position.y += 0.004*sin(t*2.2)+0.014*moving*sin(cycle*2)
	if f.species=="Hare": model.position.y += 0.156*pow(maxf(sin(cycle),0.0),2)*moving
	for j in f.legs.size():
		var l: Array = f.legs[j]
		var stride := cycle+(0.0 if j%2==0 else PI)+(1.55 if j>=2 else 0.0)
		if f.species=="Hare": stride = cycle+(PI if j>=2 else 0.0)
		var swing := maxf(0.0,cos(stride))
		l[0].rotation.z = (sin(stride)*0.27+0.11*swing)*moving
		if l[1]: l[1].rotation.z = -swing*0.44*moving
	if f.tail:
		var wag := 0.56 if f.species=="Hound" else 0.24
		f.tail.rotation.y = sin(t*3.2+sin(t*2.0))*wag*(0.63+0.35*cos(t*1.82))
	if f.head:
		var peck := 6.8 if f.species=="Hen" else 1.57
		var graze := smoothstep(-0.71,0.96,sin(t*peck+sin(t*0.74)))
		f.head.rotation.y = sin(t*1.31)*0.15+clampf(angle_difference(f.angle,f.direction),-0.4,0.4)*0.46
		f.head.rotation.z = -0.066+0.047*sin(t*3.4)-(1.0-moving)*(0.069+0.77*graze)+moving*0.044*cos(cycle*2)

# Footprint in the animal's local XZ axes including clearance for the player.
# Permit steps out of an overlap (e.g. after loading a save in a pasture).
const HULLS := {
	"Courser":Vector2(1.61,0.74),"Cow":Vector2(1.55,0.76),"Buck":Vector2(1.36,0.66),
	"Ewe":Vector2(1.04,0.59),"Goat":Vector2(1.01,0.56),"Sow":Vector2(1.10,0.63),
	"Hound":Vector2(0.86,0.46)
}
var founder_xz := Vector2.INF

func blocks_step(before: Vector2, after: Vector2) -> bool:
	for creature in flock:
		if not HULLS.has(creature.species): continue
		var animal: Node3D = creature.model
		if not animal.visible: continue
		var center := Vector2(animal.position.x,animal.position.z)
		if center.distance_squared_to(after)>3.25: continue
		if creature.species=="Courser": center += Vector2.from_angle(-animal.rotation.y)*0.17
		var radii: Vector2 = HULLS[creature.species]
		var goal := ((after-center).rotated(animal.rotation.y)/radii).length_squared()
		if goal<1.0 and goal<((before-center).rotated(animal.rotation.y)/radii).length_squared():
			return true
	return false
