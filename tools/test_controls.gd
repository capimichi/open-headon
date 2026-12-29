extends SceneTree

## Regression for the input layer: GameConfig defaults applied through
## ControlsService (P1 W/A/D + Left Shift / Left Ctrl gun + S, P2 arrows +
## Right Shift / Num 0 gun + Down Arrow / Num 5 special), the side-bound
## modifiers tracked by KeyboardStateService, remapping (plain key and
## side-bound modifier), duplicate keys, event matching and the key names of
## FUN_0040cf90.
## Run with `godot --headless --path . --script res://tools/test_controls.gd`.

var failures: int = 0

func _init() -> void:
	await process_frame
	var cfg := GameConfig.defaults()
	ControlsService.apply(cfg)

	# InputMap events of the plain keys (location unspecified).
	failures += _expect("p1_thrust", KEY_W, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p1_left", KEY_A, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p1_right", KEY_D, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p1_special", KEY_S, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_thrust", KEY_UP, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_left", KEY_LEFT, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_right", KEY_RIGHT, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_gun", KEY_KP_0, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_special", KEY_DOWN, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_special", KEY_KP_5, KEY_LOCATION_UNSPECIFIED)

	# P1 gun defaults are both side-bound modifiers: no InputMap events at all.
	_check(_event_count("p1_gun") == 0, "p1_gun has no InputMap events (Left Shift + Left Ctrl)")
	_check(_event_count("p2_gun") == 1, "p2_gun keeps Num 0 in the InputMap")
	_check(_has_side("p1_gun", KEY_SHIFT, KeyboardStateService.LEFT),
			"p1_gun is side-bound to Left Shift")
	_check(_has_side("p1_gun", KEY_CTRL, KeyboardStateService.LEFT),
			"p1_gun is side-bound to Left Ctrl")
	_check(not _has_side("p1_gun", KEY_CTRL, KeyboardStateService.RIGHT),
			"Right Ctrl is not bound to p1_gun")
	_check(_has_side("p2_gun", KEY_SHIFT, KeyboardStateService.RIGHT),
			"p2_gun is side-bound to Right Shift")
	_check(not _has_side("p2_gun", KEY_SHIFT, KeyboardStateService.LEFT),
			"Left Shift is not bound to p2_gun")

	# Side-bound modifiers through the physical side tracking.
	KeyboardStateService.reset()
	_check(not ControlsService.is_action_down("p1_gun"), "P1 gun starts released")
	_check(not ControlsService.is_action_down("p2_gun"), "P2 gun starts released")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_LEFT, true))
	_check(ControlsService.is_action_down("p1_gun"), "Left Shift presses P1 gun")
	_check(not ControlsService.is_action_down("p2_gun"), "Left Shift does not press P2 gun")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_RIGHT, true))
	_check(ControlsService.is_action_down("p2_gun"), "Right Shift presses P2 gun")
	_check(ControlsService.is_action_down("p1_gun"), "Right Shift does not release P1 gun")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_LEFT, false))
	_check(not ControlsService.is_action_down("p1_gun"), "Left Shift release releases P1 gun")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_RIGHT, false))
	_check(not ControlsService.is_action_down("p2_gun"), "Right Shift release releases P2 gun")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_UNSPECIFIED, true))
	_check(ControlsService.is_action_down("p1_gun"), "location-less Shift falls back to the left key")
	KeyboardStateService.reset()
	_check(not ControlsService.is_action_down("p1_gun"), "reset clears the modifier state")

	KeyboardStateService.handle_event(_mod_event(KEY_CTRL, KEY_LOCATION_RIGHT, true))
	_check(not ControlsService.is_action_down("p1_gun"),
			"Right Ctrl no longer fires P1 (only Left Ctrl is bound)")
	KeyboardStateService.handle_event(_mod_event(KEY_CTRL, KEY_LOCATION_LEFT, true))
	_check(ControlsService.is_action_down("p1_gun"), "Left Ctrl fires P1")
	KeyboardStateService.reset()

	# Just-pressed flags for side bindings.
	KeyboardStateService.handle_event(_mod_event(KEY_CTRL, KEY_LOCATION_LEFT, true))
	_check(ControlsService.is_action_just_pressed("p1_gun"),
			"pressing Left Ctrl reports just_pressed once")
	_check(not ControlsService.is_action_just_pressed("p1_gun"),
			"the just_pressed flag is consumed")
	KeyboardStateService.reset()

	# Event matching (used by the pause screen).
	var left_ctrl := _mod_event(KEY_CTRL, KEY_LOCATION_LEFT, true)
	_check(ControlsService.event_matches_action(left_ctrl, "p1_gun"),
			"Left Ctrl event matches p1_gun")
	_check(not ControlsService.event_matches_action(left_ctrl, "p2_gun"),
			"Left Ctrl event does not match p2_gun")
	_check(not ControlsService.event_matches_action(
			_mod_event(KEY_CTRL, KEY_LOCATION_RIGHT, true), "p1_gun"),
			"Right Ctrl event does not match p1_gun")
	var w_event := InputEventKey.new()
	w_event.keycode = KEY_W
	w_event.pressed = true
	_check(ControlsService.event_matches_action(w_event, "p1_thrust"),
			"W event matches p1_thrust")
	_check(not ControlsService.event_matches_action(w_event, "p1_gun"),
			"W event does not match p1_gun")

	# Remapping to a plain key: K becomes the only P1 gun key.
	var remapped := GameConfig.defaults()
	remapped.players[0].gun = ControlBinding.make([KeySpec.make(KEY_K)])
	ControlsService.apply(remapped)
	_check(_event_count("p1_gun") == 1 and _has_event("p1_gun", KEY_K),
			"remap puts K in p1_gun")
	_check(KeyboardStateService.bindings_for("p1_gun").is_empty(),
			"remap removes the side bindings of p1_gun")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_LEFT, true))
	_check(not ControlsService.is_action_down("p1_gun"), "Left Shift no longer fires P1 gun")
	KeyboardStateService.reset()
	Input.action_press("p1_gun")
	_check(ControlsService.is_action_down("p1_gun"), "InputMap K fires P1 gun")
	Input.action_release("p1_gun")
	_check(ControlsService.event_matches_action(_make_key(KEY_K), "p1_gun"),
			"K event matches p1_gun")

	# Remapping to a side-bound modifier: Right Shift only.
	var right_shift := GameConfig.defaults()
	right_shift.players[0].gun = ControlBinding.make(
			[KeySpec.make(KEY_SHIFT, KeySpec.LOCATION_RIGHT)])
	ControlsService.apply(right_shift)
	_check(_event_count("p1_gun") == 0, "Right Shift gun has no InputMap events")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_LEFT, true))
	_check(not ControlsService.is_action_down("p1_gun"), "Left Shift does not press a Right Shift binding")
	KeyboardStateService.handle_event(_mod_event(KEY_SHIFT, KEY_LOCATION_RIGHT, true))
	_check(ControlsService.is_action_down("p1_gun"), "Right Shift presses it")
	KeyboardStateService.reset()

	# Duplicate keys on two actions are allowed (like the original).
	var dup := GameConfig.defaults()
	dup.players[0].gun = ControlBinding.make([KeySpec.make(KEY_A)])
	ControlsService.apply(dup)
	var a_event := _make_key(KEY_A)
	_check(ControlsService.event_matches_action(a_event, "p1_left")
			and ControlsService.event_matches_action(a_event, "p1_gun"),
			"the same key can match two actions")
	_check(_has_event("p1_left", KEY_A) and _has_event("p1_gun", KEY_A),
			"the same key is in the InputMap of both actions")

	# Key names (FUN_0040cf90 port).
	_check(ControlsService.key_display_name(KEY_CTRL, KeySpec.LOCATION_LEFT) == "Left Ctrl",
			"Left Ctrl name")
	_check(ControlsService.key_display_name(KEY_CTRL, KeySpec.LOCATION_RIGHT) == "Right Ctrl",
			"Right Ctrl name")
	_check(ControlsService.key_display_name(KEY_SHIFT, KeySpec.LOCATION_LEFT) == "Left Shift",
			"Left Shift name")
	_check(ControlsService.key_display_name(KEY_SHIFT, KeySpec.LOCATION_RIGHT) == "Right Shift",
			"Right Shift name")
	_check(ControlsService.key_display_name(KEY_ALT, KeySpec.LOCATION_LEFT) == "Left Alt",
			"Left Alt name")
	_check(ControlsService.key_display_name(KEY_ALT, KeySpec.LOCATION_RIGHT) == "Right Alt",
			"Right Alt name")
	_check(ControlsService.key_display_name(KEY_UP) == "Up Arrow", "Up Arrow name")
	_check(ControlsService.key_display_name(KEY_LEFT) == "Left Arrow", "Left Arrow name")
	_check(ControlsService.key_display_name(KEY_RIGHT) == "Right Arrow", "Right Arrow name")
	_check(ControlsService.key_display_name(KEY_DOWN) == "Down Arrow", "Down Arrow name")
	_check(ControlsService.key_display_name(KEY_KP_0) == "Num 0", "keypad 0 is Num 0")
	_check(ControlsService.key_display_name(KEY_KP_5) == "Num 5", "keypad 5 is Num 5")
	_check(ControlsService.key_display_name(KEY_KP_ENTER) == "Num Enter", "keypad Enter is Num Enter")
	_check(ControlsService.key_display_name(KEY_A) == "A", "letter keys keep the engine name")
	_check(ControlsService.key_display_name(KEY_SPACE) == "Space", "Space name")
	_check(ControlsService.key_display_name(KEY_ENTER) == "Enter", "Enter name")

	# Leave the engine on the defaults (other tests in the same run rely on it).
	ControlsService.apply(GameConfig.defaults())

	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)

