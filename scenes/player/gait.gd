extends RefCounted
## One cycle per pair of steps. Distances are in metres in the unscaled rig.
## -Z is forward, +X the character's left. Imported rest axes are aligned.
const THIGH := Vector3(0.003,-0.420,-0.013)
const SHIN := Vector3(0.0,-0.406,0.013)
const HIP := Vector3(0,0.928,0)
const UPPER := 0.42021
const LOWER := 0.40621
var knees := [Vector3.ZERO,Vector3.ZERO]
var heels := [Vector3.ZERO,Vector3.ZERO]
var phase := 0.27
var travel := 0.0
var running := 0.0
var activity := 0.0
var coast := 0.0
var in_air := 0.0
var impact := 0.0
var strike := false
var was_airborne := false
var stance := 0.59
var cycle_distance := 1.52
var velocity := 0.0
var settling := false
var stop_time := 0.42
var transfer := 0.0
var settle_age := 0.0
var closing_foot := 0
var last_ankles := [Vector3.ZERO,Vector3.ZERO]
var braking := 0.0
var turn := 0.0
var ankles := [Vector3.ZERO,Vector3.ZERO]
var toes := [0.0,0.0]
var supports := [false,false]
var locked_at := [Vector3.ZERO,Vector3.ZERO]

func advance(pace: float, dt: float, airborne: bool, yaw_error: float) -> void:
	var response := 1.0-exp(-dt*13.0)
	var last := velocity
	if not airborne and not was_airborne and pace<0.06 and last>=0.06 and activity>0.22 and not settling:
		# Bring the trailing foot in first. Offset the other heel in time,
		# keeping at least one boot on the ground during the final shift.
		settling = true
		settle_age = 0.0
		stop_time = lerpf(0.35,0.48,running)
		last_ankles.assign(ankles)
		closing_foot = 0 if ankles[0].y+ankles[0].z*0.11>ankles[1].y+ankles[1].z*0.11 else 1
	if pace>0.07 or airborne or settle_age>stop_time: settling = false
	if settling: settle_age += dt
	var planted_side := -1.0 if closing_foot==0 else 1.0
	transfer = lerpf(transfer,planted_side*0.026*sin(PI*minf(1.0,settle_age/stop_time)) if settling else 0.0,response)
	velocity = lerpf(velocity,pace,response)
	turn = lerpf(turn,clampf(yaw_error,-1.0,1.0),1.0-exp(-dt*8.0))
	running = lerpf(running,smoothstep(1.95,4.65,velocity),response)
	activity = lerpf(activity,smoothstep(0.04,1.23,pace),1.0-exp(-dt*(11.0 if pace>0.1 else 8.0)))
	coast = lerpf(coast,activity,1.0-exp(-dt*5.2))
	braking = lerpf(braking,clampf((last-pace)*0.45,-0.55,1.0),response)
	in_air = lerpf(in_air,float(airborne),1.0-exp(-dt*14.0))
	impact *= exp(-dt*11.0)
	if not airborne and was_airborne: impact = 1.0
	was_airborne = airborne
	cycle_distance = lerpf(1.51+0.23*clampf(velocity-1.65,-0.84,0.65),3.26,running)
	var prev := phase
	# The contact length stays bounded during changes of pace.
	stance = minf(0.61,lerpf(0.838,0.889,running)/cycle_distance)
	# During deceleration a lifted boot completes its swing before settling.
	var rate := minf(2.0,pace/cycle_distance)
	phase = fposmod(phase+dt*maxf(rate,activity*0.88)*(1.0-in_air),1.0)
	strike = not airborne and (impact==1.0 or (pace>0.25 and (prev>phase or (prev<0.5 and phase>=0.5))))
	travel = activity*(1.0-in_air)

