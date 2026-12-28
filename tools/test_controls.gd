extends SceneTree

## Regression for the keyboard schedule decoded from the original head-on.cfg:
## P1 W/A/D + Left Shift gun + S special; P2 arrows + Right Shift gun +
## Down Arrow special. The factory defaults (P1 Left Ctrl, P2 keypad 0/5) are
## kept as secondary bindings. Godot's InputMap cannot distinguish the two
## Shift keys, so KeyboardStateService tracks their location.

var failures: int = 0

func _init() -> void:
	failures += _expect("p1_thrust", KEY_W, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p1_left", KEY_A, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p1_right", KEY_D, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p1_gun", KEY_CTRL, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p1_special", KEY_S, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_thrust", KEY_UP, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_left", KEY_LEFT, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_right", KEY_RIGHT, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_gun", KEY_KP_0, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_special", KEY_DOWN, KEY_LOCATION_UNSPECIFIED)
	failures += _expect("p2_special", KEY_KP_5, KEY_LOCATION_UNSPECIFIED)

	# Shift must not be bound in the InputMap: otherwise either player's
	# Shift would trigger both gun actions.
	failures += _expect_no_shift("p1_gun")
	failures += _expect_no_shift("p2_gun")

	# Physical side tracking used by ShipController.
	KeyboardStateService.reset()
	_check(not KeyboardStateService.is_gun_down(1), "P1 gun starts released")
	_check(not KeyboardStateService.is_gun_down(2), "P2 gun starts released")
	KeyboardStateService.handle_event(_shift_event(KEY_LOCATION_LEFT, true))
	_check(KeyboardStateService.is_gun_down(1), "Left Shift presses P1 gun")
	_check(not KeyboardStateService.is_gun_down(2), "Left Shift does not press P2 gun")
	KeyboardStateService.handle_event(_shift_event(KEY_LOCATION_RIGHT, true))
	_check(KeyboardStateService.is_gun_down(2), "Right Shift presses P2 gun")
	_check(KeyboardStateService.is_gun_down(1), "Right Shift does not release P1 gun")
	KeyboardStateService.handle_event(_shift_event(KEY_LOCATION_LEFT, false))
	_check(not KeyboardStateService.is_gun_down(1), "Left Shift release releases P1 gun")
	KeyboardStateService.handle_event(_shift_event(KEY_LOCATION_RIGHT, false))
	_check(not KeyboardStateService.is_gun_down(2), "Right Shift release releases P2 gun")
	KeyboardStateService.handle_event(_shift_event(KEY_LOCATION_UNSPECIFIED, true))
	_check(KeyboardStateService.is_gun_down(1), "location-less Shift falls back to P1")
	KeyboardStateService.reset()

	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)

func _expect(action: String, keycode: Key, location: KeyLocation) -> int:
	if not InputMap.has_action(action):
		print("FAIL: missing action ", action)
		return 1
	for event in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key != null and key.keycode == keycode and key.location == location:
			print("ok: %s = %s (%s)" % [action, OS.get_keycode_string(keycode), _location_name(location)])
			return 0
	print("FAIL: %s has no %s (%s)" % [action, OS.get_keycode_string(keycode), _location_name(location)])
	return 1

func _expect_no_shift(action: String) -> int:
	if not InputMap.has_action(action):
		print("FAIL: missing action ", action)
		return 1
	for event in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key != null and key.keycode == KEY_SHIFT:
			print("FAIL: %s binds Shift in InputMap" % action)
			return 1
	print("ok: %s has no generic Shift binding" % action)
	return 0

func _location_name(location: int) -> String:
	match location:
		KEY_LOCATION_LEFT:
			return "left"
		KEY_LOCATION_RIGHT:
			return "right"
		_:
			return "unspecified"

func _shift_event(location: int, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = KEY_SHIFT
	event.location = location
	event.pressed = pressed
	return event

func _check(condition: bool, message: String) -> void:
	if condition:
		print("ok: ", message)
	else:
		print("FAIL: ", message)
		failures += 1
