class_name KeyboardStateService
extends RefCounted

## Tracks the physical side (left/right) of the three modifier keys whose
## location Godot reports: Shift, Ctrl and Alt. The original head-on.cfg binds
## Left Shift / Left Ctrl to Player 1's gun and Right Shift to Player 2's, and
## Godot's InputMap cannot tell the two sides apart, so those bindings are
## kept here instead of in the InputMap (see ControlsService).
##
## Each side also records a just-pressed flag, so `is_action_just_pressed`-style
## checks work for side-bound modifiers too. `handle_event` sees every key
## event (MainGameController._input), before any node consumes it.

const SIDE_KEYS: Array[int] = [KEY_SHIFT, KEY_CTRL, KEY_ALT]
const LEFT := 1
const RIGHT := 2

static var _down: Dictionary = {}
static var _just: Dictionary = {}
## action -> Array[Vector2i(keycode, side)] bound to that action.
static var _bindings: Dictionary = {}

static func _ensure_init() -> void:
	if _down.is_empty():
		for code in SIDE_KEYS:
			_down[code] = {"left": false, "right": false}
			_just[code] = {"left": false, "right": false}

static func is_side_keycode(code: int) -> bool:
	return code == KEY_SHIFT or code == KEY_CTRL or code == KEY_ALT

## Side (LEFT/RIGHT) from an InputEventKey.location; people who omit the
## location (some platforms do) are treated as the left key, as before.
static func side_from_location(location: int) -> int:
	return RIGHT if location == KEY_LOCATION_RIGHT else LEFT

static func handle_event(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not is_side_keycode(key.keycode):
		return
	_ensure_init()
	if key.echo:
		return
	var side := "right" if side_from_location(key.location) == RIGHT else "left"
	var down := key.pressed
	if down and not bool(_down[key.keycode][side]):
		_just[key.keycode][side] = true
	_down[key.keycode][side] = down

static func is_side_down(keycode: int, side: int) -> bool:
	_ensure_init()
	if not _down.has(keycode):
		return false
	return bool(_down[keycode]["right" if side == RIGHT else "left"])

static func is_side_just_pressed(keycode: int, side: int) -> bool:
	_ensure_init()
	if not _just.has(keycode):
		return false
	return bool(_just[keycode]["right" if side == RIGHT else "left"])

## Replaces the side bindings of every action (ControlsService.apply).
static func set_bindings(bindings: Dictionary) -> void:
	_ensure_init()
	_bindings.clear()
	for action in bindings.keys():
		var list: Array = []
		for pair in bindings[action]:
			list.append(pair)
		_bindings[action] = list

static func bindings_for(action: String) -> Array:
	return _bindings.get(action, [])

static func is_bound_down(action: String) -> bool:
	for pair in bindings_for(action):
		if is_side_down(pair.x, pair.y):
			return true
	return false

## Reads and clears the just-pressed flag of the action's side bindings.
static func consume_just_bound(action: String) -> bool:
	var found := false
	for pair in bindings_for(action):
		if is_side_just_pressed(pair.x, pair.y):
			found = true
			_just[pair.x]["right" if pair.y == RIGHT else "left"] = false
	return found

## True when `event` is a press of one of the side bindings of `action`.
static func event_matches(action: String, key: InputEventKey) -> bool:
	if not key.pressed or key.echo:
		return false
	var side := side_from_location(key.location)
	for pair in bindings_for(action):
		if pair.x == key.keycode and pair.y == side:
			return true
	return false

## Clears the pressed and just-pressed state (bindings are kept). Called when
## the window loses focus so a modifier held through Alt+Tab cannot stick.
static func reset() -> void:
	_ensure_init()
	for code in SIDE_KEYS:
		_down[code] = {"left": false, "right": false}
		_just[code] = {"left": false, "right": false}

## Test helper: also drops the bindings.
static func clear_all() -> void:
	reset()
	_bindings.clear()