func foot(i: int, origin: Vector3, basis: Basis, size: float, slope: bool) -> void:
	var side := 1.0 if i==0 else -1.0
	var q := fposmod(phase+i*0.5,1.0)
	var span := cycle_distance*stance
	var step := q/stance
	var swing := clampf((q-stance)/(1.0-stance),0.0,1.0)
	var up := sin(PI*swing)
	var front := lerpf(0.438,0.394,running)
	var z := (step-front)*span
	var toe := 0.19*(1.0-smoothstep(0.0,0.21,step))-0.52*smoothstep(0.52,1.0,step)
	var lift := maxf(0.0,-sin(toe))*0.218+maxf(0.0,sin(toe))*0.073
	if q>stance:
		z = (1.0-front-smoothstep(0.0,1.0,swing))*span
		z += up*(0.105+0.035*running)*cos(PI*swing)
		toe = lerpf(-0.52,0.19,smoothstep(0.13,0.89,swing))-up*(0.17+running*0.56)
		lift = lerpf(0.108,0.014,smoothstep(0.05,1.0,swing))+up*(0.058+running*0.222)*(1.0+0.47*cos(PI*swing))
	var foot_pos := Vector3(side*lerpf(0.122,0.077,travel)+side*up*travel*0.024,0,lerpf(side*0.061,z,travel))
	# Keep a stance ankle fixed in world space. Blend the anchor out before
	# toe-off or if the body makes a sharp change of course.
	var planted := step<1 and travel>0.52 and absf(turn)<0.44 and not settling
	if planted:
		var here := origin+basis*(foot_pos*size)
		if not supports[i] or here.distance_to(locked_at[i])>0.8: locked_at[i] = here
		var local: Vector3 = basis.transposed()*(locked_at[i]-origin)/size
		var weight := (1.0-smoothstep(0.68,1.0,step))*smoothstep(0.52,0.96,travel)
		weight *= 1.0-smoothstep(0.02,0.16,absf(foot_pos.z-local.z))
		foot_pos.x = lerpf(foot_pos.x,local.x,weight)
		foot_pos.z = lerpf(foot_pos.z,local.z,weight)
	supports[i] = planted
	var level := 0.0
	if slope and in_air<0.1:
		var world := origin+basis*(foot_pos*size)
		level = clampf((Land.height(Vector2(world.x,world.z))-origin.y)/size,-0.125,0.125)
	foot_pos.y = 0.102+lift*travel+level
	if settling:
		var hold := 0.0 if i==closing_foot else stop_time*0.45
		var step_in := smoothstep(hold,hold+stop_time*0.54,settle_age)
		var rest := Vector3(side*0.122,0.102+level,side*0.061)
		var distance: float = last_ankles[i].distance_to(rest)
		foot_pos = last_ankles[i].lerp(rest,step_in)
		foot_pos.y += sin(step_in*PI)*minf(0.052,distance*0.26)
	ankles[i] = foot_pos.lerp(Vector3(0.13*side,0.32+0.087*side,0.046-side*0.26),in_air)
	toes[i] = toe*travel-in_air*(0.42-side*0.26)

func pelvis(idle: float, effort: float) -> Vector3:
	var rhythm := (phase-stance*0.47)*TAU
	var sway := cos(rhythm)*lerpf(0.041,0.024,running)
	var bounce := lerpf(-0.045+0.029*cos(2.0*rhythm),-0.039-0.052*cos(2.0*rhythm),running)
	var pos := Vector3(lerpf(idle*0.032+transfer,sway,travel),lerpf(-0.015,bounce,travel),0.0)
	pos.y -= 0.102*impact+0.039*effort+0.042*maxf(0.0,braking)
	for i in 2:
		var delta: Vector3 = ankles[i]-Vector3((0.102 if i==0 else -0.102)+pos.x,0,0)
		# When accelerating the back heel can rise before allowing an
		# overextended leg to pull the entire body down.
		var reach := sqrt(maxf(0.19,0.824*0.824-delta.x*delta.x-delta.z*delta.z))
		var compensation := minf(0.118,maxf(0.0,pos.y+HIP.y-delta.y-reach-0.012))
		if delta.z>0.22 and travel>0.2:
			ankles[i].y += compensation
			delta.y += compensation
			toes[i] -= compensation*3.4
		pos.y = minf(pos.y,delta.y+reach-HIP.y)
	return pos

func solve(rig: Skeleton3D, joints: Dictionary, hips: Quaternion, offset: Vector3, i: int) -> void:
	var side := 1.0 if i==0 else -1.0
	var suffix := "L" if i==0 else "R"
	var ankle: Vector3 = ankles[i]
	var start := HIP+offset+hips*Vector3(side*0.102,0,0)
	var target := ankle-start
	var dist := clampf(target.length(),0.16,UPPER+LOWER-0.0002)
	var axis := target.normalized()
	var forward := Vector3(0.09*side,0,-1)
	var pole := (forward-axis*axis.dot(forward)).normalized()
	var along := (UPPER*UPPER-LOWER*LOWER+dist*dist)/(2*dist)
	var bend := sqrt(maxf(0.0,UPPER*UPPER-along*along))
	var thigh := axis*along+pole*bend
	var shin := axis*dist-thigh
	knees[i] = hips.inverse()*thigh
	heels[i] = hips.inverse()*(thigh+shin)
	var upper := Quaternion(Vector3(THIGH.x*side,THIGH.y,THIGH.z).normalized(),thigh.normalized())
	var lower := Quaternion(SHIN.normalized(),shin.normalized())
	var boot := Quaternion.from_euler(Vector3(toes[i],-side*(0.126-0.09*travel),0))
	rig.set_bone_pose_rotation(joints["Thigh"+suffix],hips.inverse()*upper)
	rig.set_bone_pose_rotation(joints["Knee"+suffix],upper.inverse()*lower)
	rig.set_bone_pose_rotation(joints["Foot"+suffix],lower.inverse()*boot)
