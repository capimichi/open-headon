class_name ControlsService
extends RefCounted

## Applies the GameConfig bindings to the engine and answers input queries.
##
## - Keys with a physical side (Shift, Ctrl, Alt with location 1/2) cannot be
##   told apart by Godot's InputMap, so they are registered in
##   KeyboardStateService as per-action side bindings; every other key goes in
##   the `p1_*` / `p2_*` InputMap actions with location 0. An action may end
##   up with no InputMap events at all (P1 gun defaults to Left Shift + Left
##   Ctrl): that is normal, KeyboardStateService still answers for it.
## - `is_action_down` / `is_action_just_pressed` / `event_matches_action` are
##   the replacements for Input.is_action_pressed / Input.is_action_just_pressed
##   / event.is_action_pressed on the p1_*/p2_* actions.
## - `key_display_name` is the port of the original FUN_0040cf90 (names shown
##   in the Options screen).

const ACTIONS: Array[String] = [
	"p1_left", "p1_right", "p1_thrust", "p1_gun", "p1_special",
	"p2_left", "p2_right", "p2_thrust", "p2_gun", "p2_special",
]
const CONTROLS: Array[String] = ["left", "right", "thrust", "gun", "special"]

## Fixed strings of FUN_0040cf90: the ten special keys it names itself; every
## other key went through GetKeyNameTextA. Shift, Ctrl and Alt come per side.
const MODIFIER_NAMES := {
	KEY_SHIFT: {"left": "Left Shift", "right": "Right Shift", "any": "Shift"},
	KEY_CTRL: {"left": "Left Ctrl", "right": "Right Ctrl", "any": "Ctrl"},
	KEY_ALT: {"left": "Left Alt", "right": "Right Alt", "any": "Alt"},
}
const SPECIAL_NAMES := {
	KEY_UP: "Up Arrow", KEY_LEFT: "Left Arrow", KEY_RIGHT: "Right Arrow",
	KEY_DOWN: "Down Arrow",
}
## Windows keyboard names for the keypad keys, because GetKeyNameTextA printed
## "Num 0".. while OS.get_keycode_string gives "Kp 0".
const KEYPAD_NAMES := {
	KEY_KP_0: "Num 0", KEY_KP_1: "Num 1", KEY_KP_2: "Num 2", KEY_KP_3: "Num 3",
	KEY_KP_4: "Num 4", KEY_KP_5: "Num 5", KEY_KP_6: "Num 6", KEY_KP_7: "Num 7",
	KEY_KP_8: "Num 8", KEY_KP_9: "Num 9", KEY_KP_PERIOD: "Num .",
	KEY_KP_DIVIDE: "Num /", KEY_KP_MULTIPLY: "Num *", KEY_KP_SUBTRACT: "Num -",
	KEY_KP_ADD: "Num +", KEY_KP_ENTER: "Num Enter",
}

static func action_name(player_id: int, control: String) -> String:
	return "p%d_%s" % [player_id, control]

## Rebuilds the p1_*/p2_* InputMap actions and the side bindings from `config`.
## Also clears the pressed state of KeyboardStateService.
static func apply(config: GameConfig) -> void:
	var side_bindings := {}
	for action in ACTIONS:
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action)
		side_bindings[action] = []
	for i in range(CONTROLS.size()):
		var control: String = CONTROLS[i]
		for p in range(2):
			var player := config.players[p]
			if player == null:
				continue
			var binding := player.binding(control)
			if binding == null:
				continue
			var action := action_name(p + 1, control)
			for key in binding.keys:
				if key == null:
					continue
				if KeySpec.is_side_key(key.keycode) and key.location != KeySpec.LOCATION_ANY:
					var side := KeyboardStateService.LEFT \
							if key.location == KeySpec.LOCATION_LEFT else KeyboardStateService.RIGHT
					(side_bindings[action] as Array).append(Vector2i(key.keycode, side))
				else:
					var event := InputEventKey.new()
					event.keycode = key.keycode as Key
					event.location = KEY_LOCATION_UNSPECIFIED
					InputMap.action_add_event(action, event)
	KeyboardStateService.set_bindings(side_bindings)
	KeyboardStateService.reset()

## True while the action is held: InputMap events, synthetic Input.action_press
## (tests) or side-bound modifiers. No event-count guard: an action with no
## InputMap events (P1 gun defaults) still answers to Input.action_press used
## by the tests, and to side-bound modifiers below.
static func is_action_down(action: String) -> bool:
	if InputMap.has_action(action) and Input.is_action_pressed(action):
		return true
	return KeyboardStateService.is_bound_down(action)

static func is_action_just_pressed(action: String) -> bool:
	var found := false
	if InputMap.has_action(action) and Input.is_action_just_pressed(action):
		found = true
	if KeyboardStateService.consume_just_bound(action):
		found = true
	return found

## True when a key event is a press of one of the action's bindings.
static func event_matches_action(event: InputEvent, action: String) -> bool:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return false
	if InputMap.has_action(action) and key.is_action(action):
		return true
	return KeyboardStateService.event_matches(action, key)

## Port of FUN_0040cf90: the text shown in the Options screen for a binding.
static func key_display_name(keycode: int, location: int = KeySpec.LOCATION_ANY) -> String:
	if MODIFIER_NAMES.has(keycode):
		var names: Dictionary = MODIFIER_NAMES[keycode]
		if location == KeySpec.LOCATION_RIGHT:
			return String(names["right"])
		if location == KeySpec.LOCATION_LEFT:
			return String(names["left"])
		return String(names["any"])
	if SPECIAL_NAMES.has(keycode):
		return SPECIAL_NAMES[keycode]
	if KEYPAD_NAMES.has(keycode):
		return KEYPAD_NAMES[keycode]
	var text := OS.get_keycode_string(keycode)
	if text.is_empty():
		return "(%d)" % keycode
	return text

## Text for a KeySpec (joystick codes are kept in the model but not shown).
static func key_spec_display_name(key: KeySpec) -> String:
	if key == null:
		return ""
	return key_display_name(key.keycode, key.location)

## First bound key of a control, used by the Options screen (the remapper
## always leaves one key; defaults may list two and the first one is the
## original head-on.cfg schedule).
static func primary_key(binding: ControlBinding) -> KeySpec:
	if binding == null or binding.keys.is_empty():
		return null
	return binding.keys[0]
