extends Node

## Phase 2 UI/flow test: menu setup, pause, match end, high-score entry.

var failures := 0
var main: MainGameController = null

func _ready() -> void:
	await get_tree().process_frame
	await _run()
	get_tree().paused = false
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _frames(count: int) -> void:
	for _i in range(count):
		await get_tree().physics_frame

func _key(code: int, unicode: int = 0) -> InputEventKey:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	event.unicode = unicode
	return event

func _run() -> void:
	var main_scene := load("res://src/main.tscn").instantiate() as MainGameController
	main = main_scene
	get_tree().root.add_child(main)
	await get_tree().process_frame
	await get_tree().physics_frame

	main.change_state(MainGameController.GameState.MAIN_MENU)
	await get_tree().process_frame
	_check(main.current_state == MainGameController.GameState.MAIN_MENU, "main menu entered")
	_check(main.player_count == 2, "default player count is 2")
	_check(main.match_mode == MatchRulesService.Mode.WAR, "default mode is WAR")

	var menu := _find_menu()
	_check(menu != null, "main menu scene is present")
	if menu != null:
		menu.selected_index = MainMenuController.Item.PLAYER
		menu.activate_selection()
		_check(menu.player_count == 1, "PLAYER selects one player")
		_check(menu.effective_mode() == MatchRulesService.Mode.GET, "one player forces GET")
		menu.activate_selection()
		_check(menu.player_count == 2, "PLAYER selects two players")
		_check(menu.effective_mode() == MatchRulesService.Mode.WAR, "two players allow WAR")
		menu.selected_index = MainMenuController.Item.START
		menu.activate_selection()
		await get_tree().process_frame
		_check(main.current_state == MainGameController.GameState.LEVEL_SELECT,
				"START opens the level select")
		_check(main.player_count == 2 and main.match_mode == MatchRulesService.Mode.WAR,
				"the menu settings reach the controller")

	print("MATCH + PAUSE")
	main.selected_level_id = 0
	main.change_state(MainGameController.GameState.MATCH_PLAYING)
	await get_tree().process_frame
	await get_tree().physics_frame
	_check(main.active_arena_node != null, "arena started")
	var arena := main.active_arena_node as ArenaController
	_check(arena != null and arena.game_mode == MatchRulesService.Mode.WAR, "arena uses WAR")
	_check(arena.player_count == 2, "arena uses two players")

	main._unhandled_input(_key(KEY_ESCAPE))
	_check(get_tree().paused, "ESC pauses the match")
	_check(main._pause_overlay != null, "exit-level overlay shown")
	main._unhandled_input(_key(KEY_N))
	_check(not get_tree().paused, "N resumes the match")
	_check(main._pause_overlay == null, "overlay removed on resume")

	main._unhandled_input(_key(KEY_ESCAPE))
	main._unhandled_input(_key(KEY_Y))
	await get_tree().process_frame
	_check(not get_tree().paused, "Y leaves the paused match")
	_check(main.current_state == MainGameController.GameState.LEVEL_SELECT, "Y returns to level select")

	print("GAME OVER + HIGH SCORE")
	main.selected_level_id = 0
	main.change_state(MainGameController.GameState.MATCH_PLAYING)
	await get_tree().process_frame
	await get_tree().physics_frame
	EventBus.match_finished.emit({
		"mode": MatchRulesService.Mode.GET,
		"player_count": 2,
		"winner_id": 1,
		"reason": "timer",
		"score_p1": 1000,
		"score_p2": 200
	})
	await get_tree().process_frame
	_check(main.current_state == MainGameController.GameState.GAME_OVER, "match_finished opens game over")
	_check(int(main.last_result.get("score_p1", 0)) == 1000, "game over keeps the scores")

	main._unhandled_input(_key(KEY_SPACE))
	await get_tree().process_frame
	_check(main.current_state == MainGameController.GameState.HIGH_SCORES, "continue opens high scores")
	_check(main._name_entry_active, "qualifying score asks for a name")
	_check(HighScoreService.qualifies(MatchRulesService.Mode.GET, 1000), "1000 qualifies for GET")

	main._unhandled_input(_key(KEY_A, 65))
	main._unhandled_input(_key(KEY_B, 66))
	_check(main._name_buffer == "AB", "name entry accepts letters")
	main._unhandled_input(_key(KEY_ENTER))
	await get_tree().process_frame
	_check(not main._name_entry_active, "name entry closes on ENTER")
	var entered := false
	for entry in HighScoreService.get_table:
		if str(entry.get("name", "")) == "AB" and int(entry.get("score", 0)) == 1000:
			entered = true
			break
	_check(entered, "score and name inserted in the GET table")

	main._unhandled_input(_key(KEY_ESCAPE))
	await get_tree().process_frame
	_check(main.current_state == MainGameController.GameState.MAIN_MENU, "high scores return to the menu")

	main.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

func _find_menu() -> MainMenuController:
	for child in main.ui_container.get_children():
		if child is MainMenuController:
			return child
	return null
