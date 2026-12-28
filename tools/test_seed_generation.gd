extends Node

## Slow end-to-end check of the F11 flow: start level 09 with a custom seed,
## wait for the worker thread (~0.8 s), then verify the arena uses the generated
## map. Run with `godot --headless --path . res://tools/test_seed_generation.tscn`.

const TEST_SEED: int = 0x12345678
const MAX_WAIT_FRAMES: int = 4800

var failures := 0

func _ready() -> void:
	await get_tree().process_frame
	FractalSeedService.reset()
	var main := load("res://src/main.tscn").instantiate() as MainGameController
	get_tree().root.add_child(main)
	await get_tree().process_frame

	FractalSeedService.entry_active = true
	FractalSeedService.typed_seed = TEST_SEED
	main.selected_level_id = 9
	main.change_state(MainGameController.GameState.MATCH_PLAYING)

	var frames := 0
	while main.active_arena_node == null and frames < MAX_WAIT_FRAMES:
		await get_tree().process_frame
		frames += 1
	_check(frames < MAX_WAIT_FRAMES, "generation finished before the timeout")

	if main.active_arena_node != null:
		var arena: ArenaController = main.active_arena_node
		var generator := arena.generator_override
		_check(generator != null, "arena received the generated override")
		if generator != null:
			_check(generator.seed_value == TEST_SEED, "generator used the typed seed")
			_check(arena.level_map.width == generator.width
					and arena.level_map.height == generator.height,
					"arena map size matches the generator")
			_check(arena.platforms.size() >= 1, "generated platforms were found")
			_check(not arena.ships.is_empty(), "ships were spawned")

	FractalSeedService.reset()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1
