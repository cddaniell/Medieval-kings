extends Node3D
## Two pivoting oak leaves. A saved game restores their final pose immediately.
var closed := false
var angle := 0.0

func create(w: Dictionary) -> void:
	position = Land.at(Settlement.Walls.point(w,0.5))
	rotation.y = atan2(w.a.y-w.b.y,w.b.x-w.a.x)
	for s in [-1,1]:
		var g := Craft.new()
		for i in 10:
			var x: float = (i+0.5)*0.225
			var h := 2.33+sqrt(maxf(0.0,5.05-pow(2.25-x,2)))
			g.box(Vector3(-x*s,h*0.5-0.1,0),Vector3(0.224,h+0.16,0.132),Craft.OAK.lightened(0.025*(i%3)))
		for y in [0.47,1.95,3.09]:
			g.box(Vector3(-1.14*s,y,0),Vector3(2.18,0.15,0.17),Craft.DARK)
			for j in 5:
				g.box(Vector3(-s*(0.22+j*0.45),y,0),Vector3(0.054,0.064,0.21),Craft.GOLD)
		g.spawn(self,Vector3(2.25*s,0,0))
	closed = w.get("closed",false)
	angle = 0.0 if closed else PI*0.5
	pose()
	set_process(false)

func close(value: bool) -> void:
	if closed==value: return
	closed = value
	set_process(true)

func pose() -> void:
	get_child(0).rotation.y = -angle
	get_child(1).rotation.y = angle

func _process(dt: float) -> void:
	var target := 0.0 if closed else PI*0.5
	angle = move_toward(angle,target,2.15*dt)
	pose()
	if angle==target: set_process(false)
