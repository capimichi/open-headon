class_name LocalInputSource
extends InputSource

## Reads the local keyboard/gamepad bindings of one player through
## ControlsService ("p1_*" / "p2_*" InputMap actions and side-bound modifiers).
## Single player and local two-player matches use only this source, so the
## ship code path is the same offline and online.

var action_prefix: String

func _init(prefix: String = "p1") -> void:
	action_prefix = prefix

static func for_player(player_id: int) -> LocalInputSource:
	return LocalInputSource.new("p%d" % player_id)

func is_down(control: String) -> bool:
	return ControlsService.is_action_down("%s_%s" % [action_prefix, control])

func current_mask() -> int:
	var mask := 0
	for control in ShipInput.CONTROLS:
		if is_down(control):
			mask |= ShipInput.bit_for(control)
	return mask
