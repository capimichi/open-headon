class_name ShipController
extends Node2D

## Controller connecting input, the fixed 60 Hz kinematics, map-based collision,
## water, docking and weapons. The original samples the 24x24 ship sprite mask
## against levelmNN; there is no polygon collider.

# The original stores velocity in map units per dt tick; one unit is 72 px/s
# at the fixed 60 Hz step (dt = 1.2). Gun bullets move 4 units/tick = 288 px/s.
const UNIT_TO_PX_PER_SECOND: float = 72.0
## The original dt is 72/60 = 1.2 per 60 Hz frame; 72 dt units last one second.
const DT_UNITS_PER_SECOND: float = 72.0
const GUN_COST: int = 300
const GUN3_COST: int = 900
const SPECIAL_COST: int = 13107 # 0x3333, five uses
const BULLET_SPEED: float = 4.0 * UNIT_TO_PX_PER_SECOND       # 288 px/s
const GUN3_CENTER_SPEED: float = 4.3 * UNIT_TO_PX_PER_SECOND  # 309.6 px/s
const HOMING_SPEED: float = 3.0 * UNIT_TO_PX_PER_SECOND       # 216 px/s
const BULLET_DAMAGE: int = 1200
# Cooldowns are stored by the original in dt units and tick down by dt (1.2)
# per 60 Hz frame: 4.0 -> 4 frames, 12.0 -> 10 frames, 24.0 -> 20 frames.
const GUN_COOLDOWN_UNITS: float = 4.0
const GUN3_COOLDOWN_UNITS: float = 12.0
const SPECIAL_COOLDOWN_UNITS: float = 180.0
## Docked weapon-selection mode cycle: the Special button sets 24 units of
## cooldown (0x41c00000) and Left/Right pick the variant with 16 units
## (0x41800000).
const WEAPON_SWITCH_COOLDOWN_UNITS: float = 24.0
const VARIANT_SWITCH_COOLDOWN_UNITS: float = 16.0
const DOCK_ANGLE_TOLERANCE: float = 5.0 # 0x420750 (double) = 5.0 degrees
## FUN_0040b820: on death the respawn timer (0x43be3c) is set to 180.0 dt
## units and ticks down by dt each frame: 150 frames = 2.5 s at 60 Hz.
const RESPAWN_TIME_UNITS: float = 180.0
const RESPAWN_TIME_SECONDS: float = RESPAWN_TIME_UNITS / DT_UNITS_PER_SECOND
const DOCK_SNAP_OFFSET: float = 8.0
## Minimum distance between a respawn point and another ship.
const SPAWN_CLEAR_RADIUS: float = 48.0
## FUN_00410870 free-spawn check: the ship needs an all-empty 48x48 area.
const SPAWN_FREE_RECT: int = 48
## FUN_0040b820 wall damage, applied on every colliding frame: the shield loses
## int(12000 * multiplier) * int(max(|vx|,|vy|) in dt units), plus a flat
## int(4096 * multiplier) while the sprite mask keeps touching solid material
## and the ship is not cleanly docked. Both products truncate (__ftol).
const WALL_SPEED_DAMAGE: int = 12000
const WALL_CONTACT_DAMAGE: int = 4096
## FUN_0040b820, secondo passaggio: quando le maschere delle due navi si
## sovrappongono entrambe perdono 4096 * moltiplicatore di scudo e le due
## velocità vengono invertite.
const SHIP_CONTACT_DAMAGE: int = 4096
## FUN_00401000 "out of control" block (0x401542): when the shield drops under
## 10000 the ship enters the critical state. The flag at 0x43be48 is rolled
## once with rand(63) - rand(63); above 15 the outOfControl alarm sounds and
## the shield is snapped to 9999 with 8 bursts of 80 sparks, otherwise the flag
## is just 1. From then on, until the shield climbs back over 10000, the flag
## keeps the ship out of control: the angle drifts by flag * 0.5 * dt degrees
## per frame and the shield bleeds ftol(85 * dt) = 102 per 60 Hz frame.
const OUT_OF_CONTROL_THRESHOLD: int = 10000
const OUT_OF_CONTROL_SHIELD: int = 9999
const OUT_OF_CONTROL_ROLL: float = 15.0
const OUT_OF_CONTROL_ANGLE_RATE: float = 0.5
const OUT_OF_CONTROL_BLEED: float = 85.0
const OUT_OF_CONTROL_SPARK_BURSTS: int = 8
const OUT_OF_CONTROL_SPARK_PUFFS: int = 80
## Only |flag| > 1.0 wakes the runaway engine (0x401577 compares against the
## float 1.0 strictly): the quiet 1.0 rolled by a low roll drifts nothing,
## bleeds nothing and thrusts nothing, it just blocks a new roll.
const OUT_OF_CONTROL_ACTIVE: float = 1.0
## FUN_0040b820 impact effects: a platform hit plays shipHitPLatform only above
## 0.15 units/tick of speed magnitude (0x420720 double); any hit above
## 0.5 units/tick (0x420640 double) of the fastest component also emits 25
## type-0x14 dust puffs at the impact pixel and plays shipHit1 (wall) or
## shipHitPLatform (platform).
const IMPACT_PLATFORM_SOUND_SPEED: float = 0.15 * UNIT_TO_PX_PER_SECOND
const IMPACT_DUST_SPEED: float = 0.5 * UNIT_TO_PX_PER_SECOND
const IMPACT_DUST_PUFFS: int = 25
## 0x43be38 water timer: set to 127 + dt while the ship sits in water and then
## left to decay by dt per frame. While it is positive the ship sheds bubble
## pops (FUN_0040b820, type 0x12) with probability timer/128 per frame, and the
## exact value 127 on the first dry frame plays outOfWater.
const WATER_TIMER_UNITS: float = 127.0

@export var player_id: int = 1
@export var player_primary: Color = Color8(0x00, 0xc0, 0xa0)
@export var player_secondary: Color = Color8(0x00, 0x60, 0x50)