func _expect(action: String, keycode: Key, location: KeyLocation) -> int:
	if not _has_event(action, keycode, location):
		print("FAIL: %s has no %s (%s)" % [action, OS.get_keycode_string(keycode), _location_name(location)])
		return 1
	print("ok: %s = %s (%s)" % [action, OS.get_keycode_string(keycode), _location_name(location)])
	return 0

func _event_count(action: String) -> int:
	if not InputMap.has_action(action):
		return -1
	return InputMap.action_get_events(action).size()

func _has_event(action: String, keycode: Key, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> bool:
	if not InputMap.has_action(action):
		return false
	for event in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key != null and key.keycode == keycode and key.location == location:
			return true
	return false

func _has_side(action: String, keycode: int, side: int) -> bool:
	for pair in KeyboardStateService.bindings_for(action):
		if pair.x == keycode and pair.y == side:
			return true
	return false

func _location_name(location: int) -> String:
	match location:
		KEY_LOCATION_LEFT:
			return "left"
		KEY_LOCATION_RIGHT:
			return "right"
		_:
			return "unspecified"

func _mod_event(keycode: Key, location: KeyLocation, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.location = location
	event.pressed = pressed
	return event

func _make_key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event

func _check(condition: bool, message: String) -> void:
	if condition:
		print("ok: ", message)
	else:
		print("FAIL: ", message)
		failures += 1
