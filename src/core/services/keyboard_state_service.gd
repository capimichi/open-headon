class_name KeyboardStateService
extends RefCounted

## Tracks the physical side of Shift. The original head-on.cfg maps Player 1's
## gun to DIK_LSHIFT (42) and Player 2's gun to DIK_RSHIFT (54); Godot's
## InputMap matches KEY_SHIFT regardless of InputEventKey.location, so the two
## sides are tracked here instead.

static var left_shift_down: bool = false
static var right_shift_down: bool = false

static func handle_event(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or key.keycode != KEY_SHIFT:
		return
	var down := key.pressed and not key.echo
	match key.location:
		KEY_LOCATION_LEFT:
			left_shift_down = down
		KEY_LOCATION_RIGHT:
			right_shift_down = down
		_:
			# Some platforms may omit the location: treat it as Player 1's
			# Left Shift rather than losing the gun key entirely.
			left_shift_down = down

static func is_gun_down(player_id: int) -> bool:
	return left_shift_down if player_id == 1 else right_shift_down

static func reset() -> void:
	left_shift_down = false
	right_shift_down = false
