class_name ControlBinding
extends JsonModel

## All the inputs bound to one control. `keys` must not be empty.
##
## The defaults carry several keys per control (the original head-on.cfg
## schedule plus the factory default, i.e. the behaviour the port had with
## its static InputMap). Capturing a key in Options replaces the list with a
## single key, like the original remapper. Assigning the same key to several
## controls is allowed (the original does not check either).

@export var keys: Array[KeySpec] = []
@export var joystick: JoystickBinding = null

static func make(keys_list: Array[KeySpec], joy: JoystickBinding = null) -> ControlBinding:
	var b := ControlBinding.new()
	b.keys = keys_list
	b.joystick = joy
	return b

static func from_dict(data: Dictionary, warnings: Array[String] = []) -> ControlBinding:
	return _deserialize(ControlBinding.new(), data, warnings) as ControlBinding

func _rules() -> Dictionary:
	return {
		"keys": func(v): return v is Array and (v as Array).size() > 0,
	}
