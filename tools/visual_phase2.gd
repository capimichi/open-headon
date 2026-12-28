extends Node

## Phase 2 visual check: menu setup, GET star/timer, pause, WAR, game over,
## and the high-score table with name entry.

func _ready() -> void:
	await get_tree().process_frame
	var main := load("res://src/main.tscn").instantiate() as MainGameController
	get_tree().root.add_child(main)
	await get_tree().process_frame

	main.change_state(MainGameController.GameState.MAIN_MENU)
	await _settle()
	await _save("res://tools/shot_menu.png")

	main.player_count = 2
	main.match_mode = MatchRulesService.Mode.GET
	main.selected_level_id = 0
	main.change_state(MainGameController.GameState.MATCH_PLAYING)
	await _settle(12)
	var arena := main.active_arena_node as ArenaController
	if arena != null and arena.ships.size() > 0:
		# Put P1 next to the star so both are visible in the screenshot.
		arena.ships[0].position = arena.match_rules.star_position + Vector2(48.0, -10.0)
		for _i in range(3):
			await get_tree().physics_frame
	await _save("res://tools/shot_get.png")

	main._pause_game()
	await _settle(4)
	await _save("res://tools/shot_pause.png")
	main._resume_game()

	main.match_mode = MatchRulesService.Mode.WAR
	main.selected_level_id = 0
	main.change_state(MainGameController.GameState.MATCH_PLAYING)
	await _settle(8)
	await _save("res://tools/shot_war.png")

	main.last_result = {
		"mode": MatchRulesService.Mode.WAR,
		"player_count": 2,
		"winner_id": 1,
		"reason": "elimination",
		"score_p1": 1378,
		"score_p2": 941
	}
	main.change_state(MainGameController.GameState.GAME_OVER)
	await _settle()
	await _save("res://tools/shot_game_over.png")

	main._high_score_mode = MatchRulesService.Mode.WAR
	main._high_score_score = 1378
	main._name_entry_active = true
	main._name_buffer = "MICHELE"
	main.change_state(MainGameController.GameState.HIGH_SCORES)
	await _settle()
	await _save("res://tools/shot_high_scores.png")

	var before := _screenshot_files()
	main._save_screenshot()
	await get_tree().process_frame
	var after := _screenshot_files()
	print("screenshot test: saved=", after.size() > before.size(), " files=", after)

	get_tree().quit(0)

func _screenshot_files() -> Array:
	var files: Array = []
	var dir := DirAccess.open("user://")
	if dir != null:
		for file_name in dir.get_files():
			if file_name.begins_with("Head-On ") and file_name.ends_with(".bmp"):
				files.append(file_name)
	return files

func _settle(frames: int = 4) -> void:
	for _i in range(frames):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _save(path: String) -> void:
	var image := get_viewport().get_texture().get_image()
	image.save_png(path)
	print("saved ", path, " ", image.get_size())
