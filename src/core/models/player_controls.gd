class_name PlayerControls
extends JsonModel

## The five controls of one player, in the original cfg order
## (thrust, gun, special, left, right — the JSON order is irrelevant).

const CONTROLS: Array[String] = ["left", "right", "thrust", "gun", "special"]

@export var left: ControlBinding = ControlBinding.new()
@export var right: ControlBinding = ControlBinding.new()
@export var thrust: ControlBinding = ControlBinding.new()
@export var gun: ControlBinding = ControlBinding.new()
@export var special: ControlBinding = ControlBinding.new()

static func from_dict(data: Dictionary, warnings: Array[String] = []) -> PlayerControls:
	return _deserialize(PlayerControls.new(), data, warnings) as PlayerControls

## Typed accessor by control name.
func binding(control: String) -> ControlBinding:
	return get(control) as ControlBinding

func all_bindings() -> Array[ControlBinding]:
	var out: Array[ControlBinding] = []
	for c in CONTROLS:
		out.append(binding(c))
	return out
