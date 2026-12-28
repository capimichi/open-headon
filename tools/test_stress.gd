extends Node

## Randomized soak test: two ships, weapons, water and layout switches.

func _ready() -> void:
	await get_tree().process_frame
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 0
	scene.player_count = 2
	scene.layout = "vertical"
	scene.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(scene)
	await get_tree().process_frame

	var rng := RandomNumberGenerator.new()
	rng.seed = 1234567
	var actions := ["p1_thrust", "p1_left", "p1_right", "p1_gun", "p1_special",
		"p2_thrust", "p2_left", "p2_right", "p2_gun", "p2_special"]

	for frame in range(1200):
		for action in actions:
			if rng.randf() < 0.04:
				if Input.is_action_pressed(action):
					Input.action_release(action)
				else:
					Input.action_press(action)
		await get_tree().physics_frame
		if frame == 400:
			scene.set_layout("horizontal")
		elif frame == 800:
			scene.set_layout("vertical")

	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame
	print("soak done: ships=%d alive=%s lives=%s" % [
		scene.ships.size(),
		str(scene.ships.map(func(s): return s.state.is_alive)),
		str(scene.ships.map(func(s): return s.state.lives))
	])
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0)
