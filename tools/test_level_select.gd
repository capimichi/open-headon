extends Node

## Level select (state 3, FUN_0040e180) regression test: preview placement,
## the two-stop cursor (15 = level list, 16 = MAIN MENU), the marker pairs,
## the clamped level browsing and the fire / Escape routing.
## Run with `godot --headless --path . res://tools/test_level_select.tscn`.

var failures := 0
var _signals: Array = []

func _ready() -> void:
	await get_tree().process_frame
	await _test_layout()
	await _test_cursor()
	await _test_browsing()
	await _test_signals()
	EventBus.play_sfx_requested.disconnect(_on_sfx)
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _spawn() -> LevelSelectController:
	_signals.clear()
	var scene := load("res://src/ui/views/level_select.tscn").instantiate() as LevelSelectController
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	if not EventBus.play_sfx_requested.is_connected(_on_sfx):
		EventBus.play_sfx_requested.connect(_on_sfx)
	return scene

func _on_sfx(name: String, _position: Vector2) -> void:
	_signals.append("sfx:" + name)

func _test_layout() -> void:
	var select := await _spawn()

	_check(select.cursor == LevelSelectController.Cursor.LEVEL,
			"the cursor starts on the level list (DAT_0042a0b8 = 15)")
	_check(select.thumbnail_rect.position == Vector2(224, 180),
			"the preview is drawn at (224,180)")
	_check(select.thumbnail_rect.texture != null, "the preview is loaded")
	_check(select.thumbnail_rect.size == select.thumbnail_rect.texture.get_size(),
			"the preview keeps its natural size")

	var positions := select.marker_positions()
	_check(positions[0] == Vector2(194, 186), "left marker of the level line")
	_check(positions[1] == Vector2(423, 186), "right marker of the level line")
	_check(select.cursor_left.position == positions[0], "scene marker uses the pair")
	_check(select.cursor_right.position == positions[1], "right marker is mirrored")
	_check(select.cursor_right.flip_h, "right marker is flipped")

	var labels := 0
	for child in select.get_children():
		if child is Label:
			labels += 1
	_check(labels == 0, "no ad-hoc labels are added over the level art")
	_check(not select.seed_text.visible, "the seed line is hidden by default")

	select.queue_free()
	await get_tree().process_frame

func _test_cursor() -> void:
	var select := await _spawn()

	select.move_cursor(1)
	_check(select.cursor == LevelSelectController.Cursor.MAIN_MENU,
			"down moves the cursor to MAIN MENU (16)")
	var positions := select.marker_positions()
	_check(positions[0] == Vector2(194, 398), "left marker on MAIN MENU")
	_check(positions[1] == Vector2(423, 398), "right marker on MAIN MENU")
	_check(select.cursor_left.position == Vector2(194, 398), "scene marker follows")

	select.move_cursor(1)
	_check(select.cursor == LevelSelectController.Cursor.MAIN_MENU,
			"the cursor does not wrap past MAIN MENU")
	select.move_cursor(-1)
	select.move_cursor(-1)
	_check(select.cursor == LevelSelectController.Cursor.LEVEL,
			"the cursor does not wrap above the level list")
	_check(select._input_delay == 0.0, "a cursor move resets the input lockout")
	_check(select._blink == MainMenuController.BLINK_START,
			"a cursor move restarts the fade")

	select.queue_free()
	await get_tree().process_frame

func _test_browsing() -> void:
	var select := await _spawn()
	_signals.clear()

	select.selected_index = 0
	select.change_level(-1)
	_check(select.selected_index == 0, "level browsing stops at level 00")
	_check(_signals == ["sfx:gun1Sound1"],
			"the clamp plays gun1Sound1 like the original")

	_signals.clear()
	select.selected_index = LevelSelectController.MAX_LEVELS - 1
	select.change_level(1)
	_check(select.selected_index == LevelSelectController.MAX_LEVELS - 1,
			"level browsing stops at the last level")
	_check(_signals == ["sfx:gun1Sound1"],
			"the missing level%02dt.bear path plays the same sample")

	_signals.clear()
	select.selected_index = 4
	select.change_level(1)
	_check(select.selected_index == 5 and _signals.is_empty(),
			"a valid step is silent")
	var texture := select.thumbnail_rect.texture
	_check(texture != null and texture.resource_path.ends_with("level05t.png"),
			"the preview follows the selection")

	# Browsing only works while the cursor is on the level list.
	select.cursor = LevelSelectController.Cursor.MAIN_MENU
	select._input_delay = MainMenuController.INPUT_MAX
	select._process(0.0)
	_check(select.selected_index == 5, "no level change from the MAIN MENU line")

	select.queue_free()
	await get_tree().process_frame

func _test_signals() -> void:
	var select := await _spawn()
	_signals.clear()
	select.level_selected.connect(func(level_id: int): _signals.append(level_id))
	select.back_requested.connect(func(): _signals.append("back"))

	select.cursor = LevelSelectController.Cursor.LEVEL
	select.selected_index = 3
	select.activate()
	_check(_signals == [3], "fire on the level list starts that level")

	_signals.clear()
	select.cursor = LevelSelectController.Cursor.MAIN_MENU
	select.activate()
	_check(_signals == ["back"], "fire on MAIN MENU goes back to the menu")

	_signals.clear()
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	select._unhandled_input(escape)
	_check(_signals == ["back"], "Escape returns to the main menu")

	select.queue_free()
	await get_tree().process_frame