var state: ShipState = ShipState.new()
var level_map: LevelMapService = null
var active_platforms: Array = []
var match_rules: MatchRulesService = null
## Shared exhaust/bubble pool owned by the arena (FUN_00401000 thrust branch).
var particle_pool: ParticlePool = null
var spawn_position: Vector2 = Vector2.ZERO
var docking_cooldown: float = 0.0
## Gun and special cooldowns, in original dt units (see the constants above).
var gun_cooldown: float = 0.0
var special_cooldown: float = 0.0
var _gun_prev_down: bool = false
var _special_prev_down: bool = false
## 0x43be48 "out of control" flag: 0 while the shield is above 10000, then the
## roll value or 1.0 until the shield recovers.
var out_of_control: float = 0.0
## Last cell offset whose opaque pixel touched solid material, used as the
## origin of the out-of-control sparks (0x43be40/0x43be44).
var _last_collision_offset: Vector2 = Vector2.ZERO
var _last_hit_offset: Vector2 = Vector2.ZERO
## Docked weapon-selection mode, as in FUN_00401000: 0 = off, 1 = pick gun,
## 2 = pick special. The Special button cycles 0 -> 1 -> 2 -> 0.
var weapon_select_mode: int = 0
## FUN_00403e10 intro label timer (DAT_0043becc): 0x1f400 at match start, loses
## ftol(dt * 250) per frame; bit 0x2000 blinks "Player%d" for ~7 s. Selecting
## Gun/Special zeroes it, so the Player label does not come back.
var player_label_timer: int = 0x1f400
## Gun 2 muzzle alternation (0x43bee5 in the binary). It is initialised to 1,
## so the first shot leaves from quantize(angle + 70 deg), the next from
## quantize(angle - 70 deg), and so on.
var gun2_muzzle_side: float = 1.0
var _weapon_switch_cooldown: float = 0.0

var _sim_accumulator: float = 0.0
## 0x43be38 water timer in dt units: see WATER_TIMER_UNITS.
var water_timer: float = 0.0
var _elimination_sent: bool = false
## Platform index used by the previous respawn (DAT_00422034 in the original).
var _last_respawn_platform: int = -1

var projectile_scene = preload("res://src/combat/views/projectile.tscn")

@onready var view: ShipView = $ShipView

var action_thrust: String
var action_left: String
var action_right: String
var action_gun: String
var action_special: String

## Where the controls of this ship come from: LocalInputSource offline (or on
## the guest, read by MatchNetwork), RemoteInputSource for the opponent's ship
## on the online host. Set before the ship enters the tree, or null for local.
var input_source: InputSource = null
## Mask latched once per simulation tick (see _sample_input).
var _tick_mask: int = 0
## True while the ship is thrusting (input or out-of-control engine): drives
## the exhaust emission and is replicated to the guest for the visual flame.
var thrusting: bool = false
## Guest replica (online match): the ship is a pure view driven by MatchNetwork
## snapshots. _physics_process runs no simulation and emits no HUD/death
## signals; the only side effect left is the visual exhaust driven by
## `thrusting` (host snapshot bit).
var replica: bool = false
## Snapshot field: true while the ship should draw the hit flash (the host's
## view.play_hit_effect() flash never happens here).
var hit_flash: bool = false
## Physics/particle lookups (ship contact, nearest ship, respawn spots) only
## consider ships of the same arena: online tests run two arenas in one
## process, so every arena uses its own group ("ships_<instance id>").
var ships_group: String = "ships"

func _ready() -> void:
	add_to_group(ships_group)
	state.player_id = player_id
	state.angle_degrees = 180.0 # Facing UP at spawn
	state.is_docked = true      # Starts docked on its platform
	if level_map != null:
		# The initial spawn point is a platform base too (the metadata places it
		# 8 px above the top row, like the original); store the code so the
		# docked recharge works from the first frame (0x81/0x82 recharge).
		var dock_top := level_map.platform_top_below(
			int(position.x), int(position.y), 8)
		if dock_top >= 0:
			var dock_code := level_map.code_at(int(position.x), dock_top)
			state.docked_platform_code = dock_code \
				if LevelMapService.is_platform_code(dock_code) else 0
	spawn_position = position

	action_thrust = "p%d_thrust" % player_id
	action_left = "p%d_left" % player_id
	action_right = "p%d_right" % player_id
	action_gun = "p%d_gun" % player_id
	action_special = "p%d_special" % player_id
	if input_source == null and not replica:
		input_source = LocalInputSource.for_player(player_id)

	if view:
		view.set_player_colors(player_primary, player_secondary)
		view.update_orientation(state.angle_step_index)

	if not replica:
		EventBus.ship_spawned.emit(player_id, position)
		_emit_hud_updates()

func setup_level(map: LevelMapService, platforms: Array, initial_position: Vector2) -> void:
	level_map = map
	active_platforms = platforms
	position = initial_position
	spawn_position = initial_position

func _physics_process(delta: float) -> void:
	if replica:
		_replica_physics(delta)
		return
	_sample_input()
	player_label_timer = maxi(0, player_label_timer
			- int(floorf(delta * DT_UNITS_PER_SECOND * 250.0)))
	if not state.is_alive:
		thrusting = false
		state.respawn_timer -= delta
		if state.respawn_timer <= 0.0:
			if _can_respawn():
				_try_respawn()
			elif not _elimination_sent:
				_elimination_sent = true
				EventBus.player_eliminated.emit(player_id)
		return

	docking_cooldown = maxf(0.0, docking_cooldown - delta)

	# Discrete (once-per-frame) input: weapon selection and special firing.
	_handle_discrete_input(delta)
	_update_weapon_label()

	# The original runs its kinematics on a fixed 60 Hz logic step.
	_sim_accumulator += delta
	var steps := 0
	while _sim_accumulator >= ShipPhysicsService.SIM_STEP and steps < 5:
		_sim_step(ShipPhysicsService.SIM_STEP)
		_sim_accumulator -= ShipPhysicsService.SIM_STEP
		steps += 1
	if steps == 5:
		_sim_accumulator = 0.0

	# Ship-ship contact runs once per frame, after every ship has moved, like
	# the second pass of FUN_0040b820 (map markers 0xf0/0xf1 + velocity flip).
	_resolve_ship_contact()

	# Exhaust/bubble emission happens once per rendered frame, not per logic
	# substep: the original calls FUN_00401000 once per 60 Hz frame. While out
	# of control the thrust amount is input + 2.5 (0x4205f8), so the engine
	# keeps puffing with no key held.
	var thrust_amount := 1.0 if _input_down("thrust") else 0.0
	if absf(out_of_control) > OUT_OF_CONTROL_ACTIVE:
		thrust_amount += ShipPhysicsService.OUT_OF_CONTROL_THRUST
	thrusting = thrust_amount > 0.0
	if particle_pool != null and not state.is_docked and state.is_alive \
			and state.fuel > 0 and thrust_amount > 0.0:
		particle_pool.emit_thrust(
			position, state.velocity, state.angle_degrees, thrust_amount
		)

	_emit_hud_updates()

