extends Node

## Captures the F11 generation status screen and the generated level 09 match.

const TEST_SEED: int = 12345678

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

	# Status screen while the worker thread runs.
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < 1500:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_save("res://tools/shot_seed_loading.png")

	while main.active_arena_node == null:
		await get_tree().process_frame
	for _i in range(12):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_save("res://tools/shot_seed_match.png")

	FractalSeedService.reset()
	get_tree().quit(0)

func _save(path: String) -> void:
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
