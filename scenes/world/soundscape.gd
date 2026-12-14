class_name Soundscape
extends Node
var music: AudioStreamPlayer
var air: AudioStreamPlayer
var foot: AudioStreamPlayer
var chime: AudioStreamPlayer

func _ready() -> void:
	music = channel(preload("res://assets/audio/vale.ogg"),-12)
	air = channel(preload("res://assets/audio/brisa.ogg"),-6)
	foot = channel(preload("res://assets/audio/passo.wav"),-10)
	chime = channel(preload("res://assets/audio/sino.wav"),-16)
	if DisplayServer.get_name()!="headless":
		music.play()
		air.play()

func bell() -> void:
	if DisplayServer.get_name()!="headless": chime.play()

func silence() -> void:
	for player in [music,air,foot,chime]: player.stop()

func channel(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_db = db
	add_child(audio)
	return audio

func update(strike: bool, running: float, on_road: bool, hour: float) -> void:
	if DisplayServer.get_name()=="headless": return
	air.volume_db = -6 if hour>5 and hour<20 else -20
	if strike:
		foot.pitch_scale = randf_range(0.85,1.04) if on_road else randf_range(1.1,1.24)
		foot.volume_db = lerpf(-11.0,-7.2,running)+randf_range(-0.8,0.8)
		foot.play()