## Guest replica frame: no input, no kinematics, no signals. Only the visual
## exhaust: the same FUN_00401000 emission while the host's snapshot says the
## ship is thrusting, in the air, out of fuel.
func _replica_physics(_delta: float) -> void:
	_update_weapon_label()
	if particle_pool != null and thrusting and not state.is_docked \
			and state.is_alive and state.fuel > 0:
		var thrust_amount := 1.0
		if absf(out_of_control) > OUT_OF_CONTROL_ACTIVE:
			thrust_amount += ShipPhysicsService.OUT_OF_CONTROL_THRUST
		particle_pool.emit_thrust(
			position, state.velocity, state.angle_degrees, thrust_amount
		)

## Applies one host snapshot to a replica. `d` is the decoded per-ship
## dictionary of MatchNetwork (all floats already interpolated).
func apply_snapshot(d: Dictionary) -> void:
	var was_alive := state.is_alive
	if view:
		if was_alive and not d["alive"]:
			view.play_explosion_effect()
		elif not was_alive and d["alive"]:
			view.reset_view()
			view.set_player_colors(player_primary, player_secondary)
		view.set_flash_locked(true)
	position = d["position"]
	state.position = position
	state.velocity = d["velocity"]
	state.angle_degrees = d["angle"]
	state.is_alive = d["alive"]
	state.is_docked = d["docked"]
	state.is_in_water = d["in_water"]
	state.docked_platform_code = int(d["docked_platform_code"])
	state.respawn_timer = d["respawn_timer"]
	state.lives = int(d["lives"])
	state.score = int(d["score"])
	state.shield = int(d["shield"])
	state.fuel = int(d["fuel"])
	state.ammo_gun = int(d["ammo_gun"])
	state.ammo_special = int(d["ammo_special"])
	state.selected_gun = int(d["selected_gun"])
	state.selected_special = int(d["selected_special"])
	weapon_select_mode = int(d["weapon_select_mode"])
	player_label_timer = int(d["player_label_timer"])
	out_of_control = d["out_of_control"]
	water_timer = d["water_timer"]
	docking_cooldown = d["docking_cooldown"]
	gun_cooldown = d["gun_cooldown"]
	special_cooldown = d["special_cooldown"]
	_weapon_switch_cooldown = d["weapon_switch_cooldown"]
	gun2_muzzle_side = d["gun2_muzzle_side"]
	thrusting = d["thrusting"]
	hit_flash = d["hit_flash"]
	if view:
		if hit_flash and not view.flash_active:
			view.play_hit_effect()
		elif not hit_flash and view.flash_active:
			view.stop_flash()
		view.update_orientation(state.angle_step_index)

## Host snapshot of this ship (master copy). Keys match apply_snapshot.
func snapshot_state() -> Dictionary:
	return {
		"position": position,
		"velocity": state.velocity,
		"angle": state.angle_degrees,
		"alive": state.is_alive,
		"docked": state.is_docked,
		"in_water": state.is_in_water,
		"docked_platform_code": state.docked_platform_code,
		"respawn_timer": state.respawn_timer,
		"lives": state.lives,
		"score": state.score,
		"shield": state.shield,
		"fuel": state.fuel,
		"ammo_gun": state.ammo_gun,
		"ammo_special": state.ammo_special,
		"selected_gun": state.selected_gun,
		"selected_special": state.selected_special,
		"weapon_select_mode": weapon_select_mode,
		"player_label_timer": player_label_timer,
		"out_of_control": out_of_control,
		"water_timer": water_timer,
		"docking_cooldown": docking_cooldown,
		"gun_cooldown": gun_cooldown,
		"special_cooldown": special_cooldown,
		"weapon_switch_cooldown": _weapon_switch_cooldown,
		"gun2_muzzle_side": gun2_muzzle_side,
		"thrusting": thrusting,
		"hit_flash": view.flash_active if view != null else false,
	}

func _handle_discrete_input(delta: float) -> void:
	var gun_down := _input_down("gun")
	var special_down := _input_down("special")
	var special_just := special_down and not _special_prev_down
	_weapon_switch_cooldown = maxf(0.0, _weapon_switch_cooldown - delta)

	# FUN_00401000: with a selection mode active the original clears the
	# shared cooldown (be30) as soon as no key is held, so the next tap acts
	# immediately.
	if weapon_select_mode != 0 and not _any_selection_key_down():
		_weapon_switch_cooldown = 0.0

	if state.is_docked:
		# Docked selection (0x40270f..0x402761): the Special button cycles
		# 0 -> 1 (gun) -> 2 (special) -> 0 with the changeWeapon sound and
		# 24 units of cooldown; Right/Left then pick 1..4 with 16 units
		# (Right increments, Left decrements, clamped, no wrap).
		if special_just and _weapon_switch_cooldown <= 0.0:
			weapon_select_mode = (weapon_select_mode + 1) % 3
			_weapon_switch_cooldown = _units_to_seconds(WEAPON_SWITCH_COOLDOWN_UNITS)
			EventBus.play_sfx_requested.emit("changeWeapon", position)
		elif weapon_select_mode != 0 and _weapon_switch_cooldown <= 0.0:
			var direction := 0
			if _input_down("right"):
				direction += 1
			if _input_down("left"):
				direction -= 1
			if direction != 0:
				if weapon_select_mode == 1:
					state.selected_gun = clampi(state.selected_gun + direction, 1, 4)
				else:
					state.selected_special = clampi(state.selected_special + direction, 1, 4)
				_weapon_switch_cooldown = _units_to_seconds(VARIANT_SWITCH_COOLDOWN_UNITS)
	else:
		weapon_select_mode = 0
		if special_just:
			_try_fire_special()
	_gun_prev_down = gun_down
	_special_prev_down = special_down

## FUN_00403e10: label above the ship. While docked and cycling the weapon the
## original shows "Gun%d"/"Special%d" with the current level (and zeroes the
## intro counter as soon as one is selected); with no selection it blinks
## "Player%d" while bit 0x2000 of the intro timer is set.
func _update_weapon_label() -> void:
	if view == null:
		return
	var value := ""
	var offset := Vector2.ZERO
	if weapon_select_mode == 1:
		player_label_timer = 0
		value = "Gun%d" % state.selected_gun
		offset = Vector2(-9.0, -22.0)
	elif weapon_select_mode == 2:
		player_label_timer = 0
		value = "Special%d" % state.selected_special
		offset = Vector2(-17.0, -22.0)
	elif (player_label_timer & 0x2000) != 0:
		value = "Player%d" % player_id
		offset = Vector2(-15.0, -22.0)
	view.set_weapon_label(value, offset)

## The binary clears the selection cooldown whenever no key is down
## (FUN_004085f0 scans the whole keyboard); checking the player's own controls
## keeps two-player sessions independent.
func _any_selection_key_down() -> bool:
	return _input_down("left") or _input_down("right") \
		or _input_down("special") or _input_down("gun")

