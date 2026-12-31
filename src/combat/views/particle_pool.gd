class_name ParticlePool
extends Node2D

## Shared particle pools, transcribed from the original's three arrays:
##
## * exhaust pool (DAT_00430508): 7 floats per entry, capped at 1500, where the
##   type byte is also the fade counter (0xc0 + rand(63), decreasing by 10*dt
##   per frame). Drawn as one pixel whose colour index is 0xFF - (type >> 4):
##   a 32-entry palette ramp shared with frames640.bear (240..255 yellow to
##   dark red for types 0..255, 224..239 grey for the fragmentation cloud,
##   whose types run up to 0x1ff). Update FUN_00406400.
## * bird pool (DAT_00453d38): 7 floats per entry [x, y, vx, vy, counter, type,
##   owner], capped at 1500. Effect sprites drawn by FUN_004046e0: water pops
##   (0x12), dust (0x14), hit puffs (0x10) and the ship death burst (0x15);
##   update FUN_00405010.
## * water pool (DAT_0043cf78): 5 floats per entry, capped at 1500, emitted by
##   the exhaust when a puff lands on water; update/draw FUN_004060a0.
##
## Emission is FUN_00401000 (thrust branch), FUN_00408f10 (generic bird
## emitter), FUN_00409360 (frag cloud), FUN_004095c0 (death burst) and
## FUN_004096f0 (shrapnel). Velocity is kept in the original's units (1 unit =
## 72 px/s at 60 Hz) and converted to px/s on insert.

const MAX_PARTICLES: int = 1500
const MAX_BIRDS: int = 1500
const UNIT_TO_PX_PER_SECOND: float = 72.0

## FUN_00406400: a puff that lands on a ship marker (0xf0/0xf1) transfers its
## own velocity, divided by 30, to that ship and disappears. The puff that has
## already bounced off a platform carries the 0xff flag and is spent.
const EXHAUST_SHIP_PUSH_DIVISOR: float = 30.0

## Particle velocity = ship velocity + 3 units/tick along the exhaust axis.
const PARTICLE_SPEED: float = 3.0 * UNIT_TO_PX_PER_SECOND
## Type/fade decays by 10 units per dt tick: 720 per second, 12 per frame.
const PARTICLE_FADE_PER_SECOND: float = 10.0 * UNIT_TO_PX_PER_SECOND
const PARTICLE_MAX_TYPE: int = 0xff

## Water pool damping/gravity. FUN_004060a0: 99 % of the velocity per 60 Hz
## frame, buoyancy/downward acceleration of 0.008 units/tick per frame.
const BUBBLE_SPEED_SCALE: float = 0.1
const WATER_DAMPING_PER_FRAME: float = 0.99
const WATER_GRAVITY: float = 0.008 * UNIT_TO_PX_PER_SECOND * 60.0 # 34.56 px/s²
## FUN_00409820: droplets and pops start with
## (rand(255) - rand(255)) / 1024 units/tick on each axis.
const SPLASH_SPEED_SCALE: float = 1.0 / 1024.0
const SPLASH_JITTER_SCALE: float = 0.0005
## Bird kind 0x12 (bubble-pop pixel): x jitter +/-0.6 px per frame.
const POP_X_JITTER: float = 0.04

## Bird pool types (FUN_00405010 / FUN_004046e0).
const BIRD_PLUS: int = 0x10
const BIRD_POP: int = 0x12
const BIRD_DUST: int = 0x14
const BIRD_SHAPE: int = 0x15
## FUN_00405010: dust counters drop by ftol(dt * -16) per frame.
const DUST_FADE_PER_SECOND: float = 16.0 * UNIT_TO_PX_PER_SECOND
## FUN_00408f10: generic bird emitter jitter, (rand(255) - rand(255)) / 64.
const BIRD_JITTER_SCALE: float = 1.0 / 64.0
## FUN_00405010 type 0x15: terrain contact emits 50 dust (and, when its shape
## id is 7, plays shipHit2 and splits into 4 smaller shapes), a ship contact
## emits 150 dust, pushes the ship by a quarter of the particle velocity and
## costs ftol(balance multiplier * 2000) shield (0x420684, table 0x43ba20).
const SHAPE_TERRAIN_DUST: int = 50
const SHAPE_SHIP_DUST: int = 150
const SHAPE_SHIP_PUSH_FRACTION: float = 0.25
const SHAPE_SHIP_DAMAGE: int = 2000
## 0x405540: when the pre-move cell is 0x01 (water) the hit also sheds 5
## droplets (FUN_00409820(x, y, 5, 0x13)).
const SHAPE_SHIP_DROPLETS: int = 5
## Terrain contact with shape id 7: 4 new shapes at -25 % velocity
## (0x420680) plus a (rand(255)-rand(255)) * 0.005 units/tick jitter
## (0x42067c), shape id rejection-sampled 0..6 (FUN_0040b580(6): mask
## 6|3|1 = 7, redraw while > 6).
const SHAPE_SPLIT_COUNT: int = 4
const SHAPE_SPLIT_VELOCITY_FRACTION: float = -0.25
const SHAPE_SPLIT_JITTER_SCALE: float = 0.005
const SHAPE_SPLIT_SHAPES: int = 6
const SHAPE_SPLIT_ID: int = 7
## FUN_004086f0 is an LSB mask: rand(3) is rng & 3, so the air/water
## sparkle happens on a 1-in-4 roll, not 1-in-3.
const SHAPE_SPARKLE_MODULUS: int = 4

## FUN_004095c0 ship explosion: 100 type-0x15 particles in a full circle.
## Shape id is rand(7) = rng & 7, i.e. 0..7 (8 draws 4x4 blocks).
const DEATH_BURST_COUNT: int = 100
const DEATH_BURST_TYPE: int = BIRD_SHAPE
const DEATH_BURST_SHAPES: int = 8
## FUN_004095c0 compares the bird count with 0x6a4 (1700) instead of the
## 0x5dc (1500) used by every other emitter, so a death burst can push the
## pool past 1500 up to 1700 entries (update and draw walk the whole count).
const DEATH_BURST_CAP: int = 1700

