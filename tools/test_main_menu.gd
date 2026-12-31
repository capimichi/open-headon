extends Node

## Main menu (state 2) regression test: item table, value strips, marker
## positions and fade, navigation, and the MainGameController integration.
## Run with `godot --headless --path . res://tools/test_main_menu.tscn`.

var failures := 0
var _signals: Array[String] = []

func _ready() -> void:
	await get_tree().process_frame
	await _test_layout()
	await _test_navigation()
	await _test_values()
	await _test_signals()
	await _test_fade()
	await _test_main_flow()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _spawn_menu() -> MainMenuController:
	var scene := load("res://src/ui/views/main_menu.tscn").instantiate() as MainMenuController
	get_tree().root.add_child(scene)
	return scene

func _region(rect: TextureRect) -> Rect2:
	var atlas := rect.texture as AtlasTexture
	if atlas == null:
		return Rect2()
	return atlas.region

func _test_layout() -> void:
	var menu := _spawn_menu()
	await get_tree().process_frame

	_check(menu.selected_index == MainMenuController.Item.START,
			"the cursor starts on START (index 3)")
	_check(menu.player_count == 2 and menu.mode == MatchRulesService.Mode.WAR,
			"the original defaults are two players and WAR")

	_check(menu.player_value.position == Vector2(225, 141), "PLAYER strip at (225,141)")
	_check(menu.mode_value.position == Vector2(226, 176), "MODE strip at (226,176)")
	_check(_region(menu.player_value) == Rect2(0, 20, 191, 20),
			"two-player band of the value sheet")
	_check(_region(menu.mode_value) == Rect2(0, 40, 191, 21),
			"WAR band of the value sheet")
	_check(menu.mode_value.size == Vector2(191, 21), "WAR band is 21 px tall")

	var positions := menu.marker_positions()
	_check(positions[0] == Vector2(241, 243), "marker left of START (253,255)")
	_check(positions[1] == Vector2(376, 243), "marker mirrored at 640 - x")
	_check(menu.cursor_left.position == positions[0], "scene marker uses the table")
	_check(menu.cursor_right.position == positions[1], "right marker is mirrored")
	_check(menu.cursor_right.flip_h, "right marker is flipped")

	menu.queue_free()
	await get_tree().process_frame

func _test_navigation() -> void:
	var menu := _spawn_menu()
	await get_tree().process_frame

	menu.move_selection(1)
	_check(menu.selected_index == MainMenuController.Item.HIGHSCORE, "down moves to HIGHSCORE")
	menu.move_selection(1)
	_check(menu.selected_index == MainMenuController.Item.EXIT, "down moves to EXIT")
	menu.move_selection(1)
	_check(menu.selected_index == MainMenuController.Item.PLAYER, "down wraps to PLAYER")
	menu.move_selection(-1)
	_check(menu.selected_index == MainMenuController.Item.EXIT, "up wraps to EXIT")
	menu.move_selection(-1)
	_check(menu.selected_index == MainMenuController.Item.HIGHSCORE, "up moves to HIGHSCORE")

	menu.selected_index = MainMenuController.Item.MODE
	menu._update_cursor()
	var positions := menu.marker_positions()
	_check(positions[0] == Vector2(191, 174), "MODE marker left of (203,186)")
	_check(positions[1] == Vector2(426, 174), "MODE marker mirrored")

	menu.queue_free()
	await get_tree().process_frame

func _test_values() -> void:
	var menu := _spawn_menu()
	await get_tree().process_frame

	menu.selected_index = MainMenuController.Item.PLAYER
	menu.activate_selection()
	_check(menu.player_count == 1, "PLAYER toggles to one player")
	_check(_region(menu.player_value) == Rect2(0, 0, 191, 20), "one-player band")
	_check(_region(menu.mode_value) == Rect2(0, 61, 191, 20),
			"WAR is not shown with one player")
	_check(menu.mode_value.size == Vector2(191, 20), "GET band is 20 px tall")
	_check(menu.effective_mode() == MatchRulesService.Mode.GET,
			"one player resolves to GET")

	# MODE cycles GET! -> WAR! -> MULTIPLAYER -> GET! (multiplayer is the
	# port's third value); with one player WAR is skipped.
	menu.selected_index = MainMenuController.Item.MODE
	menu.activate_selection()
	_check(menu.online_mode and menu.player_count == 2,
			"one player, MODE -> MULTIPLAYER forces two players")
	_check(menu.effective_mode() == MatchRulesService.Mode.WAR, "MULTIPLAYER plays WAR")
	_check(menu.saved_player_count() == 1, "the one-player choice is saved")
	_check(not menu.mode_value.visible, "value strip hidden for MULTIPLAYER")
	_check(menu._mode_text.visible and menu._mode_text.text == MainMenuController.MULTIPLAYER_TEXT and menu._mode_text.text == "MODE: MULTIPLAYER",
			"bitmap text MULTIPLAYER shown")
	_check(menu._mode_text.position == MainMenuController.MULTIPLAYER_TEXT_POS,
			"text sits after the baked MODE: label")
	_check(_region(menu.player_value) == Rect2(0, 20, 191, 20),
			"online shows the two-player band")
	menu.selected_index = MainMenuController.Item.PLAYER
	menu.activate_selection()
	_check(menu.player_count == 2, "PLAYER stays 2 while online")
	_check(menu.saved_player_count() == 2, "PLAYER toggles the saved choice instead")
	menu.activate_selection()
	_check(menu.saved_player_count() == 1, "saved choice back to 1")
	menu.selected_index = MainMenuController.Item.MODE
	menu.activate_selection()
	_check(not menu.online_mode and menu.mode == MatchRulesService.Mode.GET,
			"MULTIPLAYER -> GET")
	_check(menu.player_count == 1, "leaving MULTIPLAYER restores the saved choice")
	_check(menu.mode_value.visible and _region(menu.mode_value) == Rect2(0, 61, 191, 20),
			"GET band back")
	_check(not menu._mode_text.visible, "MULTIPLAYER text hidden")

	menu.selected_index = MainMenuController.Item.PLAYER
	menu.activate_selection()
	_check(menu.player_count == 2, "PLAYER toggles back to two players")
	_check(_region(menu.player_value) == Rect2(0, 20, 191, 20), "two-player band again")

	menu.selected_index = MainMenuController.Item.MODE
	menu.activate_selection()
	_check(menu.mode == MatchRulesService.Mode.WAR and not menu.online_mode,
			"MODE toggles back to WAR")
	_check(_region(menu.mode_value) == Rect2(0, 40, 191, 21), "WAR band is used")
	_check(menu.effective_mode() == MatchRulesService.Mode.WAR,
			"two players keep WAR")
	menu.activate_selection()
	_check(menu.online_mode and menu.mode == MatchRulesService.Mode.WAR,
			"two players, MODE -> MULTIPLAYER")
	_check(menu.saved_player_count() == 2, "two players are the saved choice")
	menu.activate_selection()
	_check(not menu.online_mode and menu.mode == MatchRulesService.Mode.GET
			and menu.player_count == 2, "two players, MULTIPLAYER -> GET")

	menu.queue_free()
	await get_tree().process_frame