func _units_to_seconds(units: float) -> float:
	return units / DT_UNITS_PER_SECOND

## Latches the control state once per physics tick: LocalInputSource reads the
## live bindings, RemoteInputSource pops one queued tick mask.
func _sample_input() -> void:
	_tick_mask = input_source.sample_tick() if input_source != null else 0

## Control state held for the current tick (thrust, left, right, gun, special).
func _input_down(control: String) -> bool:
	return ShipInput.has(_tick_mask, control)

## The bindings come from the Options screen through ControlsService: the gun
## can be a plain key (InputMap) or a side-bound modifier (Left Shift/Left Ctrl
## for P1, Right Shift for P2, see KeyboardStateService).
func _is_gun_down() -> bool:
	return _input_down("gun")

func _sim_step(step: float) -> void:
	_sim_step_body(step)
	# 0x40c... the water timer loses dt at the end of every ship's frame, after
	# the branch that re-arms it, so a water frame leaves it at exactly 127.
	water_timer = maxf(0.0, water_timer - step * DT_UNITS_PER_SECOND)

func _sim_step_body(step: float) -> void:
	if not state.is_alive:
		return

	# The original ticks both cooldowns down by dt (1.2) every 60 Hz frame.
	gun_cooldown = maxf(0.0, gun_cooldown - step * DT_UNITS_PER_SECOND)
	special_cooldown = maxf(0.0, special_cooldown - step * DT_UNITS_PER_SECOND)

	# Runs at the top of the frame, before the physics and the bullets, exactly
	# like the out-of-control block at the start of FUN_00401000.
	_update_out_of_control(step)

	if state.is_docked:
		ShipPhysicsService.process_docking(state, step)
		if _input_down("thrust") and state.fuel > 0:
			state.is_docked = false
			docking_cooldown = 0.40
			state.velocity = state.get_thrust_direction() * 10.0
			position.y -= 1.0
			EventBus.ship_docked.emit(player_id, false)
		else:
			state.velocity = Vector2.ZERO
			state.position = position
			view.update_orientation(state.angle_step_index)
			return

	var angle_before := state.angle_degrees
	_handle_rotation_input(step)

	if _is_gun_down() and gun_cooldown <= 0.0:
		_try_fire_gun()

	var is_thrusting := _input_down("thrust")

	# Position uses the velocity built from the previous frame plus thrust.
	# The out-of-control flag adds 2.5 to the amount and tilts the axis.
	var pre_step_velocity := state.velocity
	var move_velocity := ShipPhysicsService.build_move_velocity(
		state, is_thrusting, step, out_of_control
	)
	var old_position := position
	var target := old_position + move_velocity * step

	var collision := _collision_at(target)
	if not collision.is_empty():
		var code := int(collision["code"])
		var platform := LevelMapService.is_platform_code(code)
		if platform:
			# FUN_0040b820 nudges the angle toward 180 degrees on every
			# platform impact (10-degree steps, snapping inside 10 degrees),
			# which is the "assisted docking" of the original.
			_apply_platform_dock_assist()
			if _can_dock(pre_step_velocity):
				# The speed term is evaluated before the docked check in the
				# original, so a clean landing still pays 12000 per speed unit;
				# only the flat 4096 is waived (docked = true).
				_on_impact(pre_step_velocity, code, true)
				if state.is_alive:
					_dock_on_platform(collision)
				return
		# The original nudge away from the hit cell only happens when the ship
		# rotated during this frame; otherwise it simply restores the old spot.
		_last_collision_offset = collision["offset"]
		if not is_equal_approx(angle_before, state.angle_degrees):
			position = _push_out(old_position, collision["offset"])
		else:
			position = old_position
		# A platform hit keeps half the x velocity instead of bouncing it, so
		# the ship settles against the surface; walls bounce at -0.5.
		state.velocity = ShipPhysicsService.platform_bounce_velocity(pre_step_velocity) \
				if platform else ShipPhysicsService.bounce_velocity(pre_step_velocity)
		_on_impact(pre_step_velocity, code)
	else:
		position = target

	state.position = position

	# Water is sampled at the same cell as the original: x, y+8.
	var water_now := false
	if level_map:
		water_now = level_map.is_water_at_pos(Vector2(position.x, position.y + 8.0))

	if collision.is_empty():
		ShipPhysicsService.apply_post_move_forces(state, water_now, step)
		# FUN_0040b820 water branch (0x40bea0 onward): the timer arms while the
		# ship is in water and then leaves a decaying bubble trail.
		var dt_units := step * DT_UNITS_PER_SECOND
		if water_now:
			if water_timer < WATER_TIMER_UNITS - dt_units * 3.0:
				EventBus.play_sfx_requested.emit("inToWater", position)
			water_timer = WATER_TIMER_UNITS + dt_units
		else:
			if is_equal_approx(water_timer, WATER_TIMER_UNITS):
				EventBus.play_sfx_requested.emit("outOfWater", position)
			if water_timer > 0.0 and float(randi() % 128) < water_timer \
					and particle_pool != null:
				particle_pool.emit_water_trail(position)
	state.is_in_water = water_now

	if not state.is_docked and docking_cooldown <= 0.0 and not is_thrusting:
		if _check_platform_docking():
			return

	view.update_orientation(state.angle_step_index)

## FUN_00401000 low-shield block (0x401542-0x4019c3). The threshold is strict:
## more than 10000 clears the flag, less than 10000 arms it once. While the
## flag is set the ship is out of control — the outOfControl alarm plays, the
## angle drifts and the shield bleeds — until a platform recharge lifts it back
## over 10000 (the recharge is 240 per frame, more than twice the bleed).
func _update_out_of_control(step: float) -> void:
	var dt := step * DT_UNITS_PER_SECOND
	if state.shield > OUT_OF_CONTROL_THRESHOLD:
		out_of_control = 0.0
	elif state.shield < OUT_OF_CONTROL_THRESHOLD and out_of_control == 0.0:
		var roll := float(randi() % 64 - randi() % 64)
		if roll > OUT_OF_CONTROL_ROLL:
			out_of_control = roll
			# 0x4015d1: the alarm starts at volume 100; the binary keeps
			# updating it through the sound vtable every frame.
			EventBus.play_sfx_requested.emit("outOfControl", position)
			_spawn_control_sparks()
			state.shield = OUT_OF_CONTROL_SHIELD
		else:
			out_of_control = 1.0

	if absf(out_of_control) <= OUT_OF_CONTROL_ACTIVE:
		return

	# 0x401577: the whole runaway block (thrust +2.5, angle drift, bleed) only
	# runs while |flag| > 1.0, so the quiet 1.0 flag is inert apart from
	# blocking a new roll until the shield recovers.

	# 0x401989: the working angle drifts by flag * 0.5 * dt degrees, so a high
	# roll leaves the ship spinning while the alarm keeps sounding.
	state.angle_degrees = wrapf(
		state.angle_degrees + out_of_control * OUT_OF_CONTROL_ANGLE_RATE * dt,
		0.0, 360.0
	)
	# 0x4019be: shield += ftol(dt * -85) = 102 points per 60 Hz frame.
	state.shield = maxi(0, state.shield + int(-OUT_OF_CONTROL_BLEED * dt))
	_emit_hud_updates()
	if state.shield <= 0:
		_destroy_ship(0)