## Water droplets are plain palette pixels (FUN_004060a0 draws 0xE0 = white).
const BUBBLE_COLOR: Color = Color8(0xff, 0xff, 0xff)
## Bird kind 0x12 = palette entry 0xD0, a pure blue pixel.
const POP_COLOR: Color = Color8(0x00, 0x00, 0xff)
## Default plus (types other than 9): yellow arms, red core (0xF0/0xCB).
const PLUS_ARM_COLOR: Color = Color8(0xff, 0xff, 0x00)
const PLUS_CORE_COLOR: Color = Color8(0xff, 0x00, 0x00)

## Palette ramp drawn as 0xFF - (type >> 4), i.e. index i is frames640.bear
## palette entry 255 - i. Indices 0..15: #6d0000..#ffff00 (types 0..255);
## 16..31: #373737..#ffffff (types 256..511, the frag cloud).
const PARTICLE_RAMP: Array[Color] = [
	Color8(0x6d, 0x00, 0x00), # 255
	Color8(0x77, 0x11, 0x00), # 254
	Color8(0x80, 0x22, 0x00), # 253
	Color8(0x8a, 0x33, 0x00), # 252
	Color8(0x94, 0x44, 0x00), # 251
	Color8(0x9e, 0x55, 0x00), # 250
	Color8(0xa7, 0x66, 0x00), # 249
	Color8(0xb1, 0x77, 0x00), # 248
	Color8(0xbb, 0x88, 0x00), # 247
	Color8(0xc5, 0x99, 0x00), # 246
	Color8(0xce, 0xaa, 0x00), # 245
	Color8(0xd8, 0xbb, 0x00), # 244
	Color8(0xe2, 0xcc, 0x00), # 243
	Color8(0xec, 0xdd, 0x00), # 242
	Color8(0xf5, 0xee, 0x00), # 241
	Color8(0xff, 0xff, 0x00), # 240
	Color8(0x37, 0x37, 0x37), # 239
	Color8(0x44, 0x44, 0x44), # 238
	Color8(0x52, 0x52, 0x52), # 237
	Color8(0x5f, 0x5f, 0x5f), # 236
	Color8(0x6c, 0x6c, 0x6c), # 235
	Color8(0x7a, 0x7a, 0x7a), # 234
	Color8(0x87, 0x87, 0x87), # 233
	Color8(0x94, 0x94, 0x94), # 232
	Color8(0xa2, 0xa2, 0xa2), # 231
	Color8(0xaf, 0xaf, 0xaf), # 230
	Color8(0xbc, 0xbc, 0xbc), # 229
	Color8(0xca, 0xca, 0xca), # 228
	Color8(0xd7, 0xd7, 0xd7), # 227
	Color8(0xe4, 0xe4, 0xe4), # 226
	Color8(0xf2, 0xf2, 0xf2), # 225
	Color8(0xff, 0xff, 0xff), # 224
]

var level_map: LevelMapService = null
## Ships group of the owning arena (online tests run two arenas in one process).
var ships_group: String = "ships"
## Guest replica mode: the pool only draws. Exhaust/bird particles never push
## ships (FUN_00406400 velocity/30, FUN_00405010 shape hit damage/push) and
## shape terrain/ship contacts and split spawns stay silent: those gameplay
## effects are simulated by the host and arrive as snapshots/events.
var visual_only: bool = false
## Host: when true, every shape spawned (death burst, reactive blast, splits)
## and every pool-internal dust burst (shape hitting terrain or a ship) is
## logged for MatchNetwork to replicate to the guest with the host's values.
var net_capture: bool = false
var _captured: Array[Dictionary] = []

## Host: returns and clears the spawns logged since the last call.
func drain_captured() -> Array[Dictionary]:
	var out := _captured
	_captured = []
	return out

## Guest: a dust burst at the host's already-resolved spot, re-rolled locally
## like any other FUN_00408f10 type-0x14 burst.
func emit_replica_burst(at_position: Vector2, count: int, bird_type: int,
		owner_id: int) -> void:
	_emit_birds(at_position, count, bird_type, owner_id, BIRD_JITTER_SCALE)

## Sprite-palette grey entries 0xDF..0xEF (223..239) used by the dust puffs and
## by the homing missile ring. The ramp holds 239..224 at indices 16..31; 223
## sits one below it and clamps to the white end.
static func grey_entry(entry: int) -> Color:
	return PARTICLE_RAMP[clampi(16 + (239 - entry), 16, 31)]

var _exhaust_pos := PackedVector2Array()
var _exhaust_vel := PackedVector2Array()
var _exhaust_type := PackedInt32Array()
## Original field piVar10[1]: 0 while fresh, 0xff after a platform bounce.
var _exhaust_spent := PackedByteArray()

var _bird_pos := PackedVector2Array()
var _bird_vel := PackedVector2Array()
## Original field [4]: dust fade counter / 0x15 shape id / 0x10 random seed.
var _bird_counter := PackedInt32Array()
var _bird_type := PackedInt32Array()
## Original field [6]: player that owns the effect (1-based player id here).
var _bird_owner := PackedInt32Array()

var _bubble_pos := PackedVector2Array()
var _bubble_vel := PackedVector2Array()

## Guest replay: appends bird entries (dust, pop, shape) with the host's values.
func add_bird_replica(
		positions: PackedVector2Array,
		velocities: PackedVector2Array,
		counters: PackedInt32Array,
		types: PackedInt32Array,
		owners: PackedInt32Array
	) -> void:
	for i in range(positions.size()):
		if _bird_pos.size() >= MAX_BIRDS:
			break
		_bird_pos.append(positions[i])
		_bird_vel.append(velocities[i])
		_bird_counter.append(counters[i])
		_bird_type.append(types[i])
		_bird_owner.append(owners[i])
	queue_redraw()

## Removes the last `count` bird entries (a shape replaced by its host dust).
func trim_birds(count: int) -> void:
	for _i in range(count):
		if _bird_pos.is_empty():
			return
		_remove_bird(_bird_pos.size() - 1)

