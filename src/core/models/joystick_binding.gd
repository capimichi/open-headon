class_name JoystickBinding
extends JsonModel

## Optional gamepad binding (original joystick code in head-on.cfg). Kept in
## the format for fidelity; the Options screen does not capture gamepads yet.

const KIND_BUTTON := "button"
const KIND_AXIS := "axis"

@export var kind: String = KIND_BUTTON
@export var index: int = 0
@export var device_guid: String = ""

static func from_dict(data: Dictionary, warnings: Array[String] = []) -> JoystickBinding:
	return _deserialize(JoystickBinding.new(), data, warnings) as JoystickBinding

func _rules() -> Dictionary:
	return {
		"kind": func(v): return v == KIND_BUTTON or v == KIND_AXIS,
		"index": func(v): return int(v) >= 0,
	}
