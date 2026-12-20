extends RefCounted
const Fencer := preload("res://systems/combat/fencer.gd")

static func animate(actor: Traveler, f: Fencer, motion: Vector2, dt: float) -> void:
	actor.position = Land.at(f.pos)
	actor.walk(motion,dt)
	actor.rotation.y = atan2(-f.facing.x,-f.facing.y)
	var t := f.elapsed
	var ready := smoothstep(0,0.30,t)*(1.0-smoothstep(0.56,0.94,t)) if f.phase=="cut" else 0.0
	var swing := smoothstep(0.31,0.56,t)
	var arc := f.side*ready*(0.88-1.44*swing)
	var recoil := sin(PI*t/0.39) if f.phase=="hit" else 0.0
	var lean := 0.22*sin(PI*t/0.48) if f.phase=="step" else 0.0
	actor.blend_joint("Spine",Vector3(0.25*recoil-lean-0.13*ready,arc*0.44,0.08*recoil),0.88)
	actor.pose("ArmR",0.32+ready*0.86,arc*0.5,-0.21-0.17*ready)
	actor.pose("ElbowR",0.90-ready*0.63)
	actor.pose("HandR",-0.72-0.64*ready,arc*0.29,0)
	actor.pose("ArmL",0.28+0.43*f.shield,-0.16,0.23+0.23*ready)
	actor.pose("ElbowL",0.84+0.31*f.shield)
	actor.pose("HandL",-0.10,0.24,-1.04)

static func blade(actor: Traveler) -> PackedVector3Array:
	# Bind-space endpoints from Atelier.kit, Blender Z-up to glTF Y-up.
	var index: int = actor.joints.HandR
	var rig := actor.rig
	var deform := rig.global_transform*rig.get_bone_global_pose(index)*rig.get_bone_global_rest(index).affine_inverse()
	return PackedVector3Array([deform*Vector3(-0.284,0.81,-0.115),deform*Vector3(-0.284,0.81,-0.804)])