func _physics_process(delta: float) -> void:
	var had_particles := not _exhaust_pos.is_empty() \
			or not _bird_pos.is_empty() or not _bubble_pos.is_empty()
	_update_exhaust(delta)
	_update_bubbles(delta)
	_update_birds(delta)
	if had_particles or not _exhaust_pos.is_empty() \
			or not _bird_pos.is_empty() or not _bubble_pos.is_empty():
		queue_redraw()

func _draw() -> void:
	for i in range(_exhaust_pos.size()):
		var index := clampi(_exhaust_type[i] >> 4, 0, PARTICLE_RAMP.size() - 1)
		draw_rect(Rect2(_exhaust_pos[i].floor(), Vector2.ONE), PARTICLE_RAMP[index])
	for i in range(_bubble_pos.size()):
		draw_rect(Rect2(_bubble_pos[i].floor(), Vector2.ONE), BUBBLE_COLOR)
	var palettes: Dictionary = {}
	for i in range(_bird_pos.size()):
		var origin := _bird_pos[i].floor()
		match _bird_type[i]:
			BIRD_POP:
				draw_rect(Rect2(origin, Vector2.ONE), POP_COLOR)
			BIRD_DUST:
				# Colour 0xEF - (counter >> 4): palette 239..224.
				var ramp_index := 16 + clampi(_bird_counter[i] >> 4, 0, 15)
				draw_rect(Rect2(origin, Vector2.ONE), PARTICLE_RAMP[ramp_index])
			BIRD_SHAPE:
				_draw_shape(origin, _bird_counter[i], _bird_owner[i], palettes)
			_:
				_draw_plus(origin, PLUS_ARM_COLOR, PLUS_CORE_COLOR)

## FUN_004046e0 default: a 3x3 plus with yellow arms and a red core.
func _draw_plus(origin: Vector2, arm: Color, core: Color) -> void:
	draw_rect(Rect2(origin + Vector2(1, 0), Vector2.ONE), arm)
	draw_rect(Rect2(origin + Vector2(0, 1), Vector2.ONE), arm)
	draw_rect(Rect2(origin + Vector2(1, 1), Vector2.ONE), core)
	draw_rect(Rect2(origin + Vector2(2, 1), Vector2.ONE), arm)
	draw_rect(Rect2(origin + Vector2(1, 2), Vector2.ONE), arm)

## FUN_004046e0 type 0x15: the shape id is the counter (rand(7)), the colours
## are the owner's two-tone ship palette.
func _draw_shape(
		origin: Vector2, shape: int, owner_id: int, palettes: Dictionary
	) -> void:
	var palette: Array = palettes.get(owner_id, [])
	if palette.is_empty():
		palette = _player_palette(owner_id)
		palettes[owner_id] = palette
	var primary: Color = palette[0]
	var secondary: Color = palette[1]
	match shape:
		0, 1, 2, 3:
			draw_rect(Rect2(origin, Vector2.ONE), primary)
			draw_rect(Rect2(origin + Vector2(1, 0), Vector2.ONE), primary)
			draw_rect(Rect2(origin + Vector2(0, 1), Vector2.ONE), primary)
			draw_rect(Rect2(origin + Vector2(1, 1), Vector2.ONE), primary)
		4:
			_draw_plus(origin, primary, primary)
		5:
			_draw_plus(origin, secondary, secondary)
		6:
			# Row 0: P P S S S; (0,1) = S; (0,2) = P.
			draw_rect(Rect2(origin, Vector2.ONE), primary)
			draw_rect(Rect2(origin + Vector2(1, 0), Vector2.ONE), primary)
			draw_rect(Rect2(origin + Vector2(2, 0), Vector2.ONE), secondary)
			draw_rect(Rect2(origin + Vector2(3, 0), Vector2.ONE), secondary)
			draw_rect(Rect2(origin + Vector2(4, 0), Vector2.ONE), secondary)
			draw_rect(Rect2(origin + Vector2(0, 1), Vector2.ONE), secondary)
			draw_rect(Rect2(origin + Vector2(0, 2), Vector2.ONE), primary)
		7:
			for y in range(4):
				for x in range(4):
					draw_rect(Rect2(origin + Vector2(x, y), Vector2.ONE), primary)

func _player_palette(owner_id: int) -> Array:
	for node in get_tree().get_nodes_in_group(ships_group):
		var ship := node as ShipController
		if ship != null and ship.player_id == owner_id:
			return [ship.player_primary, ship.player_secondary]
	# No ship for this owner (e.g. the arena is gone): player 1 colours.
	return [Color8(0x00, 0xc0, 0xa0), Color8(0x00, 0x60, 0x50)]

## FUN_00401000 thrust branch: 1 puff while thrusting, plus +2/+2/+3 rolls
## against 64/128/192 times the thrust amount (0x4205c4/0x4205c0/0x4205bc); all
## three use the same roll, so a normal key gives 8 (roll 0..63), 6, 4 or 1.
## The out-of-control state raises the amount to 3.5, which multiplies the
## thresholds by 3.5 and makes the engine puff non-stop.
func emit_thrust(
		ship_position: Vector2,
		ship_velocity: Vector2,
		angle_degrees: float,
		thrust_amount: float = 1.0
	) -> void:
	var count := 1
	var roll := float(randi() % 256)
	if roll < 64.0 * thrust_amount:
		count += 2
	if roll < 128.0 * thrust_amount:
		count += 2
	if roll < 192.0 * thrust_amount:
		count += 3
	for _i in range(count):
		_emit_puff(ship_position, ship_velocity, angle_degrees)
	queue_redraw()

func _emit_puff(ship_position: Vector2, ship_velocity: Vector2, angle_degrees: float) -> void:
	# Offset 6 + rand(4) px along the raw ship axis, behind the nozzle.
	var back_offset := 6.0 + float(randi() % 4)
	var back := -ShipState.direction_from_degrees(angle_degrees)
	var spot := ship_position + back * back_offset

	var code := LevelMapService.CODE_EMPTY
	if level_map != null:
		code = level_map.code_at(int(spot.x), int(spot.y))

	if code == LevelMapService.CODE_WATER:
		_emit_bubble(spot, ship_velocity, angle_degrees)
		return
	if code != LevelMapService.CODE_EMPTY:
		return

	if _exhaust_pos.size() >= MAX_PARTICLES:
		return
	# Velocity direction: quantised angle + (rand(255)-rand(255))*0.04 + 180.
	var spread := float(randi() % 256 - randi() % 256) * 0.04
	var quantized := ShipState.quantize_degrees(angle_degrees)
	var direction := -ShipState.direction_from_degrees(quantized + spread)
	_exhaust_pos.append(spot)
	_exhaust_vel.append(ship_velocity + direction * PARTICLE_SPEED)
	_exhaust_type.append(0xc0 + randi() % 64)
	_exhaust_spent.append(0)

