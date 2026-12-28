extends Node

## F11 seed entry on the level select plus ArenaController's generated-map
## override (small synthetic map, so no full generation in the tests).

var failures := 0

func _ready() -> void:
	await get_tree().process_frame
	await _test_level_select()
	await _test_arena_override()
	FractalSeedService.reset()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _key(keycode: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event

func _test_level_select() -> void:
	FractalSeedService.reset()
	var scene := load("res://src/ui/views/level_select.tscn").instantiate() as LevelSelectController
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	scene.selected_index = 9
	scene.show_thumbnail()
	_check(scene.thumbnail_rect.texture != null, "level 09 preview is loaded")
	_check(not scene.seed_text.visible, "seed line hidden without F11")
	_check(scene.seed_text.text == "Fractal Seed = 0", "zero seed shown")

	scene.handle_seed_input(_key(KEY_F11))
	_check(FractalSeedService.entry_active, "F11 enables the override")
	_check(scene.seed_text.visible, "seed line appears on level 09")
	_check(scene.seed_text.position.y == 186 + scene.thumbnail_rect.texture.get_height(),
			"seed line sits 186 px below the top of the preview")

	for keycode in [KEY_1, KEY_2, KEY_3, KEY_0]:
		scene.handle_seed_input(_key(keycode))
	_check(FractalSeedService.typed_seed == 1230, "digits are appended")
	_check(scene.seed_text.text == "Fractal Seed = 1230", "line tracks the seed")
	_check(scene.seed_text.position.x == int(323.0 - 2.5 * 19),
			"the original positions it at ftol(323 - 2.5 * len)")

	scene.handle_seed_input(_key(KEY_BACKSPACE))
	_check(FractalSeedService.typed_seed == 123, "backspace edits the seed")

	# Digits are only accepted while level 09 is selected.
	scene.selected_index = 8
	scene.show_thumbnail()
	_check(not scene.seed_text.visible, "seed line hidden on other levels")
	scene.handle_seed_input(_key(KEY_7))
	_check(FractalSeedService.typed_seed == 123, "digits ignored on other levels")

	scene.handle_seed_input(_key(KEY_F11))
	_check(not FractalSeedService.entry_active, "F11 disables the override")

	scene.queue_free()
	await get_tree().process_frame

func _test_arena_override() -> void:
	var generator := FractalLevelGenerator.new(0x12345678)
	generator.width = 256
	generator.height = 160
	generator.logic = PackedByteArray()
	generator.logic.resize(generator.width * generator.height)
	generator.visual = PackedByteArray()
	generator.visual.resize(generator.width * generator.height)
	generator.visual.fill(0xCD)
	# A single 64x5 platform with ground underneath.
	for row in range(5):
		for x in range(64):
			var idx := (100 + row) * generator.width + 50 + x
			generator.logic[idx] = 0x81
			generator.visual[idx] = 0xE3 + row
	for y in range(105, generator.height):
		for x in range(generator.width):
			generator.logic[y * generator.width + x] = 0x80
			generator.visual[y * generator.width + x] = 0xF9

	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 9
	scene.player_count = 1
	scene.layout = "single"
	scene.generator_override = generator
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	_check(scene.level_map != null and scene.level_map.width == 256
			and scene.level_map.height == 160, "arena uses the generated map size")
	_check(scene.map_size == Vector2i(256, 160), "arena world size from the generator")
	_check(scene.platforms.size() == 1, "one generated platform found")
	var background := scene.world_root.get_node_or_null("Background") as Sprite2D
	_check(background != null and background.texture.get_size() == Vector2(256, 160),
			"generated visual texture is used as the background")
	var ship: ShipController = scene.ships[0]
	_check(is_equal_approx(ship.position.x, 82.0), "spawn x is the platform centre")
	_check(is_equal_approx(ship.position.y, 92.0), "spawn y is 8 px above the top row")

	scene.queue_free()
	await get_tree().process_frame
