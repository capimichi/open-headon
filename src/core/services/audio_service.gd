extends Node

## Global sound manager playing SFX requests via AudioStreamPlayer pool.

var sfx_streams: Dictionary = {}
var player_pool: Array[AudioStreamPlayer] = []
const POOL_SIZE: int = 16

func _ready() -> void:
	_load_sound_assets()
	_create_player_pool()
	EventBus.play_sfx_requested.connect(_on_play_sfx_requested)

func _load_sound_assets() -> void:
	var sound_files = {
		"gun1Sound1": "res://assets/standard/combat/gun1Sound1.wav",
		"ric1": "res://assets/standard/combat/ric1.wav",
		"ric2": "res://assets/standard/combat/ric2.wav",
		"ric3": "res://assets/standard/combat/ric3.wav",
		"shipExp": "res://assets/standard/combat/shipExp.wav",
		"changeWeapon": "res://assets/standard/combat/changeWeapon.wav",
		"S1_1": "res://assets/standard/combat/S1_1.wav",
		"S1_2": "res://assets/standard/combat/S1_2.wav",
		"S2_1": "res://assets/standard/combat/S2_1.wav",
		"S2_2": "res://assets/standard/combat/S2_2.wav",
		"S2_3": "res://assets/standard/combat/S2_3.wav",
		"S2_4": "res://assets/standard/combat/S2_4.wav",
		"S3_1": "res://assets/standard/combat/S3_1.wav",
		"S3_2": "res://assets/standard/combat/S3_2.wav",
		"S4_1": "res://assets/standard/combat/S4_1.wav",
		"S4_2": "res://assets/standard/combat/S4_2.wav",
		"shipHit1": "res://assets/standard/ship/shipHit1.wav",
		"shipHit2": "res://assets/standard/ship/shipHit2.wav",
		"shipHitPLatform": "res://assets/standard/ship/shipHitPLatform.wav",
		"fuelFilling": "res://assets/standard/ship/fuelFilling.wav",
		"outOfWater": "res://assets/standard/ship/outOfWater.wav",
		"inToWater": "res://assets/standard/ship/inToWater.wav",
		"outOfControl": "res://assets/standard/ship/outOfControl.wav",
		"tick": "res://assets/standard/ui/tick.wav",
		"getit": "res://assets/standard/match/getit.wav"
	}
	
	for key in sound_files:
		var path = sound_files[key]
		if ResourceLoader.exists(path):
			sfx_streams[key] = load(path)
		else:
			push_warning("Sound file not found: " + path)

func _create_player_pool() -> void:
	for i in range(POOL_SIZE):
		var p = AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		player_pool.append(p)

func _on_play_sfx_requested(sfx_name: String, _pos: Vector2) -> void:
	if not sfx_streams.has(sfx_name):
		return
		
	var stream = sfx_streams[sfx_name]
	# Find an available player
	for p in player_pool:
		if not p.playing:
			p.stream = stream
			p.play()
			return
			
	# If all busy, steal the oldest
	player_pool[0].stream = stream
	player_pool[0].play()