## FUN_004096f0: radial shrapnel puffs. Each particle picks a random direction
## (rand(2047) * 0.17857143 rad) and a speed of (rand(511) + 3072) * 0.1 *
## pi/180 units/tick (386..450 px/s), type 0xff, and adds the base velocity the
## caller passes (the shockwave timer uses 25 % of the bird velocity, a
## collision and the reactive-material blast pass zero).
func emit_shrapnel(
		explosion_position: Vector2,
		count: int,
		base_velocity: Vector2 = Vector2.ZERO
	) -> void:
	for _i in range(count):
		if _exhaust_pos.size() >= MAX_PARTICLES:
			return
		var angle := float(randi() % 2048) * 0.17857143
		var speed := float(randi() % 512 + 3072) * 0.1 * PI / 180.0 \
				* UNIT_TO_PX_PER_SECOND
		_exhaust_pos.append(explosion_position)
		_exhaust_vel.append(base_velocity + Vector2(sin(angle), cos(angle)) * speed)
		_exhaust_type.append(PARTICLE_MAX_TYPE)
		_exhaust_spent.append(0)
	queue_redraw()

## FUN_00409360: the fragmentation bomb's own puff cloud. It differs from
## FUN_004096f0: 250 puffs, random type 0..0x1ff (so random palette ramp and
## lifetime), a random speed of rand(2047) * 0.05 * pi/180 units/tick
## (0..129 px/s), plus 25 % of the bomb velocity.
func emit_frag_burst(explosion_position: Vector2, base_velocity: Vector2) -> void:
	for _i in range(250):
		if _exhaust_pos.size() >= MAX_PARTICLES:
			return
		var angle := float(randi() % 2048) * 0.17857143
		var speed := float(randi() % 2048) * 0.05 * PI / 180.0 \
				* UNIT_TO_PX_PER_SECOND
		_exhaust_pos.append(explosion_position)
		_exhaust_vel.append(
			base_velocity + Vector2(sin(angle), cos(angle)) * speed
		)
		_exhaust_type.append(randi() % 512)
		_exhaust_spent.append(0)
	queue_redraw()

## FUN_00408f10 with type 0x10: impact cloud of a special bird that dies on a
## cell >= 0x80 (the fragmentation bomb and the homing missile use 50). Even
## though the type is 0x10, the emitter writes these into the **exhaust** pool
## (0x430508) with fade 0xff, so they are single yellow pixels and push ships
## with the usual velocity/30 rule. The whole call goes through the same spot
## search as dust (0x4090bf-0x40910f): the exact cell, then up to 14 retries on
## the four diagonal neighbours, rejecting only code 0x80; after 15 failed
## checks nothing is emitted. Each puff gets (rand(255) - rand(255)) / 64
## units/tick on both axes.
func emit_hit_puffs(
		explosion_position: Vector2, count: int, _owner_id: int = 1
	) -> void:
	var spot: Variant = _spot_search(explosion_position)
	if spot == null:
		return
	for _i in range(count):
		if _exhaust_pos.size() >= MAX_PARTICLES:
			return
		var vx := float(randi() % 256 - randi() % 256) * BIRD_JITTER_SCALE \
				* UNIT_TO_PX_PER_SECOND
		var vy := float(randi() % 256 - randi() % 256) * BIRD_JITTER_SCALE \
				* UNIT_TO_PX_PER_SECOND
		_exhaust_pos.append(spot)
		_exhaust_vel.append(Vector2(vx, vy))
		_exhaust_type.append(PARTICLE_MAX_TYPE)
		_exhaust_spent.append(0)
	queue_redraw()

## FUN_00410b80: the boost emits 100 type-0xff puffs 6..31 px behind the ship,
## flying backwards at 5 units/tick (360 px/s) with a +/-17.07 degree spread.
func emit_boost(
		ship_position: Vector2,
		ship_velocity: Vector2,
		angle_degrees: float,
		count: int = 100
	) -> void:
	for _i in range(count):
		if _exhaust_pos.size() >= MAX_PARTICLES:
			return
		var back_offset := 6.0 + float(randi() % 26)
		var back := -ShipState.direction_from_degrees(angle_degrees)
		var spread := float(randi() % 256 - randi() % 256) * 0.06666667
		var direction := -ShipState.direction_from_degrees(angle_degrees + spread)
		_exhaust_pos.append(ship_position + back * back_offset)
		_exhaust_vel.append(
			ship_velocity + direction * 5.0 * UNIT_TO_PX_PER_SECOND
		)
		_exhaust_type.append(PARTICLE_MAX_TYPE)
		_exhaust_spent.append(0)
	queue_redraw()

## FUN_004095c0: the ship death burst. Each of the 100 particles picks a full
## circle direction (rand(127) * 0.049456 rad), a speed of
## (rand(255) + 50) * pi/180 units/tick plus 10 % of the ship velocity, and a
## shape id rand(7) (rng & 7, 0..7) in the owner's player colours.
func emit_death_burst(
		ship_position: Vector2, ship_velocity: Vector2, owner_id: int = 1
	) -> void:
	for _i in range(DEATH_BURST_COUNT):
		if _bird_pos.size() >= DEATH_BURST_CAP:
			return
		var angle := float(randi() % 128) * 0.049456
		var speed := float(randi() % 256 + 50) * PI / 180.0 \
				* UNIT_TO_PX_PER_SECOND
		_bird_pos.append(ship_position)
		_bird_vel.append(
			ship_velocity * 0.1 + Vector2(sin(angle), cos(angle)) * speed
		)
		_bird_counter.append(randi() % DEATH_BURST_SHAPES)
		_bird_type.append(DEATH_BURST_TYPE)
		_bird_owner.append(owner_id)
		if net_capture:
			_captured.append({"kind": "shape", "pos": ship_position,
					"vel": _bird_vel[_bird_vel.size() - 1],
					"counter": _bird_counter[_bird_counter.size() - 1],
					"type": DEATH_BURST_TYPE, "owner": owner_id})
	queue_redraw()