## 0x4015de-0x40165c: 8 bursts of 80 FUN_00408f10 type-0x10 puffs around the
## ship position plus the last wall offset, each with +/-7 px of jitter.
func _spawn_control_sparks() -> void:
	for _i in range(OUT_OF_CONTROL_SPARK_BURSTS):
		var jitter := Vector2(
			float(randi() % 8 - randi() % 8),
			float(randi() % 8 - randi() % 8)
		)
		# Through EventBus (arena handler -> particle pool) so the online host
		# bridge replicates the sparks to the guest.
		EventBus.hit_puffs_requested.emit(
			position + _last_hit_offset + jitter,
			OUT_OF_CONTROL_SPARK_PUFFS, player_id
		)

func _handle_rotation_input(step: float) -> void:
	if _input_down("left"):
		state.rotate_left_continuous(step)
	elif _input_down("right"):
		state.rotate_right_continuous(step)

## Returns the last opaque sprite pixel that hits solid map material, matching
## the original row-major scan, or an empty dictionary when there is no hit.
func _collision_at(at_position: Vector2) -> Dictionary:
	if level_map == null or view == null:
		return {}

	var last_hit: Dictionary = {}
	for offset in view.get_collision_offsets():
		var cell := Vector2i(
			floori(at_position.x + offset.x),
			floori(at_position.y + offset.y)
		)
		var code := level_map.code_at(cell.x, cell.y)
		if LevelMapService.is_solid_code(code):
			last_hit = {"offset": offset, "code": code, "cell": cell}
	return last_hit

func _push_out(old_position: Vector2, offset: Vector2) -> Vector2:
	var pushed := old_position
	if offset.x > 0.0:
		pushed.x -= 1.0
	elif offset.x < 0.0:
		pushed.x += 1.0
	if offset.y > 0.0:
		pushed.y -= 1.0
	elif offset.y < 0.0:
		pushed.y += 1.0
	return pushed

## FUN_0040b820 second pass: each alive ship stamps its opaque mask pixels into
## the map as a ship marker (0xf0/0xf1); a later ship whose mask lands on a
## marker has hit the other ship. Both velocities are inverted and both ships
## lose 4096 * their own balance multiplier of shield. The marker approach is
## equivalent to comparing the two sprite silhouettes directly, and only the
## ship with the higher index detects (exactly like the original loop).
func _resolve_ship_contact() -> void:
	if not state.is_alive:
		return
	for node in get_tree().get_nodes_in_group(ships_group):
		var other := node as ShipController
		if other == null or other == self or not other.state.is_alive:
			continue
		if other.player_id >= player_id:
			continue
		if not _masks_overlap(other):
			continue
		state.velocity = -state.velocity
		other.state.velocity = -other.state.velocity
		# The marker code (0xf0/0xf1) indexes the WAR balance multiplier table
		# at 0x43bde0/0x43bde4; apply_damage() applies it per ship. No attacker:
		# the binary handles ship-ship damage inside the same collision pass and
		# does not award hit points for it.
		apply_damage(SHIP_CONTACT_DAMAGE, Vector2.ZERO, 0)
		other.apply_damage(SHIP_CONTACT_DAMAGE, Vector2.ZERO, 0)

func _masks_overlap(other: ShipController) -> bool:
	if view == null or other.view == null:
		return false
	var other_cells := {}
	var other_origin := Vector2i(floori(other.position.x), floori(other.position.y))
	for offset in other.view.get_collision_offsets():
		other_cells[other_origin + Vector2i(offset)] = true
	var own_origin := Vector2i(floori(position.x), floori(position.y))
	for offset in view.get_collision_offsets():
		if other_cells.has(own_origin + Vector2i(offset)):
			return true
	return false

func _on_impact(pre_step_velocity: Vector2, code: int, docked: bool = false) -> void:
	view.play_hit_effect()
	# 0x40be40/0x40be44: the offset of the last colliding pixel, reused as the
	# origin of the out-of-control sparks and of the impact dust.
	_last_hit_offset = _last_collision_offset

	# FUN_0040b820 damages the ship on every colliding frame. The speed term at
	# 0x40bf0f runs unconditionally; the flat 4096 at 0x40bf55 is added only
	# when the collided code is >= 0x80 and the docked flag (bee6) is clear,
	# i.e. a platform cell at (x+12, y+8) with |angle-180| below 5 degrees.
	# A clean landing therefore still pays for its speed and only the flat part
	# is waived.
	var multiplier := _damage_multiplier()
	var max_speed := maxf(absf(pre_step_velocity.x), absf(pre_step_velocity.y))
	var max_units := int(max_speed / UNIT_TO_PX_PER_SECOND)
	# ftol truncates each factor before the integer multiply (0x40bf1c/0x40bf23)
	# and again for the flat part (0x40bf62): 1.15 * 12000 gives 13799, not
	# 13800, so the multiplier is applied per component and truncated.
	var damage := int(WALL_SPEED_DAMAGE * multiplier) * max_units
	if not docked:
		damage += int(WALL_CONTACT_DAMAGE * multiplier)
	if damage > 0:
		_apply_damage_points(damage, Vector2.ZERO, 0)

	# Impact effects (0x40be55-0x40bec8). A wall hit always plays shipHit2; a
	# platform hit plays shipHitPLatform only above 0.15 units/tick of speed
	# magnitude (0x420720, FUN_0040c4c0 gives sqrt(vx² + vy²)). Above 0.5
	# units/tick of the fastest component (0x420640) every hit also bursts 25
	# type-0x14 dust puffs at the impact pixel and plays shipHit1 (wall) or
	# shipHitPLatform again (platform, the original really overlaps it).
	var impact_px := position + _last_collision_offset
	if LevelMapService.is_platform_code(code):
		if pre_step_velocity.length() > IMPACT_PLATFORM_SOUND_SPEED:
			EventBus.play_sfx_requested.emit("shipHitPLatform", impact_px)
		if max_speed > IMPACT_DUST_SPEED:
			EventBus.play_sfx_requested.emit("shipHitPLatform", impact_px)
			_emit_impact_dust(impact_px)
		return
	EventBus.play_sfx_requested.emit("shipHit2", impact_px)
	if max_speed > IMPACT_DUST_SPEED:
		EventBus.play_sfx_requested.emit("shipHit1", impact_px)
		_emit_impact_dust(impact_px)

