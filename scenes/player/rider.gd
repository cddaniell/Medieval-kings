extends RefCounted
## Reuse the two pasture actors. The owner of the mount remains a citizen or
## an envoy. This adds no headcount, simulated resource or campaign bonus.
const Gait := preload("res://scenes/player/gait.gd")

static func ride(fauna,slot: int,actor: Traveler,dt: float) -> void:
	var f: Dictionary = fauna.flock[slot]
	var horse: Node3D = f.model
	if not actor or not actor.visible or not actor.body.visible:
		if f.get("ridden",false): horse.visible = false
		f.ridden = false
		return
	if not f.get("ridden",false):
		f.footfall = 0.0
		f.pace = 0.0
		f.last = actor.position
	f.ridden = true
	horse.visible = true
	var dist: float = actor.position.distance_to(f.last)
	var turn := actor.rotation.y+PI*0.5
	f.last = actor.position
	f.pace = lerpf(f.pace,minf(dist/maxf(dt,0.001),4.1),1.0-exp(-dt*10))
	f.footfall += minf(dist,4.1*dt)*TAU/2.09
	var cycle: float = f.footfall
	var move := smoothstep(0.0,0.75,f.pace)
	var trot := smoothstep(1.7,3.0,f.pace)
	var lift := 0.006*sin(fauna.elapsed*2.4)+move*(0.019+trot*0.032)*sin(cycle*2)
	horse.position = actor.position+Vector3.UP*lift
	horse.rotation = Vector3(0.022*move*sin(cycle),turn,0)
	for j in 4:
		var pair: Array = f.legs[j]
		var phase := cycle+j%2*PI+(lerpf(1.58,PI,trot) if j>=2 else 0.0)
		var flex := maxf(0,cos(phase))
		pair[0].rotation.z = move*(0.35*sin(phase)+0.17*flex)
		pair[1].rotation.z = -0.56*move*flex
	f.head.rotation = Vector3(0,0.079*sin(fauna.elapsed*1.4),-0.075+0.068*move*cos(cycle*2.0))
	f.tail.rotation.y = 0.22*sin(fauna.elapsed*3.2)
	# The leg chains meet the saddle and stirrups in the character's local axes.
	var size := actor.body.scale.x
	actor.body.position = Vector3(0,1.624-0.824*size+lift+move*0.015*cos(cycle*2),0.141)
	actor.pose("Hips",0,0,0.025*sin(cycle)*move)
	actor.pose("Spine",-0.09+0.043*move*sin(cycle*2),0,-0.028*sin(cycle)*move)
	for i in 2:
		var side := 1.0 if i==0 else -1.0
		var suffix := "L" if i==0 else "R"
		var upper := Quaternion(Vector3(Gait.THIGH.x*side,Gait.THIGH.y,Gait.THIGH.z).normalized(),Vector3(side*0.327,-0.208,-0.175).normalized())
		var lower := Quaternion(Gait.SHIN.normalized(),Vector3(0.018*side,-0.383,0.131).normalized())
		var rig := actor.rig
		rig.set_bone_pose_rotation(actor.joints["Thigh"+suffix],upper)
		rig.set_bone_pose_rotation(actor.joints["Knee"+suffix],upper.inverse()*lower)
		rig.set_bone_pose_rotation(actor.joints["Foot"+suffix],lower.inverse()*Quaternion.from_euler(Vector3(0.06,-side*0.16,0)))
		actor.pose("Arm"+suffix,0.19+0.02*move*sin(cycle*2),0,side*0.31)
		actor.pose("Elbow"+suffix,0.84,side*0.035,-side*0.06)
		actor.pose("Hand"+suffix,0.03,0.16 if i==0 else -0.13,-0.33 if i==0 else 0.0)
		actor.pose("Fingers"+suffix,0,0,-side*1.05)
