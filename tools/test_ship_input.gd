extends Node

## Phase 1 input-source regression test: ShipInput mask, LocalInputSource
## (InputMap + side-bound modifiers), RemoteInputSource FIFO (one mask per
## tick, tap 1->0 kept as two ticks, overflow drops the oldest, empty queue
## repeats the last mask) and a real ShipController driven by an injected
## RemoteInputSource instead of the keyboard.
## Run with `godot --headless --path . res://tools/test_ship_input.tscn`.

var failures := 0

func _ready() -> void:
	await get_tree().process_frame
	await _run()
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	KeyboardStateService.reset()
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

func _side_event(keycode: Key, location: KeyLocation, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.location = location
	event.pressed = pressed
	return event

func _test_mask() -> void:
	print("ShipInput mask")
	_check(ShipInput.THRUST == 1 and ShipInput.LEFT == 2 and ShipInput.RIGHT == 4
			and ShipInput.GUN == 8 and ShipInput.SPECIAL == 16, "bit layout is fixed")
	_check(ShipInput.ALL_BITS == 31, "five controls fit one byte")
	_check(ShipInput.with(0, "gun") == 8 and ShipInput.has(8, "gun"), "with/has round-trip")
	_check(ShipInput.without(ShipInput.GUN | ShipInput.THRUST, "gun") == ShipInput.THRUST,
			"without clears one bit")
	_check(ShipInput.bit_for("nope") == 0 and not ShipInput.has(31, "nope"), "unknown control is 0")

func _test_remote_queue() -> void:
	print("RemoteInputSource FIFO")
	var src := RemoteInputSource.new()
	_check(src.next_mask() == 0, "empty queue with no input yields 0")
	src.push_mask(ShipInput.GUN)
	src.push_mask(0)
	_check(src.queued_count() == 2, "two pushes queue two ticks")
	_check(src.next_mask() == ShipInput.GUN, "tap press is consumed first")
	_check(src.next_mask() == 0, "tap release is the next tick, not overwritten")
	_check(src.next_mask() == 0, "an empty queue repeats the last mask")
	_check(src.queued_count() == 0, "queue is drained")

	src.push_mask(ShipInput.THRUST)
	src.next_mask()
	_check(src.is_down("thrust"), "is_down peeks the current mask")
	_check(src.next_mask() == ShipInput.THRUST, "held key keeps repeating")
	_check(src.current_mask() == ShipInput.THRUST, "current_mask does not consume")

	for i in range(10):
		src.push_mask(ShipInput.THRUST | ShipInput.LEFT if i == 9 else ShipInput.THRUST)
	_check(src.queued_count() == RemoteInputSource.QUEUE_CAP, "queue is capped at 4")
	_check(src.next_mask() == ShipInput.THRUST, "overflow dropped the oldest entries")
	_check(src.next_mask() == ShipInput.THRUST, "second oldest kept")
	_check(src.next_mask() == ShipInput.THRUST, "third entry kept")
	_check(src.next_mask() == (ShipInput.THRUST | ShipInput.LEFT), "newest entry kept")
	_check(src.sample_tick() == (ShipInput.THRUST | ShipInput.LEFT), "sample_tick repeats newest when drained")

	src.push_mask(0xFF)
	_check(src.next_mask() == ShipInput.ALL_BITS, "only the 5 control bits are kept")
	src.clear()
	_check(src.queued_count() == 0 and src.next_mask() == 0, "clear resets queue and last mask")

	print("LocalInputSource")
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	var p1 := LocalInputSource.for_player(1)
	var p2 := LocalInputSource.for_player(2)
	_check(not p1.is_down("left") and p1.current_mask() == 0, "idle local source reads 0")
	Input.action_press("p1_left")
	Input.action_press("p1_gun")
	_check(p1.is_down("left") and p1.is_down("gun") and not p1.is_down("right"),
			"p1 reads its own InputMap actions")
	_check(p1.current_mask() == (ShipInput.LEFT | ShipInput.GUN), "current_mask builds the bit mask")
	_check(p2.current_mask() == 0, "p2 does not see p1 actions")
	Input.action_release("p1_left")
	Input.action_release("p1_gun")
	_check(p1.current_mask() == 0, "released actions clear the mask")
	# P1 gun defaults to side-bound modifiers (Left Shift + Left Ctrl).
	KeyboardStateService.handle_event(_side_event(KEY_SHIFT, KEY_LOCATION_LEFT, true))
	_check(p1.is_down("gun") and not p2.is_down("gun"), "Left Shift is p1 gun")
	KeyboardStateService.handle_event(_side_event(KEY_SHIFT, KEY_LOCATION_RIGHT, true))
	_check(p2.is_down("gun"), "Right Shift is p2 gun")
	KeyboardStateService.handle_event(_side_event(KEY_SHIFT, KEY_LOCATION_LEFT, false))
	KeyboardStateService.handle_event(_side_event(KEY_SHIFT, KEY_LOCATION_RIGHT, false))
	_check(not p1.is_down("gun") and not p2.is_down("gun"), "released modifiers clear the gun")

func _test_ship_with_remote_source() -> void:
	print("ShipController with an injected RemoteInputSource")
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	KeyboardStateService.reset()
	var arena := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	arena.current_level_id = 8
	arena.player_count = 2
	arena.layout = "vertical"
	arena.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(arena)
	await get_tree().process_frame
	await get_tree().physics_frame
	var ship := arena.ships[1]
	var remote := RemoteInputSource.new()
	# Take over: the ship stops reading the keyboard and pops the FIFO.
	ship.input_source = remote
	await _frames(2)
	# The ship starts docked: one thrust tick leaves the platform.
	remote.push_mask(ShipInput.THRUST)
	await _frames(3)
	_check(not ship.state.is_docked, "a remote thrust bit takes the ship off the platform")
	_check(ship.thrusting, "thrusting flag follows the remote thrust bit")
	await _frames(4)
	_check(ship.thrusting, "the held mask keeps thrusting after the queue is empty")
	remote.push_mask(0)
	await _frames(2)
	_check(not ship.thrusting, "a zero mask stops the thrust")
	var angle_before := ship.state.angle_degrees
	remote.push_mask(ShipInput.LEFT)
	await _frames(3)
	_check(not is_equal_approx(ship.state.angle_degrees, angle_before), "remote left rotates the ship")
	remote.push_mask(0)
	await _frames(1)

	# A local source still works on the other ship: p1_thrust through Input.
	KeyboardStateService.reset()
	Input.action_press("p1_thrust")
	await _frames(2)
	_check(arena.ships[0].thrusting, "the other ship keeps using its LocalInputSource")
	Input.action_release("p1_thrust")
	arena.queue_free()
	await get_tree().process_frame

func _run() -> void:
	_test_mask()
	_test_remote_queue()
	await _test_ship_with_remote_source()