## FUN_00408f10(x, y, 25, 0x14, 0): the impact dust cloud, same ±1 px spot
## search and (rand - rand)/64 units/tick velocity as every other 0x14 burst.
func _emit_impact_dust(impact_px: Vector2) -> void:
	if particle_pool == null:
		return
	particle_pool.emit_dust_puffs(impact_px, IMPACT_DUST_PUFFS)

## Mirrors the platform branch of FUN_0040b820: while touching a platform the
## original rotates the ship toward upright by 10 degrees per impact, then
## snaps exactly to 180 when within 10 degrees. Angles further out are nudged
## toward horizontal, so an oblique hit slides off instead of sticking.
func _apply_platform_dock_assist() -> void:
	var angle := state.angle_degrees
	if angle > 180.0 and angle < 225.0:
		angle -= 10.0
	if angle > 135.0 and angle < 180.0:
		angle += 10.0
	if angle > 225.0 and angle < 290.0:
		angle += 10.0
	if angle > 75.0 and angle < 135.0:
		angle -= 10.0
	if absf(wrapf(angle - 180.0, -180.0, 180.0)) < 10.0:
		angle = 180.0
	state.angle_degrees = wrapf(angle, 0.0, 360.0)

## Original collision code keeps tiny velocities for walls (they are only
## zeroed on the platform branch, see ShipPhysicsService.platform_bounce_velocity).

func _can_dock(pre_step_velocity: Vector2) -> bool:
	if docking_cooldown > 0.0:
		return false
	if pre_step_velocity.y < 0.0:
		return false
	return absf(wrapf(state.angle_degrees - 180.0, -180.0, 180.0)) <= DOCK_ANGLE_TOLERANCE

func _check_platform_docking() -> bool:
	if state.velocity.y < 0.0:
		return false
	if absf(wrapf(state.angle_degrees - 180.0, -180.0, 180.0)) > DOCK_ANGLE_TOLERANCE:
		return false
	if level_map == null:
		return false

	# Original check: the cell at x, y+8 must be a platform (0x81-0x83).
	var cell := Vector2i(floori(position.x), floori(position.y + 8.0))
	var code := level_map.code_at(cell.x, cell.y)
	if LevelMapService.is_platform_code(code):
		var top := cell.y
		while level_map.is_platform_at(cell.x, top - 1):
			top -= 1
		_dock_at(position.x, float(top), code)
		return true
	return false

func _dock_on_platform(collision: Dictionary) -> void:
	var cell: Vector2i = collision["cell"]
	var code := int(collision["code"])
	var top := cell.y
	if level_map:
		while level_map.is_platform_at(cell.x, top - 1):
			top -= 1
	_dock_at(position.x, float(top), code)

func _dock_at(x: float, platform_top: float, platform_code: int = 0) -> void:
	position = Vector2(x, platform_top - DOCK_SNAP_OFFSET)
	state.position = position
	state.velocity = Vector2.ZERO
	state.is_docked = true
	state.docked_platform_code = platform_code
	state.angle_degrees = 180.0
	water_timer = 0.0
	state.is_in_water = false
	if view:
		view.update_orientation(state.angle_step_index)
	EventBus.ship_docked.emit(player_id, true)
	EventBus.play_sfx_requested.emit("shipHitPLatform", position)
	EventBus.play_sfx_requested.emit("fuelFilling", position)

func _try_fire_gun() -> void:
	if gun_cooldown > 0.0:
		return

	var gun := clampi(state.selected_gun, 1, 4)
	var cost := GUN3_COST if gun == 3 else GUN_COST
	if state.ammo_gun < cost:
		return

	state.ammo_gun = maxi(0, state.ammo_gun - cost)
	gun_cooldown = GUN3_COOLDOWN_UNITS if gun == 3 else GUN_COOLDOWN_UNITS

	# Every weapon angle in the original goes through FUN_0040b330, which
	# snaps to the 64-step sprite grid (except Gun 4's random spread, added to
	# the raw angle).
	var q_angle := state.get_quantized_angle_degrees()
	var q_dir := ShipState.direction_from_degrees(q_angle)
	match gun:
		1:
			# FUN_00401000 case 1: one bullet 15 px ahead.
			_spawn_bullet(position + q_dir * 15.0, state.velocity + q_dir * BULLET_SPEED)
		2:
			# Case 2 (0x401ed5): one bullet 7 px out along
			# quantize(angle - offset), with offset -70 on the first shot and
			# +70 on the next (0x43bee5 toggled), so the muzzle alternates
			# between quantize(angle + 70) and quantize(angle - 70) and never
			# sits straight ahead. The bullet itself still flies along
			# quantize(angle) at 4 units/tick.
			var muzzle_dir := ShipState.direction_from_degrees(
					ShipState.quantize_degrees(state.angle_degrees + gun2_muzzle_side * 70.0))
			gun2_muzzle_side = -gun2_muzzle_side
			_spawn_bullet(position + muzzle_dir * 7.0, state.velocity + q_dir * BULLET_SPEED)
		3:
			# Case 3: centre bullet 12 px ahead at 4.3 units/tick, plus two
			# wing bullets 7 px out at quantize(angle +/- 70) and aimed at
			# quantize(angle) +/- 3.
			_spawn_bullet(position + q_dir * 12.0, state.velocity + q_dir * GUN3_CENTER_SPEED)
			for side in [-1.0, 1.0]:
				var wing_angle := ShipState.quantize_degrees(state.angle_degrees + side * 70.0)
				var muzzle_dir := ShipState.direction_from_degrees(wing_angle)
				var aim_dir := ShipState.direction_from_degrees(q_angle + side * 3.0)
				_spawn_bullet(position + muzzle_dir * 7.0, state.velocity + aim_dir * BULLET_SPEED)
		4:
			# Case 4: 15 px ahead, with (rand(255) - rand(255)) * 0.025 degrees
			# of spread added to the raw angle.
			var spread := float(randi() % 255 - randi() % 255) * 0.025
			var aim_dir := ShipState.direction_from_degrees(state.angle_degrees + spread)
			_spawn_bullet(position + q_dir * 15.0, state.velocity + aim_dir * BULLET_SPEED)

	EventBus.play_sfx_requested.emit("gun1Sound1", position)
	EventBus.projectile_fired.emit(player_id, gun, position, state.velocity)