## FUN_00408f10 generic bird emitter: type, owner and the (rand(255) -
## rand(255)) * scale units/tick jitter on both axes.
func _emit_birds(
		at_position: Vector2,
		count: int,
		bird_type: int,
		owner_id: int,
		jitter_scale: float
	) -> void:
	for _i in range(count):
		if _bird_pos.size() >= MAX_BIRDS:
			return
		var vx := float(randi() % 256 - randi() % 256) * jitter_scale \
				* UNIT_TO_PX_PER_SECOND
		var vy := float(randi() % 256 - randi() % 256) * jitter_scale \
				* UNIT_TO_PX_PER_SECOND
		_bird_pos.append(at_position)
		_bird_vel.append(Vector2(vx, vy))
		_bird_counter.append(randi() % 256)
		_bird_type.append(bird_type)
		_bird_owner.append(owner_id)
	queue_redraw()

## FUN_00408f10 with type 0x14: dust emitted by the death burst when it hits
## terrain (50) or a ship (150). The original first runs the spot search
## (0x408f44-0x408f8e) once per call; after 15 failed checks nothing is
## emitted.
func _emit_dust(at_position: Vector2, count: int, owner_id: int = 0) -> void:
	var spot: Variant = _spot_search(at_position)
	if spot == null:
		return
	_emit_birds(spot, count, BIRD_DUST, owner_id, BIRD_JITTER_SCALE)

## FUN_00408f10 type 0x14 from outside the pool (reactive material: 30 dust
## puffs for every bullet that hits 0x84).
func emit_dust_puffs(at_position: Vector2, count: int) -> void:
	_emit_dust(at_position, count)

## FUN_00408f10 spot search (0x408f44-0x408f8e, repeated identically for type
## 0x10 at 0x4090bf-0x40910f and type 8 at 0x409220-0x409270): tests the exact
## cell first, then at most 14 retries (iVar4 reaches 15 on the 15th failure
## and the function returns without emitting) with a fresh +/-1 integer offset
## on both axes per retry: rand(2) is rng & 2, so 0 -> -1 and 2 -> +1 (never 0,
## so only the four diagonal neighbours are probed). The row test is
## ftol(pos.y + dy) (0x408f48 adds the offset before __ftol), the column adds
## the integer offset to ftol(pos.x), equivalent for positive coordinates. The
## emitted position is the original float position plus the integer offset
## (0x408fe8/0x408fee, (float)local_4 + param_1), not a cell corner. Only code
## 0x80 is rejected: dust landing on a platform, reactive cell or ship marker
## is emitted there and dies on its first update, as in the original.
func _spot_search(at_position: Vector2) -> Variant:
	return spot_search(level_map, at_position)

## Shared FUN_00408f10 spot search. The type-8 branch (the homing missile's
## 100-bullet spray, 0x409220) runs the same loop in FUN_00408f10 before
## writing to the ordinary bullet array (0x460990), so the projectiles use
## this static form directly.
static func spot_search(map: LevelMapService, at_position: Vector2) -> Variant:
	if map == null:
		return at_position
	var cell := Vector2i(int(at_position.x), int(at_position.y))
	if map.code_at(cell.x, cell.y) != LevelMapService.CODE_SOLID:
		return at_position
	for _i in range(14):
		var dx := (randi() & 2) - 1
		var dy := (randi() & 2) - 1
		var candidate := cell + Vector2i(dx, dy)
		if map.code_at(candidate.x, candidate.y) != LevelMapService.CODE_SOLID:
			return at_position + Vector2(float(dx), float(dy))
	# 0x408f8b: the 15th failure returns without emitting anything.
	return null

## FUN_00405010 type-0x15 sparkle: one exhaust puff (type 0xff) with a tiny
## random velocity, emitted on a rand(3) == 0 roll (rng & 3, one chance in
## four) while the shape flies through open air or water.
func _emit_sparkle(at_position: Vector2) -> void:
	if _exhaust_pos.size() >= MAX_PARTICLES:
		return
	var vx := float(randi() % 256 - randi() % 256) * SPLASH_SPEED_SCALE \
			* UNIT_TO_PX_PER_SECOND
	var vy := float(randi() % 256 - randi() % 256) * SPLASH_SPEED_SCALE \
			* UNIT_TO_PX_PER_SECOND
	_exhaust_pos.append(at_position)
	_exhaust_vel.append(Vector2(vx, vy))
	_exhaust_type.append(PARTICLE_MAX_TYPE)
	_exhaust_spent.append(0)

func _emit_bubble(
		spot: Vector2,
		ship_velocity: Vector2,
		angle_degrees: float
	) -> void:
	if _bubble_pos.size() >= MAX_PARTICLES:
		return
	# Bubbles inherit a tenth of the exhaust velocity (FUN_00401000).
	var spread := float(randi() % 256 - randi() % 256) * 0.04
	var quantized := ShipState.quantize_degrees(angle_degrees)
	var direction := -ShipState.direction_from_degrees(quantized + spread)
	_bubble_pos.append(spot)
	_bubble_vel.append((ship_velocity + direction * PARTICLE_SPEED) * BUBBLE_SPEED_SCALE)

## FUN_00409820 with mode 0x13: water droplets (splash pixels). Each one starts
## with (rand(255)-rand(255))/1024 units/tick on both axes (max ~±18 px/s).
func emit_splash(water_position: Vector2, count: int) -> void:
	_emit_water_particles(water_position, count)

