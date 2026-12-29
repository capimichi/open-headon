extends Node

## Options screen (state 6, FUN_0040f390) regression test: layout and value
## strips, key names, marker positions and fade, navigation, column toggle,
## MUSIC/DUALHEAD deny, SPLIT band, capture flow with consumed events and
## wait-for-release, remap applied only after RETURN, save on exit and the
## MainGameController integration (OPTIONS opens the screen, return lands on
## OPTIONS, horizontal split launches a horizontal arena).
## Run with `godot --headless --path . res://tools/test_options.tscn`.

const TEST_PATH := "user://test_options_config.json"

var failures := 0
var _signals: Array[String] = []
var _saved_get: Array
var _saved_war: Array
var _orig_split: String

func _ready() -> void:
	_saved_get = HighScoreService.get_table.duplicate(true)
	_saved_war = HighScoreService.war_table.duplicate(true)
	_orig_split = ConfigService.config.split
	await get_tree().process_frame
	if not EventBus.play_sfx_requested.is_connected(_on_sfx):
		EventBus.play_sfx_requested.connect(_on_sfx)
	_reset_state()

	await _test_layout()
	await _test_navigation_and_column()
	await _test_values_and_deny()
	await _test_capture()
	await _test_held_keys()
	await _test_exit_and_reapply()
	await _test_main_flow()

	EventBus.play_sfx_requested.disconnect(_on_sfx)
	_cleanup_files()
	HighScoreService.get_table = _saved_get
	HighScoreService.war_table = _saved_war
	ConfigService.config = GameConfig.defaults()
	ConfigService.config.split = _orig_split
	ConfigService.set_storage_path(ConfigService.HEADLESS_TEST_PATH, false)
	ConfigService.apply()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _on_sfx(name: String, _position: Vector2) -> void:
	_signals.append("sfx:" + name)

func _cleanup_files() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		var path: String = TEST_PATH + suffix
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

## Fresh defaults, test storage path, save enabled.
func _reset_state() -> void:
	ConfigService.set_storage_path(TEST_PATH, true)
	_cleanup_files()
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	_signals.clear()

func _spawn() -> OptionsScreenController:
	var scene := load("res://src/ui/views/options.tscn").instantiate() as OptionsScreenController
	scene.back_requested.connect(func(): _signals.append("back"))
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	return scene

func _region(rect: TextureRect) -> Rect2:
	var atlas := rect.texture as AtlasTexture
	if atlas == null:
		return Rect2()
	return atlas.region