func _test_signals() -> void:
	var menu := _spawn_menu()
	await get_tree().process_frame
	_signals.clear()
	menu.start_requested.connect(func(): _signals.append("start"))
	menu.options_requested.connect(func(): _signals.append("options"))
	menu.high_scores_requested.connect(func(): _signals.append("highscores"))
	menu.exit_requested.connect(func(): _signals.append("exit"))

	for item in [MainMenuController.Item.START, MainMenuController.Item.OPTIONS,
			MainMenuController.Item.HIGHSCORE, MainMenuController.Item.EXIT]:
		menu.selected_index = item
		menu.activate_selection()
	_check(_signals == ["start", "options", "highscores", "exit"],
			"each item emits its own signal")
	menu.selected_index = MainMenuController.Item.START
	menu.activate_selection()
	_check(menu._input_delay == 0.0, "an action resets the input lockout")
	_check(menu._blink == MainMenuController.BLINK_START, "an action restarts the fade")

	menu.queue_free()
	await get_tree().process_frame

func _test_fade() -> void:
	var menu := _spawn_menu()
	await get_tree().process_frame

	menu._blink = 127.0
	_check(menu.marker_color() == Color8(1, 1, 1), "index 127 is #010101")
	menu._blink = 88.0
	_check(menu.marker_color() == Color8(254, 254, 254), "index 88 is #fefefe")
	menu._blink = 100.0
	_check(menu.marker_color() == Color8(228, 228, 228), "index 100 is #e4e4e4")

	menu.queue_free()
	await get_tree().process_frame

func _test_main_flow() -> void:
	var main := load("res://src/main.tscn").instantiate() as MainGameController
	get_tree().root.add_child(main)
	await get_tree().process_frame

	main.change_state(MainGameController.GameState.MAIN_MENU)
	await get_tree().process_frame
	var menu := _find_menu(main)
	_check(menu != null, "main menu scene is instantiated")
	_check(menu != null and menu.selected_index == MainMenuController.Item.START,
			"the main menu opens on START")
	var labels := 0
	for child in main.ui_container.get_children():
		if child is Label:
			labels += 1
	_check(labels == 0, "no ad-hoc labels are added over the menu art")

	if menu != null:
		menu.player_count = 1
		menu.selected_index = MainMenuController.Item.START
		menu.activate_selection()
		await get_tree().process_frame
		_check(main.current_state == MainGameController.GameState.LEVEL_SELECT,
				"START opens the level select")
		_check(main.player_count == 1 and main.match_mode == MatchRulesService.Mode.GET,
				"the menu hands the effective mode to the match")

		var level_select := _find_level_select(main)
		_check(level_select != null, "level select scene is present")
		if level_select != null:
			level_select.back_requested.emit()
			await get_tree().process_frame
			var back := _find_menu(main)
			_check(main.current_state == MainGameController.GameState.MAIN_MENU,
					"Escape returns to the main menu")
			_check(back != null and back.selected_index == MainMenuController.Item.START,
					"state 3 returns with the cursor on START (DAT_0042a0b8 = 3)")

	main.queue_free()
	await get_tree().process_frame

func _find_menu(main: MainGameController) -> MainMenuController:
	for child in main.ui_container.get_children():
		if child is MainMenuController:
			return child
	return null

func _find_level_select(main: MainGameController) -> LevelSelectController:
	for child in main.ui_container.get_children():
		if child is LevelSelectController:
			return child
	return null