## FUN_00409820 with any other mode (0x12): bubble pops. The original creates
## bird records of type 0x12 that fall and die on the first non-empty map cell.
func _emit_pops(water_position: Vector2, count: int) -> void:
	for _i in range(count):
		if _bird_pos.size() >= MAX_BIRDS:
			return
		var vx := float(randi() % 256 - randi() % 256) * SPLASH_SPEED_SCALE \
				* UNIT_TO_PX_PER_SECOND
		var vy := float(randi() % 256 - randi() % 256) * SPLASH_SPEED_SCALE \
				* UNIT_TO_PX_PER_SECOND
		_bird_pos.append(water_position)
		_bird_vel.append(Vector2(vx, vy))
		_bird_counter.append(randi() % 256)
		_bird_type.append(BIRD_POP)
		_bird_owner.append(0)
	queue_redraw()

## FUN_0040b820 water branch: while the "in water" timer (0x43be38) is still
## running the ship sheds bubble pops (type 0x12) — position within rand(7) px
## of the ship on both axes, vx = 0, vy = -rand(31) * 0.01 units/tick (up to
## 22 px/s upward). The caller rolls the timer/128 probability.
func emit_water_trail(ship_position: Vector2) -> void:
	if _bird_pos.size() >= MAX_BIRDS:
		return
	var spot := ship_position + Vector2(
		float(randi() % 8 - randi() % 8),
		float(randi() % 8 - randi() % 8)
	)
	var vy := -float(randi() % 32) * 0.01 * UNIT_TO_PX_PER_SECOND
	_bird_pos.append(spot)
	_bird_vel.append(Vector2(0.0, vy))
	_bird_counter.append(0)
	_bird_type.append(BIRD_POP)
	_bird_owner.append(0)
	queue_redraw()

func _emit_water_particles(world_position: Vector2, count: int) -> void:
	for _i in range(count):
		if _bubble_pos.size() >= MAX_PARTICLES:
			return
		var vx := float(randi() % 256 - randi() % 256) * SPLASH_SPEED_SCALE \
				* UNIT_TO_PX_PER_SECOND
		var vy := float(randi() % 256 - randi() % 256) * SPLASH_SPEED_SCALE \
				* UNIT_TO_PX_PER_SECOND
		_bubble_pos.append(world_position)
		_bubble_vel.append(Vector2(vx, vy))
	queue_redraw()

## FUN_00406400. Positions stay float in the pool (fstp [esi-0x10]/[esi-0xc]);
## the original truncates them with __ftol only for the boundary test and the
## map cell lookup. Compaction is done by removing dead entries backwards.
func _update_exhaust(delta: float) -> void:
	if _exhaust_pos.is_empty():
		return
	var fade := int(round(PARTICLE_FADE_PER_SECOND * delta))
	for i in range(_exhaust_pos.size() - 1, -1, -1):
		var old_pos := _exhaust_pos[i]
		var velocity := _exhaust_vel[i]
		var particle_type := _exhaust_type[i] - fade
		var next := old_pos + velocity * delta
		# Truncation toward zero, as the binary's __ftol feeds the map lookup.
		var cell := Vector2i(int(next.x), int(next.y))

		if particle_type <= 0:
			particle_type = 0
			if (randi() % 256) < 5:
				particle_type = PARTICLE_MAX_TYPE
			else:
				_remove_exhaust(i)
				continue

		var code := LevelMapService.CODE_EMPTY
		if level_map != null:
			# Boundary test on the float position (fVar1/fVar2 vs 0/W/H).
			if next.x < 0.0 or next.y < 0.0 \
					or next.x >= float(level_map.width) \
					or next.y >= float(level_map.height):
				_remove_exhaust(i)
				continue
			code = level_map.code_at(cell.x, cell.y)

		if code == LevelMapService.CODE_WATER:
			# FUN_00409820(x, y, 2, 0x13): the puff turns into two droplets.
			_emit_water_particles(next, 2)
			_remove_exhaust(i)
			continue

		if LevelMapService.is_platform_code(code):
			if particle_type > PARTICLE_MAX_TYPE:
				_remove_exhaust(i)
				continue
			velocity.y = velocity.y * -0.25
			_exhaust_pos[i] = old_pos
			_exhaust_vel[i] = velocity
			_exhaust_type[i] = particle_type + 0x40
			_exhaust_spent[i] = 0xff
			if absf(velocity.y) < 0.1 * UNIT_TO_PX_PER_SECOND:
				_remove_exhaust(i)
			continue

		if code == LevelMapService.CODE_SOLID or code == LevelMapService.CODE_REACTIVE:
			if particle_type > PARTICLE_MAX_TYPE:
				_remove_exhaust(i)
				continue
			_exhaust_pos[i] = old_pos
			_exhaust_vel[i] = Vector2.ZERO
			_exhaust_type[i] = particle_type + 0x40
			continue

		# FUN_00406400: the map cell under the puff is a ship marker (>= 0xf0)
		# when it falls inside another silhouette. The puff then adds its
		# velocity / 30 to that ship and dies. Markers are only stamped on empty
		# cells, so the check belongs after the terrain branches.
		if code == LevelMapService.CODE_EMPTY:
			var ship := ship_at_cell(cell)
			if ship != null:
				if not visual_only and _exhaust_spent[i] == 0:
					ship.state.velocity += velocity / EXHAUST_SHIP_PUSH_DIVISOR
				_remove_exhaust(i)
				continue

		_exhaust_pos[i] = next
		_exhaust_type[i] = particle_type

## The marker of an alive ship covers exactly the opaque pixels of its current
## sprite frame (FUN_0040b820 stamps them as 0xf0/0xf1).
func ship_at_cell(cell: Vector2i) -> ShipController:
	for node in get_tree().get_nodes_in_group(ships_group):
		var ship := node as ShipController
		if ship == null or ship.view == null or not ship.state.is_alive:
			continue
		var origin := Vector2i(floori(ship.position.x), floori(ship.position.y))
		# Opaque pixels live in the 24x24 centred frame: cheap box reject first.
		if cell.x < origin.x - 12 or cell.x > origin.x + 11 \
				or cell.y < origin.y - 12 or cell.y > origin.y + 11:
			continue
		for offset in ship.view.get_collision_offsets():
			if origin + Vector2i(offset) == cell:
				return ship
	return null

