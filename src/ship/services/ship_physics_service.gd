class_name ShipPhysicsService
extends RefCounted

## Ship kinematics, reproduced from HEAD-ON 1.1a (FUN_0040b820 + the input loop).
##
## The original runs a fixed 60 Hz logic step. In that step the ship uses its
## previous velocity, adds thrust, moves by that velocity, and only afterwards
## applies drag and gravity for the next frame:
##
##   v = v_prev + thrust_dir * (0.04 * dt)          # dt = 72 / 60 = 1.2
##   pos += v
##   v *= 1 - 0.01 * dt                             # 0.988 per frame
##   v.y += 0.008 * dt                              # 0.0096 per frame
##
## One original unit of velocity is 72 px/s (1.2 px per 60 Hz frame). The same
## frame in px/s therefore has thrust 0.048 * 72 * 60 = 207.36 px/s², gravity
## 0.0096 * 72 * 60 = 41.472 px/s² and air drag 0.72/s (linear form).
## Water adds the original 0.05 * dt term (3.6/s) on top of all of the above,
## it does not replace the air part: 0.988 * 0.94 per frame at 60 Hz.
## There is no speed clamp in the 1.1a binary: the natural terminal fall is
## 0.96 px/frame = 57.6 px/s and thrust tops out around 286 px/s.

const SIM_STEP: float = 1.0 / 60.0

const THRUST: float = 207.36       # px/s² (0.04 * dt * 72 px/s per unit * 60)
const GRAVITY: float = 41.472      # px/s² (0.008 * dt * 72 px/s per unit * 60)
const AIR_FRICTION: float = 0.72   # 1 - 0.01*dt per frame
## Water adds its own factor **on top** of the air drag: FUN_0040b820 applies
## the drag/gravity at the top of the pass and then multiplies by
## 1 - 0.05*dt (0x4206ec) on the water branch, so the frame is
## 0.99 * 0.94 = 0.9306 at 60 Hz, not 0.94.
const WATER_FRICTION: float = 3.6  # 1 - 0.05*dt per frame
const BOUNCE_RESTITUTION: float = -0.5
## 0x4205e8 = 20.0: the thrust burns ftol(dt * 20 * amount) fuel per tick,
## i.e. 1440 units per second at 60 Hz (24 per frame with thrust = 1).
const FUEL_CONSUMPTION: float = 20.0 * 72.0
## 0x4205f8 (double) = 2.5: while the ship is out of control the original adds
## this to the thrust amount, so the engine keeps firing (and burning fuel)
## even with no key pressed.
const OUT_OF_CONTROL_THRUST: float = 2.5
## 0x420640 (double) = 0.5 units/tick: a platform hit zeroes the x velocity
## below this and keeps half of it.
const PLATFORM_ZERO_VELOCITY: float = 0.5 * 72.0

## Builds the velocity used for this frame's move (previous velocity + thrust).
## Returns the velocity in px/s; the caller advances the position by
## `returned * step` *before* calling apply_post_move_forces(), as the original.
## `out_of_control` is the 0x43be48 flag: only when |flag| > 1.0 (the rolled
## value, not the quiet 1.0) the amount becomes input + 2.5 and the thrust
## axis drifts by the flag (FUN_0040b330 sees `be18 + be48`).
static func build_move_velocity(
		state: ShipState,
		is_thrusting: bool,
		step: float,
		out_of_control: float = 0.0
	) -> Vector2:
	if not state.is_alive or state.is_docked:
		state.velocity = Vector2.ZERO
		return Vector2.ZERO

	var amount := 1.0 if is_thrusting else 0.0
	if absf(out_of_control) > 1.0:
		amount += OUT_OF_CONTROL_THRUST
	var v := state.velocity
	if amount > 0.0 and state.fuel > 0:
		# 0x401ab7: the thrust axis goes through FUN_0040b330 like the weapons.
		v += state.get_quantized_direction(out_of_control) * (THRUST * amount * step)
		state.fuel = maxi(0, state.fuel - int(FUEL_CONSUMPTION * amount * step))

	state.velocity = v
	return v

## Drag and gravity for the next frame. Runs after the position move and after
## the collision test, exactly like the original physics function. The water
## damping stacks on top of the air drag/gravity, it does not replace them.
static func apply_post_move_forces(state: ShipState, in_water: bool, step: float) -> void:
	if not state.is_alive or state.is_docked:
		return
	state.velocity *= maxf(0.0, 1.0 - AIR_FRICTION * step)
	state.velocity.y += GRAVITY * step
	if in_water:
		state.velocity *= maxf(0.0, 1.0 - WATER_FRICTION * step)

## Original collision response: restore the old position, then reflect the
## velocity that the ship had before this frame's thrust with -0.5.
static func bounce_velocity(pre_step_velocity: Vector2) -> Vector2:
	return pre_step_velocity * BOUNCE_RESTITUTION

## 0x40bdf3-0x40be2b: a platform hit does not bounce on x. The component is
## zeroed below 0.5 units/tick (0x420640) and otherwise keeps its sign at half
## speed, while y keeps the generic -0.5 bounce applied a few lines earlier.
## Repeated frames therefore settle the ship onto the surface instead of
## throwing it back into the air.
static func platform_bounce_velocity(pre_step_velocity: Vector2) -> Vector2:
	var vx := pre_step_velocity.x
	if absf(vx) < PLATFORM_ZERO_VELOCITY:
		vx = 0.0
	return Vector2(vx * 0.5, pre_step_velocity.y * BOUNCE_RESTITUTION)

## Docked recharge, as in FUN_0040b820: shield and fuel on any platform, gun
## and special only on 0x81/0x82. The original adds 200 * dt (1.2) = 240 per
## 60 Hz frame, i.e. 14,400 per second.
static func process_docking(state: ShipState, step: float) -> void:
	if not state.is_docked:
		return
	var recharge := int(round(14400.0 * step))
	state.shield = mini(ShipState.MAX_RESOURCE_VALUE, state.shield + recharge)
	state.fuel = mini(ShipState.MAX_RESOURCE_VALUE, state.fuel + recharge)
	if state.docked_platform_code == LevelMapService.CODE_PLATFORM_A \
			or state.docked_platform_code == LevelMapService.CODE_PLATFORM_B:
		state.ammo_gun = mini(ShipState.MAX_RESOURCE_VALUE, state.ammo_gun + recharge)
		state.ammo_special = mini(ShipState.MAX_RESOURCE_VALUE, state.ammo_special + recharge)
