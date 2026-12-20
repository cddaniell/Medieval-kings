extends AudioStreamPlayer3D
## Short original mono impulses. The same player is reused between contacts.
var sounds := {}

func _ready() -> void:
	unit_size = 4
	max_distance = 26
	volume_db = -8
	for kind in ["Bloqueio","Toque"]:
		var metal: bool = kind=="Bloqueio"
		var clip := AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = 22050
		var bytes := PackedByteArray()
		bytes.resize(2*9702)
		var random := RandomNumberGenerator.new()
		random.seed = 458
		for i in 9702:
			var t := float(i)/clip.mix_rate
			var impulse := random.randf_range(-1,1)*exp(-90*t)
			for hz in ([874,1612,2398,3130] if metal else [124,149,255,475]):
				impulse += 0.22*sin(TAU*hz*t)*exp((-14 if metal else -30)*t)
			bytes.encode_s16(2*i,roundi(impulse*16200))
		clip.data = bytes
		sounds[kind] = clip

func contact(kind: String, point: Vector3, side: int) -> void:
	position = point+Vector3.UP
	stream = sounds[kind]
	pitch_scale = 1+0.042*side
	play()