## FUN_004060a0. Water particles keep 99 % of their velocity per frame and rise
## with 0.008 units/tick per frame. Droplets pop into two blue pixels when they
## leave water. Positions stay float; only the map lookup truncates them.
func _update_bubbles(delta: float) -> void:
	if _bubble_pos.is_empty():
		return
	var damping := pow(WATER_DAMPING_PER_FRAME, delta * 60.0)
	var gravity := WATER_GRAVITY * delta
	for i in range(_bubble_pos.size() - 1, -1, -1):
		var old_pos := _bubble_pos[i]
		var velocity := _bubble_vel[i]
		var next := old_pos + velocity * delta

		if level_map != null and (next.x < 0.0 or next.y < 0.0 \
				or next.x >= float(level_map.width) or next.y >= float(level_map.height)):
			_remove_bubble(i)
			continue

		velocity *= damping
		# FUN_004060a0: buoyancy, ±1 px x jitter, ±0.0005 units y jitter.
		velocity.y -= gravity
		next.x += float(randi() % 2 - randi() % 2)
		velocity.y += float(randi() % 16 - randi() % 16) \
				* SPLASH_JITTER_SCALE * UNIT_TO_PX_PER_SECOND * (delta * 60.0)

		if level_map != null:
			var code := level_map.code_at(int(next.x), int(next.y))
			if code != LevelMapService.CODE_WATER:
				# FUN_00409820(x, y, 2, 0x12): bubble pop.
				if not visual_only:
					_emit_pops(next, 2)
				_remove_bubble(i)
				continue

		_bubble_pos[i] = next
		_bubble_vel[i] = velocity

## FUN_00405010. Bird/effect pool: positions stay fractional, drag and gravity
## differ per type, and the map cell under the particle decides its fate.
func _update_birds(delta: float) -> void:
	if _bird_pos.is_empty():
		return
	var damping := pow(WATER_DAMPING_PER_FRAME, delta * 60.0)
	var gravity := WATER_GRAVITY * delta
	var dust_fade := int(-DUST_FADE_PER_SECOND * delta)
	for i in range(_bird_pos.size() - 1, -1, -1):
		# FUN_00405010 saves the pre-move position at the top of the loop
		# ([esp+0x14] x, [esp+0x10] y) and uses it for dust, droplets and the
		# split shapes.
		var old_pos := _bird_pos[i]
		var velocity := _bird_vel[i]
		var next := old_pos + velocity * delta
		var bird_type := _bird_type[i]

		match bird_type:
			BIRD_POP:
				velocity *= damping
				velocity.y += gravity
				next.x += float(randi() % 16 - randi() % 16) * POP_X_JITTER
			BIRD_DUST:
				velocity *= damping
				velocity.y += gravity
				_bird_counter[i] += dust_fade
				if _bird_counter[i] < 0:
					_remove_bird(i)
					continue
			BIRD_SHAPE:
				velocity.y += 2.0 * gravity

		if level_map != null and (next.x < 0.0 or next.y < 0.0 \
				or next.x >= float(level_map.width) or next.y >= float(level_map.height)):
			_remove_bird(i)
			continue

		var code := LevelMapService.CODE_EMPTY
		if level_map != null:
			code = level_map.code_at(int(next.x), int(next.y))

		match bird_type:
			BIRD_POP:
				# Dies on the first non-empty cell below the ship markers.
				if code != LevelMapService.CODE_EMPTY and code < 0xf0:
					_remove_bird(i)
					continue
			BIRD_DUST:
				if code > 0x7f:
					_remove_bird(i)
					continue
				if code == LevelMapService.CODE_WATER:
					# FUN_00409820(*x, y, 1, 0x13): one droplet, then dies.
					if not visual_only:
						_emit_water_particles(next, 1)
					_remove_bird(i)
					continue
			BIRD_SHAPE:
				# 0x40548b: code is first compared with 0xf0. Terrain is
				# 0x80..0xef, ship markers are 0xf0/0xf1 (not stored in the
				# port's map, so they are looked up via the silhouettes), and
				# everything below 0x80 (air 0x00, water 0x01, foreground
				# 0x40, waterfall 0x41) takes the sparkle roll at 0x4056bb.
				if code > 0x7f:
					# 0x405562: terrain contact. 50 type-0x14 dust puffs at the
					# pre-move position, then the shape dies. Shape id 7 (the
					# 4x4 block, possible since rand(7) is rng & 7 = 0..7) also
					# plays shipHit2 (0x4687fc, volume 0x5d) and splits into 4
					# new shapes. On the guest replica the contact effects and
					# the split arrive as host events: the shape just dies.
					if visual_only:
						_remove_bird(i)
						continue
					if net_capture:
						_captured.append({"kind": "dust", "pos": old_pos,
								"count": SHAPE_TERRAIN_DUST, "owner": 0})
					_emit_dust(old_pos, SHAPE_TERRAIN_DUST)
					if _bird_counter[i] == SHAPE_SPLIT_ID:
						EventBus.play_sfx_requested.emit("shipHit2", old_pos)
						_spawn_shape_split(old_pos, velocity, _bird_owner[i])
					_remove_bird(i)
					continue
				var ship := ship_at_cell(Vector2i(int(next.x), int(next.y)))
				if ship != null:
					if visual_only:
						_remove_bird(i)
						continue
					# 0x40548b: marker (0xf0/0xf1) ship hit.
					# 1. shipHit2 (0x4687fc, volume 100)
					# 2. shield = max(0, shield - ftol(mult * 2000))
					# 3. ship velocity += shape velocity * 0.25
					# 4. 150 dust puffs at the pre-move position
					# 5. 5 water droplets there when the pre-move cell is
					#    exactly 0x01 (waterfall 0x41 does not count)
					# 6. the shape dies.
					EventBus.play_sfx_requested.emit("shipHit2", old_pos)
					ship.apply_damage(
						SHAPE_SHIP_DAMAGE, velocity * SHAPE_SHIP_PUSH_FRACTION, 0
					)
					if net_capture:
						_captured.append({"kind": "dust", "pos": old_pos,
								"count": SHAPE_SHIP_DUST, "owner": 0})
					_emit_dust(old_pos, SHAPE_SHIP_DUST)
					if level_map != null \
							and level_map.code_at(
								int(old_pos.x), int(old_pos.y)
							) == LevelMapService.CODE_WATER:
						_emit_water_particles(old_pos, SHAPE_SHIP_DROPLETS)
					_remove_bird(i)
					continue
				# 0x4056bb: a rand(3) == 0 roll (one chance in four; rand(3)
				# is rng & 3) emits one type-0xff exhaust sparkle at the new
				# position.
				if not visual_only and randi() % SHAPE_SPARKLE_MODULUS == 0:
					_emit_sparkle(next)

		_bird_pos[i] = next
		_bird_vel[i] = velocity

