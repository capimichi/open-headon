class_name KeySpec
extends JsonModel

## One keyboard binding. `keycode` is a Godot Key (KEY_W = 87, arrows are
## 4194319..); `location` is 0 = any, 1 = left, 2 = right and only means
## something for Shift, Ctrl and Alt (the modifiers Godot reports a side for);
## every other key must use 0.

const LOCATION_ANY := 0
const LOCATION_LEFT := 1
const LOCATION_RIGHT := 2

@export var keycode: int = 0
@export var location: int = LOCATION_ANY

static func make(code: int, loc: int = LOCATION_ANY) -> KeySpec:
	var k := KeySpec.new()
	k.keycode = code
	k.location = loc
	return k

static func from_dict(data: Dictionary, warnings: Array[String] = []) -> KeySpec:
	return _deserialize(KeySpec.new(), data, warnings) as KeySpec

## True for the keys whose physical side Godot reports (InputEventKey.location).
static func is_side_key(code: int) -> bool:
	return code == KEY_SHIFT or code == KEY_CTRL or code == KEY_ALT

func _rules() -> Dictionary:
	# Both rules see `keycode` and `location` on the target instance; the
	# mapper converts `keycode` first and `location` second, so an incoherent
	# pair (side on a non-modifier key) falls back to the default.
	return {
		"keycode": _keycode_rule,
		"location": _location_rule,
	}

func _keycode_rule(_value: Variant) -> bool:
	if keycode <= 0:
		return false
	if location != LOCATION_ANY and not is_side_key(keycode):
		return false
	return true

func _location_rule(_value: Variant) -> bool:
	if location != LOCATION_ANY and location != LOCATION_LEFT and location != LOCATION_RIGHT:
		return false
	if location != LOCATION_ANY and not is_side_key(keycode):
		return false
	return true