func _spawn_bullet(
		spawn_pos: Vector2,
		bullet_velocity: Vector2,
		kind: int = ProjectileController.Kind.NORMAL,
		dmg: int = BULLET_DAMAGE
	) -> ProjectileController:
	var proj := projectile_scene.instantiate() as ProjectileController
	proj.ships_group = ships_group
	get_parent().add_child(proj)
	proj.setup(spawn_pos, bullet_velocity, player_id, dmg, level_map, kind)
	# FUN_00401000: a weapon fired over water splashes one droplet at the muzzle.
	if level_map != null:
		var cell := Vector2i(floori(spawn_pos.x), floori(spawn_pos.y))
		if level_map.code_at(cell.x, cell.y) == LevelMapService.CODE_WATER:
			EventBus.splash_requested.emit(spawn_pos, 1)
	return proj

func _try_fire_special() -> void:
	if special_cooldown > 0.0:
		return
	if state.ammo_special < SPECIAL_COST:
		return

	state.ammo_special = maxi(0, state.ammo_special - SPECIAL_COST)
	special_cooldown = SPECIAL_COOLDOWN_UNITS

	var q_dir := state.get_quantized_direction()
	var origin := position + q_dir * 15.0
	match state.selected_special:
		1: # Fragmentation bomb: bursts almost immediately into a radial spray.
			EventBus.play_sfx_requested.emit("S1_1", position)
			_spawn_bullet(origin, state.velocity + q_dir * BULLET_SPEED,
					ProjectileController.Kind.FRAGMENT, BULLET_DAMAGE)
		2: # Homing missile: 3 units/tick straight, homing after ~0.72 s. It
			# does no direct damage; its impact releases 100 bullets.
			EventBus.play_sfx_requested.emit("S2_1", position)
			_spawn_bullet(origin, state.velocity + q_dir * HOMING_SPEED,
					ProjectileController.Kind.HOMING, BULLET_DAMAGE)
		3: # Shockwave: flies for ~0.6 s, then a large radial burst.
			EventBus.play_sfx_requested.emit("S3_1", position)
			_spawn_bullet(origin, state.velocity + q_dir * BULLET_SPEED,
					ProjectileController.Kind.SHOCKWAVE, BULLET_DAMAGE)
		4: # Boost: +4 units/tick on the facing axis and 100 puffs (FUN_00410b80).
			# FUN_00410b80 reads be24, the velocity left by the previous physics
			# pass: the +4 of this boost lands in be10 and is not part of the
			# plume. Passing the boosted velocity would make the puffs almost
			# stationary relative to the ship and gut the shove by ~5x.
			# The plume request goes first so the network bridge replicates it
			# ahead of the sound.
			var plume_velocity := state.velocity
			state.velocity += q_dir * BULLET_SPEED
			EventBus.boost_requested.emit(
				position, plume_velocity, state.angle_degrees, player_id
			)
			EventBus.play_sfx_requested.emit("S4_1", position)
			view.play_hit_effect()

	EventBus.projectile_fired.emit(player_id, 4 + state.selected_special, origin, state.velocity)

func apply_damage(amount: int, impulse: Vector2, attacker_id: int) -> void:
	# The original refreshes the 1.15x balance multiplier at the start of the
	# frame, before the hit that may change the score, and truncates the product
	# toward zero (__ftol at 0x414434): 1.15 * 1200 costs 1379, not 1380.
	_apply_damage_points(int(float(amount) * _damage_multiplier()), impulse, attacker_id)

## Applies an already-scaled loss. The collision code truncates each component
## separately, exactly like the __ftol calls in FUN_0040b820, so it cannot go
## through apply_damage().
func _apply_damage_points(applied: int, impulse: Vector2, attacker_id: int) -> void:
	if not state.is_alive:
		return

	if match_rules != null and match_rules.is_war() and attacker_id > 0 and attacker_id != player_id:
		_award_hit_point(attacker_id)

	state.shield = maxi(0, state.shield - applied)
	state.velocity += impulse
	view.play_hit_effect()
	_emit_hud_updates()
	EventBus.damage_applied.emit(player_id, attacker_id, applied)

	if state.shield <= 0:
		_destroy_ship(attacker_id)

## FUN_00405010: a fragmentation bird that hits a ship before its timer does
## not burst. The shield is overwritten with int(0.85 * shield) - 5000
## (0x420674 = -0.85, offset -5000) and the ship gains 2/3 of the bird
## velocity (0x420670). No balance multiplier is applied: the original
## computes the new shield directly from the old one.
func apply_fragment_impact(bird_velocity: Vector2, attacker_id: int) -> void:
	if not state.is_alive:
		return

	var next_shield := floori(float(state.shield) * 0.85) - 5000
	var applied := state.shield - maxi(0, next_shield)

	if match_rules != null and match_rules.is_war() and attacker_id > 0 and attacker_id != player_id:
		_award_hit_point(attacker_id)

	state.shield = maxi(0, next_shield)
	state.velocity += bird_velocity * 0.6666667
	view.play_hit_effect()
	_emit_hud_updates()
	EventBus.damage_applied.emit(player_id, attacker_id, applied)

	if state.shield <= 0:
		_destroy_ship(attacker_id)

func _damage_multiplier() -> float:
	if match_rules == null or match_rules.player_count != 2:
		return 1.0
	var opponent_score := 0
	for node in get_tree().get_nodes_in_group(ships_group):
		var other := node as ShipController
		if other != null and other != self and other.player_id != player_id:
			opponent_score = other.state.score
			break
	return match_rules.damage_multiplier(state.score, opponent_score)

func _award_hit_point(attacker_id: int) -> void:
	var attacker := _find_ship(attacker_id)
	if attacker == null:
		return
	attacker.state.score += MatchRulesService.WAR_HIT_POINTS
	EventBus.score_updated.emit(attacker.player_id, attacker.state.score)

func _award_kill_points() -> void:
	if match_rules == null or not match_rules.is_war():
		return
	for node in get_tree().get_nodes_in_group(ships_group):
		var other := node as ShipController
		if other != null and other != self and other.player_id != player_id:
			other.state.score += MatchRulesService.WAR_KILL_POINTS
			EventBus.score_updated.emit(other.player_id, other.state.score)
			return

func _find_ship(p_id: int) -> ShipController:
	for node in get_tree().get_nodes_in_group(ships_group):
		var ship := node as ShipController
		if ship != null and ship.player_id == p_id:
			return ship
	return null