func _press_key(keycode: Key, pressed: bool, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.location = location
	event.pressed = pressed
	get_viewport().push_input(event)
	return event

func _has_side(action: String, keycode: int, side: int) -> bool:
	for pair in KeyboardStateService.bindings_for(action):
		if pair.x == keycode and pair.y == side:
			return true
	return false

func _key_event(keycode: Key, pressed: bool, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.location = location
	event.pressed = pressed
	return event

func _fire(screen: OptionsScreenController) -> void:
	screen._input_delay = MainMenuController.INPUT_MAX
	Input.action_press("ui_accept")
	screen._process(0.0)
	Input.action_release("ui_accept")

func _test_layout() -> void:
	var screen := await _spawn()
	_check(screen.cursor == OptionsScreenController.Cursor.LEFT,
			"the cursor starts on LEFT (6)")
	_check(screen.active_player == 1, "the P1 column is active on entry")
	_check(not screen.typing, "not capturing on entry")

	_check(screen.music_value.position == Vector2(339, 320), "MUSIC strip at (339,320)")
	_check(screen.split_value.position == Vector2(290, 339), "SPLIT strip at (290,339)")
	_check(screen.dualhead_value.position == Vector2(326, 360), "DUALHEAD strip at (326,360)")
	_check(_region(screen.music_value) == Rect2(1, 168, 131, 16), "MUSIC shows the OFF band")
	_check(_region(screen.split_value) == Rect2(0, 97, 132, 16), "SPLIT shows the VERTICAL band")
	_check(_region(screen.dualhead_value) == Rect2(8, 151, 124, 16),
			"DUALHEAD shows the NOT FOUND band")

	# Key names of the original defaults, P1 at 194, P2 at 469, y = Y - 5.
	_check(screen.binding_text(1, 0) == "A" and screen.binding_text(1, 2) == "W",
			"P1 left A, thrust W")
	_check(screen.binding_text(1, 3) == "Left Shift", "P1 gun shows Left Shift")
	_check(screen.binding_text(2, 3) == "Right Shift", "P2 gun shows Right Shift")
	_check(screen.binding_text(2, 4) == "Down Arrow", "P2 special shows Down Arrow")
	var p1_left: BitmapText = screen._name_labels[0][0]
	var p1_gun: BitmapText = screen._name_labels[0][3]
	var p2_gun: BitmapText = screen._name_labels[1][3]
	_check(p1_left.position == Vector2(194, 204), "P1 LEFT name at (194,204)")
	_check(p1_gun.position == Vector2(194, 270), "P1 GUN name at (194,270)")
	_check(p2_gun.position == Vector2(469, 270), "P2 GUN name at (469,270)")
	_check(p1_left.primary_color == Color8(1, 1, 1) and p1_left.secondary_color == Color8(226, 226, 226),
			"text colours are palette 0x7f / 0x65")
	_check(p1_left.pixel_scale == 2 and p1_left.spacing == 0, "text scale 2, spacing 0")

	var positions := screen.marker_positions()
	_check(positions[0] == Vector2(52, 197), "P1 LEFT marker left copy at (52,197)")
	_check(positions[1] == Vector2(295, 197), "P1 LEFT marker mirrored around 185 (2c - x - 11)")
	_check(screen.cursor_right.flip_h, "right marker is flipped")
	_check(screen.cursor_left.position == positions[0], "scene uses the table")

	# Entry stamps: the 24x24 arrowhead frame at (0,96) of the sprite sheet.
	# Left (253,177) keeps the raw indices 0xC1/0xC2: teal #00c0a0 hull and
	# dark teal #006050 markings. Right (528,177) is remapped to 0xCB/0xFD:
	# red #ff0000 hull and brown #802200 markings.
	_check(screen.stamp_left.position == Vector2(253, 177), "P1 stamp at (253,177)")
	_check(screen.stamp_right.position == Vector2(528, 177), "P2 stamp at (528,177)")
	_check(screen.stamp_left.texture != screen.stamp_right.texture,
			"left (raw) and right (remapped) stamps use different colours")
	for side in [[screen.stamp_left, Color8(0, 192, 160), Color8(0, 96, 80), "left (teal)"],
			[screen.stamp_right, Color8(255, 0, 0), Color8(128, 34, 0), "right (red/brown)"]]:
		var rect: TextureRect = side[0]
		var hull: Color = side[1]
		var markings: Color = side[2]
		var tag: String = side[3]
		var image: Image = rect.texture.get_image()
		_check(image.get_size() == Vector2i(24, 24), "stamp %s is 24x24" % tag)
		var hull_px := 0
		var mark_px := 0
		var clear_px := 0
		for y in range(24):
			for x in range(24):
				var px := image.get_pixel(x, y)
				if px.a8 == 0:
					clear_px += 1
				elif px == hull:
					hull_px += 1
				elif px == markings:
					mark_px += 1
		_check(hull_px == 66 and mark_px == 59 and clear_px == 451,
				"stamp %s: 66 hull + 59 markings + 451 transparent" % tag)
		_check(image.get_pixel(12, 2) == markings, "stamp %s tip pixel is the marking colour" % tag)
		_check(image.get_pixel(11, 6) == hull, "stamp %s hull pixel is the hull colour" % tag)
	_check(OptionsScreenController.STAMP_REGION == Rect2i(0, 96, 24, 24), "stamp frame at (0,96)")
	_check(OptionsScreenController.STAMP_ORIGINS == [Vector2(253, 177), Vector2(528, 177)],
			"stamp origins match FUN_0040f390")
	_check(screen.stamp_left.visible and screen.stamp_right.visible, "stamps are always visible")
	_check(screen.stamp_left.get_index() < screen.music_value.get_index(), "stamps drawn under the strips")

	screen.queue_free()
	await get_tree().process_frame

func _test_navigation_and_column() -> void:
	var screen := await _spawn()

	screen.move_cursor(1)
	_check(screen.cursor == OptionsScreenController.Cursor.RIGHT, "down moves to RIGHT")
	for i in range(7):
		screen.move_cursor(1)
	_check(screen.cursor == OptionsScreenController.Cursor.RETURN, "down reaches RETURN (14)")
	screen.move_cursor(1)
	_check(screen.cursor == OptionsScreenController.Cursor.LEFT, "down wraps to LEFT")
	screen.move_cursor(-1)
	_check(screen.cursor == OptionsScreenController.Cursor.RETURN, "up wraps to RETURN")

	# Column toggle only on rows 6..10.
	screen.cursor = OptionsScreenController.Cursor.GUN
	screen._reset_action()
	screen.toggle_column()
	_check(screen.active_player == 2, "left/right toggles to the P2 column on GUN")
	var positions := screen.marker_positions()
	_check(positions[0] == Vector2(327, 263), "P2 GUN marker left copy at (64+275-12, 275-12)")
	_check(positions[1] == Vector2(570, 263), "P2 GUN marker mirrored around 460")
	screen.toggle_column()
	_check(screen.active_player == 1, "toggling again returns to P1")

	screen.cursor = OptionsScreenController.Cursor.MUSIC
	screen._reset_action()
	screen.toggle_column()
	_check(screen.active_player == 1, "left/right does not toggle on MUSIC")
	var music_positions := screen.marker_positions()
	_check(music_positions[0] == Vector2(229, 313), "MUSIC marker on (241,325)")
	_check(music_positions[1] == Vector2(388, 313), "MUSIC marker mirrored around 320")
	screen.cursor = OptionsScreenController.Cursor.SPLIT
	screen._reset_action()
	_check(screen.marker_positions()[0] == Vector2(189, 334), "SPLIT marker on (201,346)")
	screen.cursor = OptionsScreenController.Cursor.DUALHEAD
	screen._reset_action()
	_check(screen.marker_positions()[0] == Vector2(170, 355), "DUALHEAD marker on (182,367)")
	screen.cursor = OptionsScreenController.Cursor.RETURN
	screen._reset_action()
	_check(screen.marker_positions()[0] == Vector2(229, 398), "RETURN marker on (241,410)")

	# Lockout: polling below 30 is ignored, an action resets the lockout.
	screen.cursor = OptionsScreenController.Cursor.LEFT
	screen._reset_action()
	Input.action_press("ui_down")
	screen._process(0.0)
	Input.action_release("ui_down")
	_check(screen.cursor == OptionsScreenController.Cursor.LEFT, "input is ignored under the lockout")
	screen._input_delay = MainMenuController.INPUT_MAX
	screen._blink = 100.0
	Input.action_press("ui_down")
	screen._process(0.0)
	Input.action_release("ui_down")
	_check(screen.cursor == OptionsScreenController.Cursor.RIGHT, "down moves after the lockout")
	_check(screen._input_delay == 0.0, "an action resets the lockout")
	_check(screen._blink == MainMenuController.BLINK_START, "an action restarts the fade")

	# Menu branch of the helpers (FUN_0040d2d0/d3e0/d4f0/d6f0/d600, state != 4):
	# left/right/up are arrow-only, fire is Space/Enter/NumEnter only, down
	# accepts Down Arrow or the configured "special" key.
	screen.cursor = OptionsScreenController.Cursor.LEFT
	screen._reset_action()
	screen._input_delay = MainMenuController.INPUT_MAX
	Input.action_press("p1_right")
	screen._process(0.0)
	Input.action_release("p1_right")
	_check(screen.active_player == 1, "the configured p1_right does not toggle the column here")
	Input.action_press("p1_gun")
	screen._process(0.0)
	Input.action_release("p1_gun")
	_check(not screen.typing, "the configured p1_gun does not fire here")
	screen._reset_action()
	screen._input_delay = MainMenuController.INPUT_MAX
	Input.action_press("ui_right")
	screen._process(0.0)
	Input.action_release("ui_right")
	_check(screen.active_player == 2, "Right Arrow toggles the column while polling")
	_check(screen.cursor == OptionsScreenController.Cursor.LEFT, "the toggle does not move the cursor")
	screen._reset_action()
	screen._input_delay = MainMenuController.INPUT_MAX
	Input.action_press("p1_special")
	screen._process(0.0)
	Input.action_release("p1_special")
	_check(screen.cursor == OptionsScreenController.Cursor.RIGHT,
			"the configured p1_special (S) moves the cursor down, as FUN_0040d6f0")
	screen._reset_action()
	screen._input_delay = MainMenuController.INPUT_MAX
	Input.action_press("p1_thrust")
	screen._process(0.0)
	Input.action_release("p1_thrust")
	_check(screen.cursor == OptionsScreenController.Cursor.RIGHT,
			"the configured p1_thrust does not move the cursor up here")

	screen.queue_free()
	await get_tree().process_frame

func _test_values_and_deny() -> void:
	var screen := await _spawn()
	_signals.clear()
	screen.cursor = OptionsScreenController.Cursor.MUSIC
	screen._reset_action()
	screen.activate()
	_check(_signals == ["sfx:gun1Sound1"], "MUSIC plays the deny sample")
	_check(ConfigService.config.music_enabled == false, "MUSIC stays off")
	_check(_region(screen.music_value) == Rect2(1, 168, 131, 16), "MUSIC still shows OFF")
	_check(not screen.typing, "MUSIC does not start a capture")

	_signals.clear()
	screen.cursor = OptionsScreenController.Cursor.DUALHEAD
	screen._reset_action()
	screen.activate()
	_check(_signals == ["sfx:gun1Sound1"], "DUALHEAD plays the deny sample")
	_check(not ConfigService.config.dual_head, "DUALHEAD stays off")
	_check(_region(screen.dualhead_value) == Rect2(8, 151, 124, 16), "DUALHEAD still shows NOT FOUND")

	_signals.clear()
	screen.cursor = OptionsScreenController.Cursor.SPLIT
	screen._reset_action()
	screen.activate()
	_check(ConfigService.config.split == "horizontal", "SPLIT toggles to horizontal")
	_check(_region(screen.split_value) == Rect2(0, 82, 132, 15), "SPLIT shows the HORIZONTAL band")
	_check(screen.split_value.size == Vector2(132, 15), "HORIZONTAL band is 15 px tall")
	_check(_signals.is_empty(), "SPLIT is silent")
	screen._reset_action()
	screen.activate()
	_check(ConfigService.config.split == "vertical", "SPLIT toggles back to vertical")
	_check(_region(screen.split_value) == Rect2(0, 97, 132, 16), "VERTICAL band again")

	# Blink and capture marker colour.
	screen._blink = 127.0
	_check(screen.marker_color() == Color8(1, 1, 1), "fade colour at 127")
	screen._blink = 88.0
	_check(screen.marker_color() == Color8(254, 254, 254), "fade colour at 88")
	screen.typing = true
	screen._blink = 88.0
	_check(screen.marker_color() == Color8(1, 1, 1), "marker is fixed at 0x7f while capturing")
	screen.typing = false

	screen.queue_free()
	await get_tree().process_frame

func _test_capture() -> void:
	var screen := await _spawn()
	screen.cursor = OptionsScreenController.Cursor.GUN
	screen._reset_action()

	# Fire opens the capture.
	_fire(screen)
	_check(screen.typing, "fire on GUN opens the capture")
	_check(screen.capture_text.visible and screen.capture_text.text == "Press Key!",
			"Press Key! is shown")
	_check(screen.capture_text.primary_color == Color8(1, 1, 1), "capture text uses the blink colour")
	_check(screen.capture_text.secondary_color == Color8(255, 255, 255), "secondary white")
	# Background rect of "Press Key!" at (194, 270): sum of glyph widths = 37,
	# (37 + 3) * 2 = 80 wide; tallest glyph (y) 10 + 2 = 12, * 2 = 24 tall.
	_check(screen.capture_back.visible and screen.capture_back.color == Color8(255, 255, 255),
			"opaque white background behind the text")
	_check(screen.capture_back.position == Vector2(190, 266), "background starts 4 px up-left")
	_check(screen.capture_back.size == Vector2(80, 24), "background size from FUN_0040a460")
	_check(OptionsScreenController.capture_background_rect("Press Key!", 194, 270)
			== Rect2(190, 266, 80, 24), "static rect helper agrees")
	_check(screen.cursor_left.modulate == Color8(1, 1, 1), "marker fixed at 0x7f")

	# During the lockout the new key is ignored but still consumed.
	get_viewport().push_input(_key_event(KEY_K, true))
	_check(screen.typing and screen.binding_text(1, 3) == "Left Shift",
			"a key press during the capture lockout is ignored")
	_check(get_viewport().is_input_handled(), "capture consumes key events even when ignoring them")
	get_viewport().push_input(_key_event(KEY_K, false))

	# A ui_* key is captured, not routed to the UI.
	screen._input_delay = MainMenuController.INPUT_MAX
	var cursor_before := screen.cursor
	get_viewport().push_input(_key_event(KEY_DOWN, true))
	_check(not screen.typing, "the capture closes on the first accepted key")
	_check(screen.binding_text(1, 3) == "Down Arrow", "the captured ui_down becomes Down Arrow")
	_check(screen.cursor == cursor_before, "a captured ui_* key does not navigate")
	_check(screen._wait_release and screen._wait_keys.has(KEY_DOWN), "the screen waits for the key release")
	_check(ConfigService.config.players[0].gun.keys.size() == 1
			and ConfigService.config.players[0].gun.keys[0].keycode == KEY_DOWN,
			"the binding is replaced by the single captured key")

	# Holding the captured key after release does nothing until released.
	screen._input_delay = MainMenuController.INPUT_MAX
	Input.action_press("ui_down")
	screen._process(0.0)
	_check(screen.cursor == cursor_before and not screen.typing,
			"polling is suspended while waiting for the release")
	Input.action_release("ui_down")
	get_viewport().push_input(_key_event(KEY_DOWN, false))
	screen._process(0.0)
	_check(not screen._wait_release, "releasing the key ends the wait")

	# Right Ctrl on the active (P1) column: side kept.
	screen.active_player = 2
	screen._update_labels()
	screen._update_cursor()
	_fire(screen)
	_check(screen.typing, "capture opens on the P2 column")
	_check(screen.capture_back.position == Vector2(465, 266), "P2 capture text position")
	screen._input_delay = MainMenuController.INPUT_MAX
	get_viewport().push_input(_key_event(KEY_CTRL, true, KEY_LOCATION_RIGHT))
	_check(screen.binding_text(2, 3) == "Right Ctrl", "Right Ctrl is stored as Right Ctrl")
	_check(screen._wait_keys.has(KEY_CTRL), "Right Ctrl is the awaited release")
	# Left Ctrl on the same spot gives Left Ctrl.
	get_viewport().push_input(_key_event(KEY_CTRL, false, KEY_LOCATION_RIGHT))
	screen._wait_release = false
	screen._wait_keys.clear()
	_fire(screen)
	screen._input_delay = MainMenuController.INPUT_MAX
	get_viewport().push_input(_key_event(KEY_CTRL, true, KEY_LOCATION_LEFT))
	_check(screen.binding_text(2, 3) == "Left Ctrl", "Left Ctrl on P2 is stored as Left Ctrl")
	get_viewport().push_input(_key_event(KEY_CTRL, false, KEY_LOCATION_LEFT))
	screen._wait_release = false
	screen._wait_keys.clear()

	# Escape cancels the capture and is consumed.
	var before := screen.binding_text(2, 3)
	_fire(screen)
	_check(screen.typing, "capture reopened")
	screen._input_delay = MainMenuController.INPUT_MAX
	_signals.clear()
	get_viewport().push_input(_key_event(KEY_ESCAPE, true))
	_check(not screen.typing, "Escape cancels the capture")
	_check(not screen._exiting, "Escape cancels the capture instead of exiting")
	_check(get_viewport().is_input_handled(), "Escape is consumed")
	_check(screen.binding_text(2, 3) == before, "Escape leaves the binding unchanged")
	_check(screen._wait_release and screen._wait_keys.has(KEY_ESCAPE), "Escape is awaited for release")
	_check(screen._input_delay == 0.0, "cancel resets the lockout")
	# Holding Escape does not exit while it is still down.
	screen._input_delay = MainMenuController.INPUT_MAX
	get_viewport().push_input(_key_event(KEY_ESCAPE, false))
	screen._process(0.0)
	_check(not screen._wait_release, "releasing Escape ends the wait")
	_check(_signals.is_empty(), "no exit from the cancelled capture")
	get_viewport().push_input(_key_event(KEY_ESCAPE, true))
	_check(screen._exiting and not screen.typing, "a fresh Escape outside the capture exits")
	_check(_signals.is_empty(), "the exit waits for the key release before emitting")
	Input.parse_input_event(_key_event(KEY_ESCAPE, true))
	Input.flush_buffered_events()
	screen._process(0.0)
	_check(_signals.is_empty(), "Escape still held in the Input state keeps the exit pending")
	Input.parse_input_event(_key_event(KEY_ESCAPE, false))
	Input.flush_buffered_events()
	screen._process(0.0)
	_check(_signals == ["back"], "releasing Escape emits back_requested once")
	_get_away(screen)

	# (The new mapping is not applied while still in Options: checked after
	# the K capture below, since the screen never applies bindings itself.)

	screen.queue_free()
	await get_tree().process_frame

## Drops the leftover screen of a test that already exited.
func _get_away(screen: OptionsScreenController) -> void:
	Input.parse_input_event(_key_event(KEY_ESCAPE, false))
	Input.flush_buffered_events()
	screen.queue_free()

func _test_held_keys() -> void:
	# Hold the captured key: K is pressed, captured, and stays down while the
	# screen waits for its release; polling must not resume until K is up.
	var screen := await _spawn()
	screen.cursor = OptionsScreenController.Cursor.LEFT
	screen._reset_action()
	_fire(screen)
	_check(screen.typing, "capture open on LEFT")
	screen._input_delay = MainMenuController.INPUT_MAX
	Input.parse_input_event(_key_event(KEY_K, true))
	Input.flush_buffered_events()
	screen._process(0.0)
	_check(screen.binding_text(1, 0) == "K", "K captured on LEFT")
	_check(screen._wait_release and Input.is_key_pressed(KEY_K), "K is still physically held")

	# Lockout expired and K held: no new capture, no navigation.
	screen._input_delay = MainMenuController.INPUT_MAX
	screen._wait_keys.clear()
	var cursor_before := screen.cursor
	screen._process(0.0)
	_check(not screen.typing and screen.cursor == cursor_before,
			"holding K does not reopen the capture nor navigate")
	Input.parse_input_event(_key_event(KEY_K, false))
	Input.flush_buffered_events()
	screen._input_delay = MainMenuController.INPUT_MAX
	screen._process(0.0)
	_check(not screen._wait_release, "releasing K ends the wait")

	# While waiting, key events are consumed and ignored.
	screen._wait_release = true
	var w_press := _key_event(KEY_W, true)
	get_viewport().push_input(w_press)
	_check(get_viewport().is_input_handled(), "keys are consumed while waiting for the release")
	_check(not screen.typing, "no capture opens while waiting")

	# Held Escape does not exit while waiting.
	screen._wait_release = false
	screen._wait_keys.clear()
	_signals.clear()
	var esc := _key_event(KEY_ESCAPE, true)
	Input.parse_input_event(esc)
	Input.flush_buffered_events()
	get_viewport().push_input(esc)
	screen._process(0.0)
	_check(screen._exiting, "Escape outside the capture starts the exit")
	screen._input_delay = MainMenuController.INPUT_MAX
	screen._process(0.0)
	_check(_signals.is_empty(), "Escape still held keeps the exit pending")
	Input.parse_input_event(_key_event(KEY_ESCAPE, false))
	Input.flush_buffered_events()
	screen._process(0.0)
	_check(_signals == ["back"], "the exit fires once Escape is released")

	screen.queue_free()
	await get_tree().process_frame

func _test_exit_and_reapply() -> void:
	_reset_state()
	var screen := await _spawn()
	# Remap P1 gun to K, then RETURN.
	screen.cursor = OptionsScreenController.Cursor.GUN
	screen._reset_action()
	_fire(screen)
	screen._input_delay = MainMenuController.INPUT_MAX
	get_viewport().push_input(_key_event(KEY_K, true))
	_check(screen.binding_text(1, 3) == "K", "gun remapped to K")
	_check(InputMap.action_get_events("p1_gun").size() == 0 and _has_side("p1_gun", KEY_CTRL, 1),
			"the new mapping is not applied while still in Options (old bindings active)")
	get_viewport().push_input(_key_event(KEY_K, false))
	screen._wait_release = false
	screen._wait_keys.clear()

	screen.cursor = OptionsScreenController.Cursor.RETURN
	screen._reset_action()
	screen._input_delay = MainMenuController.INPUT_MAX
	screen._blink = 100.0
	_signals.clear()
	Input.action_press("ui_accept")  # fire = Space/Enter/NumEnter (FUN_00408640)
	screen._process(0.0)
	Input.action_release("ui_accept")
	_check(screen._exiting, "RETURN starts the exit")
	_check(InputMap.action_get_events("p1_gun").size() == 1
			and (InputMap.action_get_events("p1_gun")[0] as InputEventKey).keycode == KEY_K,
			"ControlsService.apply ran on exit: p1_gun is now K")
	_check(FileAccess.file_exists(TEST_PATH), "RETURN saved the config file")
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(TEST_PATH)) as Dictionary
	var gun_keys: Array = parsed["players"][0]["gun"]["keys"]
	_check(gun_keys.size() == 1 and int(gun_keys[0]["keycode"]) == KEY_K,
			"the saved file has the new gun binding")
	_check(screen._blink == MainMenuController.BLINK_START, "RETURN restarts the fade")
	screen._process(0.0)
	_check(_signals == ["back"], "back_requested is emitted once the keys are released")

	# Re-enter: the new mapping shows.
	screen.queue_free()
	await get_tree().process_frame
	screen = await _spawn()
	_check(screen.binding_text(1, 3) == "K", "re-entering shows the saved mapping")
	screen.queue_free()
	await get_tree().process_frame

func _test_main_flow() -> void:
	_reset_state()
	ConfigService.config.split = "horizontal"
	var main := load("res://src/main.tscn").instantiate() as MainGameController
	get_tree().root.add_child(main)
	await get_tree().process_frame
	main.change_state(MainGameController.GameState.MAIN_MENU)
	await get_tree().process_frame
	var menu := _find_menu(main)
	_check(menu != null, "main menu instantiated")
	if menu != null:
		menu.selected_index = MainMenuController.Item.OPTIONS
		menu.activate_selection()
		await get_tree().process_frame
		_check(main.current_state == MainGameController.GameState.OPTIONS,
				"OPTIONS opens state 6")
		var options := _find_options(main)
		_check(options != null, "the options scene is instantiated")
		if options != null:
			options.cursor = OptionsScreenController.Cursor.RETURN
			options._reset_action()
			_fire(options)
			await get_tree().process_frame
			var back := _find_menu(main)
			_check(main.current_state == MainGameController.GameState.MAIN_MENU,
					"leaving Options returns to the main menu")
			_check(back != null and back.selected_index == MainMenuController.Item.OPTIONS,
					"the cursor lands on OPTIONS (index 2, DAT_0042a0b8 = 2)")
			_check(FileAccess.file_exists(TEST_PATH), "the exit saved the file")

	# Horizontal split launches a horizontal arena with two players.
	main.player_count = 2
	main.match_mode = MatchRulesService.Mode.GET
	main._launch_match(0, null)
	await get_tree().process_frame
	_check(main.active_arena_node != null, "match launched")
	if main.active_arena_node != null:
		_check(main.active_arena_node.layout == "horizontal", "horizontal split -> horizontal layout")
	main.queue_free()
	await get_tree().process_frame

	# Vertical (default) and single.
	ConfigService.config.split = "vertical"
	main = load("res://src/main.tscn").instantiate() as MainGameController
	get_tree().root.add_child(main)
	await get_tree().process_frame
	main.player_count = 2
	main._launch_match(0, null)
	await get_tree().process_frame
	_check(main.active_arena_node != null and main.active_arena_node.layout == "vertical",
			"vertical split -> vertical layout")
	main.queue_free()
	await get_tree().process_frame

	main = load("res://src/main.tscn").instantiate() as MainGameController
	get_tree().root.add_child(main)
	await get_tree().process_frame
	main.player_count = 1
	main._launch_match(0, null)
	await get_tree().process_frame
	_check(main.active_arena_node != null and main.active_arena_node.layout == "single",
			"one player -> single layout")
	main.queue_free()
	await get_tree().process_frame

func _find_menu(main: MainGameController) -> MainMenuController:
	for child in main.ui_container.get_children():
		if child is MainMenuController:
			return child
	return null

func _find_options(main: MainGameController) -> OptionsScreenController:
	for child in main.ui_container.get_children():
		if child is OptionsScreenController:
			return child
	return null