## FUN_00405010 0x40558d: the 4 shapes spawned by a shape-7 terrain contact.
## The original pushes 0x453d38 (x) and 0x453d3c (y) both from [esp+0x14],
## which holds the old x: the new shapes are born at (old_x, old_x), not
## (old_x, old_y). Each gets velocity * -0.25 plus a (rand(255) - rand(255)) *
## 0.005 units/tick jitter per axis, shape id 0..6 (FUN_0040b580(6): rng & 7
## redrawn while > 6), type 0x15 and the parent's owner. The pool cap stays
## 0x5dc (1500) and is re-checked before each of the four spawns.
func _spawn_shape_split(old_pos: Vector2, parent_velocity: Vector2,
		owner_id: int) -> void:
	for _i in range(SHAPE_SPLIT_COUNT):
		if _bird_pos.size() >= MAX_BIRDS:
			continue
		var jitter_x := float(randi() % 256 - randi() % 256) \
				* SHAPE_SPLIT_JITTER_SCALE * UNIT_TO_PX_PER_SECOND
		var jitter_y := float(randi() % 256 - randi() % 256) \
				* SHAPE_SPLIT_JITTER_SCALE * UNIT_TO_PX_PER_SECOND
		var shape := randi() & 7
		while shape > SHAPE_SPLIT_SHAPES:
			shape = randi() & 7
		_bird_pos.append(Vector2(old_pos.x, old_pos.x))
		_bird_vel.append(Vector2(
			parent_velocity.x * SHAPE_SPLIT_VELOCITY_FRACTION + jitter_x,
			parent_velocity.y * SHAPE_SPLIT_VELOCITY_FRACTION + jitter_y
		))
		_bird_counter.append(shape)
		_bird_type.append(BIRD_SHAPE)
		_bird_owner.append(owner_id)
		if net_capture:
			_captured.append({"kind": "shape", "pos": _bird_pos[_bird_pos.size() - 1],
					"vel": _bird_vel[_bird_vel.size() - 1], "counter": shape,
					"type": BIRD_SHAPE, "owner": owner_id})

func _remove_exhaust(index: int) -> void:
	_exhaust_pos.remove_at(index)
	_exhaust_vel.remove_at(index)
	_exhaust_type.remove_at(index)
	_exhaust_spent.remove_at(index)

func _remove_bird(index: int) -> void:
	_bird_pos.remove_at(index)
	_bird_vel.remove_at(index)
	_bird_counter.remove_at(index)
	_bird_type.remove_at(index)
	_bird_owner.remove_at(index)

func _remove_bubble(index: int) -> void:
	_bubble_pos.remove_at(index)
	_bubble_vel.remove_at(index)

func exhaust_count() -> int:
	return _exhaust_pos.size()

func bird_count() -> int:
	return _bird_pos.size()

func bubble_count() -> int:
	return _bubble_pos.size()

func exhaust_positions() -> PackedVector2Array:
	return _exhaust_pos

func exhaust_velocities() -> PackedVector2Array:
	return _exhaust_vel

func exhaust_types() -> PackedInt32Array:
	return _exhaust_type

func bird_positions() -> PackedVector2Array:
	return _bird_pos

func bird_velocities() -> PackedVector2Array:
	return _bird_vel

func bird_types() -> PackedInt32Array:
	return _bird_type

func bird_counters() -> PackedInt32Array:
	return _bird_counter

func bird_owners() -> PackedInt32Array:
	return _bird_owner

func bubble_positions() -> PackedVector2Array:
	return _bubble_pos

func bubble_velocities() -> PackedVector2Array:
	return _bubble_vel

## Host: every exhaust entry currently alive as [positions, velocities, types].
func exhaust_snapshot() -> Dictionary:
	return {"pos": _exhaust_pos.duplicate(), "vel": _exhaust_vel.duplicate(),
			"type": _exhaust_type.duplicate()}

## Host: alignment signature of the current bird pool (type, counter, owner,
## rounded position) used by MatchNetwork to find which entries an event just
## added, even when parts of the pool were already pruned by the 1500 cap.
func bird_signature(i: int) -> int:
	return hash([_bird_type[i], _bird_counter[i], _bird_owner[i],
			snappedf(_bird_pos[i].x, 0.125), snappedf(_bird_pos[i].y, 0.125)])

func bird_size() -> int:
	return _bird_pos.size()

func exhaust_size() -> int:
	return _exhaust_pos.size()

func bird_entry(i: int) -> Dictionary:
	return {"pos": _bird_pos[i], "vel": _bird_vel[i],
			"counter": _bird_counter[i], "type": _bird_type[i],
			"owner": _bird_owner[i]}

## Guest: removes the bird entries with the given signature (the ones an
## EVENT replaced on the host, e.g. a shape that hit terrain).
func remove_birds_where(types: PackedInt32Array, pos: PackedVector2Array) -> void:
	for k in range(types.size()):
		var best := -1
		var best_dist := 0.0625
		for i in range(_bird_pos.size()):
			if _bird_type[i] != types[k]:
				continue
			var dist := _bird_pos[i].distance_to(pos[k])
			if dist < best_dist:
				best_dist = dist
				best = i
		if best >= 0:
			_remove_bird(best)

func clear() -> void:
	_exhaust_pos.clear()
	_exhaust_vel.clear()
	_exhaust_type.clear()
	_exhaust_spent.clear()
	_captured.clear()
	_bird_pos.clear()
	_bird_vel.clear()
	_bird_counter.clear()
	_bird_type.clear()
	_bird_owner.clear()
	_bubble_pos.clear()
	_bubble_vel.clear()
	queue_redraw()