func _destroy_ship(killer_id: int) -> void:
	var death_velocity := state.velocity
	state.is_alive = false
	state.respawn_timer = RESPAWN_TIME_SECONDS
	state.velocity = Vector2.ZERO
	state.is_docked = false
	view.play_explosion_effect()
	# FUN_004095c0: 100 radial type-0x15 particles in the ship's player colours,
	# plus the arena's explosion flash (the port's stand-in for the original
	# blast rendering).
	if particle_pool != null:
		particle_pool.emit_death_burst(position, death_velocity, player_id)
	EventBus.explosion_occurred.emit(position, 48.0)
	EventBus.play_sfx_requested.emit("shipExp", position)

	if match_rules != null and match_rules.is_war():
		state.lives = maxi(0, state.lives - 1)
		_award_kill_points()

	EventBus.ship_destroyed.emit(player_id, killer_id)
	_emit_hud_updates()

func _can_respawn() -> bool:
	if match_rules != null and match_rules.is_war():
		return state.lives > 0
	return true

func _try_respawn() -> void:
	if not _can_respawn():
		return
	var spot := _find_respawn_position()
	position = spot["position"]
	state.reset_resources()
	state.position = position
	state.docked_platform_code = int(spot["platform_code"])
	state.is_docked = bool(spot["docked"])
	state.velocity = Vector2.ZERO
	state.is_in_water = false
	out_of_control = 0.0
	_elimination_sent = false
	water_timer = 0.0
	view.reset_view()
	view.set_player_colors(player_primary, player_secondary)
	view.update_orientation(state.angle_step_index)
	if state.is_docked:
		# A respawn on a platform is a real docking: the platform code makes the
		# recharge work (0x81/0x82), exactly like landing on it.
		EventBus.ship_docked.emit(player_id, true)
	EventBus.ship_spawned.emit(player_id, position)
	_emit_hud_updates()

## FUN_00411640/FUN_004105c0: after a death the ship reappears on a platform
## centre (top row - 8 px), not at a random x. A 0x81 base is preferred and the
## base the other ship is sitting on is skipped; only when no platform can host
## the ship does the original fall back to a 48x48 all-empty area
## (FUN_00410870), which leaves the ship in flight instead of docked.
func _find_respawn_position() -> Dictionary:
	if level_map == null:
		return {"position": spawn_position, "platform_code": 0, "docked": false}

	var platforms := active_platforms
	if platforms.is_empty():
		platforms = level_map.find_platforms()

	var spot := _pick_platform_spot(platforms)
	if not spot.is_empty():
		return spot

	var free_spot = level_map.find_free_spot(SPAWN_FREE_RECT, SPAWN_FREE_RECT)
	if free_spot != null:
		return {"position": free_spot, "platform_code": 0, "docked": false}
	return {"position": spawn_position, "platform_code": 0, "docked": false}

func _pick_platform_spot(platforms: Array) -> Dictionary:
	if platforms.is_empty():
		return {}

	# Base material first, auxiliary platform rows only as a fallback.
	var bases: Array[int] = []
	var others: Array[int] = []
	for i in range(platforms.size()):
		if _platform_top_code(platforms[i]) == LevelMapService.CODE_PLATFORM_A:
			bases.append(i)
		else:
			others.append(i)
	bases.shuffle()
	others.shuffle()
	_avoid_last_platform(bases)
	_avoid_last_platform(others)

	# Pass 1 skips the base the other ship is using; pass 2 still takes a base
	# rather than dropping the player in mid-air.
	for avoid_occupied in [true, false]:
		for group in [bases, others]:
			for index in group:
				var plat: Dictionary = platforms[index]
				if avoid_occupied and _platform_occupied(plat):
					continue
				var spot := _platform_spot(plat, avoid_occupied)
				if not spot.is_empty():
					_last_respawn_platform = index
					return spot
	return {}

func _platform_spot(plat: Dictionary, require_clear: bool) -> Dictionary:
	var x_start := float(plat["x_start"])
	var x_end := float(plat["x_end"])
	var top := float(plat["y"])
	var center := (x_start + x_end) * 0.5
	var code := level_map.code_at(int(center), int(top))
	if not LevelMapService.is_platform_code(code):
		return {}

	# The original always reappears at the platform centre. The small offsets
	# only cover a mask that would clip into solid cells at the edges.
	var candidates: Array[float] = [center]
	for offset in [-8.0, 8.0, -4.0, 4.0]:
		candidates.append(clampf(center + offset, x_start + 2.0, x_end - 2.0))
	for x in candidates:
		var candidate := Vector2(x, top - DOCK_SNAP_OFFSET)
		if not _collision_at(candidate).is_empty():
			continue
		if require_clear and _nearest_ship_distance(candidate) < SPAWN_CLEAR_RADIUS:
			continue
		return {"position": candidate, "platform_code": code, "docked": true}
	return {}

func _platform_top_code(plat: Dictionary) -> int:
	var x_start := float(plat["x_start"])
	var x_end := float(plat["x_end"])
	return level_map.code_at(int((x_start + x_end) * 0.5), int(plat["y"]))

## The original remembers the platform used by the previous spawn
## (DAT_00422034) and picks a different one when more than one exists.
func _avoid_last_platform(indices: Array[int]) -> void:
	if indices.size() < 2:
		return
	var last := indices.find(_last_respawn_platform)
	if last < 0:
		return
	indices.remove_at(last)
	indices.append(_last_respawn_platform)

func _platform_occupied(plat: Dictionary) -> bool:
	var x_start := float(plat["x_start"]) - SPAWN_CLEAR_RADIUS
	var x_end := float(plat["x_end"]) + SPAWN_CLEAR_RADIUS
	var top := float(plat["y"]) - DOCK_SNAP_OFFSET
	for node in get_tree().get_nodes_in_group(ships_group):
		var other := node as ShipController
		if other == null or other == self or not other.state.is_alive:
			continue
		if other.position.x >= x_start and other.position.x <= x_end \
				and absf(other.position.y - top) < SPAWN_CLEAR_RADIUS:
			return true
	return false

func _nearest_ship_distance(at: Vector2) -> float:
	var nearest := INF
	for node in get_tree().get_nodes_in_group(ships_group):
		var other := node as ShipController
		if other == null or other == self or not other.state.is_alive:
			continue
		nearest = minf(nearest, at.distance_to(other.position))
	return nearest

func _emit_hud_updates() -> void:
	EventBus.ship_shield_changed.emit(player_id, state.shield, ShipState.MAX_RESOURCE_VALUE)
	EventBus.ship_fuel_changed.emit(player_id, state.fuel, ShipState.MAX_RESOURCE_VALUE)
	EventBus.ship_ammo_changed.emit(player_id, 1, state.ammo_gun)
	EventBus.ship_ammo_changed.emit(player_id, 2, state.ammo_special)
	EventBus.score_updated.emit(player_id, state.score)
