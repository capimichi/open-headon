extends Node

## Headless regression for Phase 3.2 particles: the exhaust pool
## (FUN_00401000 emission, FUN_00406400 update), the bird/effect pool
## (FUN_00408f10/FUN_004095c0 emitters, FUN_00405010 update, FUN_004046e0
## drawing) and the water pool (FUN_004060a0).
##
## Expected values: puffs spawn 6..10 px behind the raw axis, fly backwards at
## 3 units/tick (216 px/s) +/- 10.2 degrees, start at type 0xc0+rand(63) and
## fade 12 type units per 60 Hz frame. Water cells turn puffs into bubbles at
## one tenth of the velocity. All pools cap at 1500. A puff over a ship
## silhouette pushes that ship by velocity / 30 (FUN_00406400). The death burst
## is 100 type-0x15 shapes in the bird pool, with ids rand(7), owner = player
## and counter/colour tables taken from the sprite palette.

var failures := 0
var arena: ArenaController
var pool: ParticlePool
var p1: ShipController

func _ready() -> void:
	await get_tree().process_frame
	await _run()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _frames(count: int) -> void:
	for _i in range(count):
		await get_tree().physics_frame

func _run() -> void:
	arena = load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	arena.current_level_id = 0
	arena.player_count = 2
	arena.layout = "vertical"
	# WAR: the GET star puff would add one exhaust puff every frame.
	arena.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(arena)
	await get_tree().process_frame
	await get_tree().physics_frame

	pool = arena.particle_pool
	p1 = arena.ships[0]
	_check(pool != null, "arena owns a particle pool")
	if pool == null:
		return
	var foreground := arena.world_root.get_node_or_null("Foreground") as Node2D
	_check(foreground != null and pool.z_index > foreground.z_index,
			"particles draw above the foreground (original post-composite pass)")
	pool.clear()

	print("AIR EXHAUST")
	pool.emit_thrust(Vector2(100, 100), Vector2.ZERO, 180.0)
	_check(pool.exhaust_count() >= 1, "thrust emits at least one puff")
	_check(pool.bubble_count() == 0, "air puffs do not create bubbles")
	var positions := pool.exhaust_positions()
	var velocities := pool.exhaust_velocities()
	var types := pool.exhaust_types()
	var offset_ok := true
	var speed_ok := true
	var direction_ok := true
	var type_ok := true
	for i in range(pool.exhaust_count()):
		var offset := positions[i] - Vector2(100, 100)
		if absf(offset.x) > 0.001 or offset.y < 6.0 or offset.y > 10.0:
			offset_ok = false
		if absf(velocities[i].length() - 216.0) > 0.01:
			speed_ok = false
		if velocities[i].y <= 0.0 \
				or absf(velocities[i].x) > 216.0 * sin(deg_to_rad(10.2)) + 0.01:
			direction_ok = false
		if types[i] < 0xc0 or types[i] > 0xff:
			type_ok = false
	_check(offset_ok, "puffs spawn 6-10 px behind the ship axis")
	_check(speed_ok, "puffs fly at 3 units/tick (216 px/s)")
	_check(direction_ok, "puffs fly backwards within +/-10.2 degrees")
	_check(type_ok, "puff type starts in 0xc0..0xff")

	print("FADE")
	# Emit in a 594-px-tall free corridor (x=300) so map collisions cannot
	# extend the puffs, then step 17 frames: every type <= 0xcb has reached
	# zero (12 units per frame), so the pool must have shrunk.
	pool.clear()
	for _i in range(20):
		pool.emit_thrust(Vector2(300, 50), Vector2.ZERO, 180.0)
	var initial_count := pool.exhaust_count()
	await _frames(17)
	_check(pool.exhaust_count() < initial_count, "puffs fade out over time")
	pool.clear()

	print("FLOAT POSITIONS")
	# FUN_00406400 keeps puff positions as floats (fstp [esi-0x10]/[esi-0xc]) and
	# truncates only for the map lookup. A small lateral velocity must keep
	# accumulating instead of being reset to an integer every frame.
	pool.clear()
	pool._exhaust_pos.append(Vector2(300.25, 50.5))
	pool._exhaust_vel.append(Vector2(5.0, 0.0))
	pool._exhaust_type.append(0xff)
	pool._exhaust_spent.append(0)
	await _frames(1)
	var moved := pool.exhaust_positions()[0]
	_check(absf(moved.x - 300.25 - 5.0 / 60.0) < 0.05
			and absf(moved.y - 50.5) < 0.001,
			"exhaust positions stay fractional (no per-frame truncation)")
	pool.clear()

	print("WATER BUBBLES")
	pool.emit_thrust(Vector2(948, 615), Vector2.ZERO, 180.0)
	_check(pool.exhaust_count() == 0, "water cells suppress exhaust puffs")
	_check(pool.bubble_count() >= 1, "water cells emit bubbles")
	var bubble_positions := pool.bubble_positions()
	var bubble_velocities := pool.bubble_velocities()
	var bubble_speed_ok := true
	var bubble_offset_ok := true
	for i in range(pool.bubble_count()):
		var offset := bubble_positions[i] - Vector2(948, 615)
		if absf(offset.x) > 0.001 or offset.y < 6.0 or offset.y > 10.0:
			bubble_offset_ok = false
		if absf(bubble_velocities[i].length() - 21.6) > 0.01:
			bubble_speed_ok = false
		if bubble_velocities[i].y <= 0.0:
			bubble_speed_ok = false
	_check(bubble_offset_ok, "bubbles spawn on the same behind-axis offsets")
	_check(bubble_speed_ok, "bubbles inherit 1/10 of the exhaust velocity")
	_check(ParticlePool.BUBBLE_COLOR == Color8(0xff, 0xff, 0xff),
			"water droplets are the original's white 0xE0 pixels")

	print("SPLASH")
	pool.clear()
	pool.emit_splash(Vector2(948, 615), 5)
	_check(pool.bubble_count() == 5, "splash emits droplets into the water pool")
	var splash_velocities := pool.bubble_velocities()
	var splash_ok := true
	var max_splash := 255.0 / 1024.0 * 72.0 * sqrt(2.0) + 0.01
	for i in range(pool.bubble_count()):
		if splash_velocities[i].length() > max_splash:
			splash_ok = false
	_check(splash_ok, "splash droplets stay within +/-1/4 unit/tick")
	pool.clear()
	# In air a droplet leaves the water immediately: two blue pop pixels survive.
	pool.emit_splash(Vector2(100, 100), 3)
	await _frames(1)
	_check(pool.bubble_count() == 0,
			"droplets outside water are consumed")
	_check(pool.bird_count() == 6,
			"each droplet dissolves into two type-0x12 bird pops")
	var pop_types := pool.bird_types()
	var pops_ok := true
	for i in range(pool.bird_count()):
		if pop_types[i] != ParticlePool.BIRD_POP:
			pops_ok = false
	_check(pops_ok, "bubble pops use bird type 0x12 (blue 0xD0 pixel)")
	_check(ParticlePool.POP_COLOR == Color8(0x00, 0x00, 0xff),
			"pop pixel colour is palette entry 0xD0")
	pool.clear()

	print("EXHAUST RAMP")
	_check(ParticlePool.PARTICLE_RAMP.size() == 32,
			"exhaust colour ramp has the original 32 palette entries")
	var ramp_ok := ParticlePool.PARTICLE_RAMP[0] == Color8(0x6d, 0x00, 0x00) \
			and ParticlePool.PARTICLE_RAMP[15] == Color8(0xff, 0xff, 0x00) \
			and ParticlePool.PARTICLE_RAMP[16] == Color8(0x37, 0x37, 0x37) \
			and ParticlePool.PARTICLE_RAMP[31] == Color8(0xff, 0xff, 0xff)
	_check(ramp_ok,
			"ramp index 0..15 is dark red..yellow, 16..31 dark grey..white")

	print("DEATH BURST")
	pool.clear()
	pool.emit_death_burst(Vector2(100, 100), Vector2.ZERO, 2)
	_check(pool.exhaust_count() == 0,
			"death burst lives in the bird pool, not the exhaust pool")
	_check(pool.bird_count() == ParticlePool.DEATH_BURST_COUNT,
			"death burst emits 100 particles")
	var burst_velocities := pool.bird_velocities()
	var burst_types := pool.bird_types()
	var burst_counters := pool.bird_counters()
	var burst_owners := pool.bird_owners()
	var burst_ok := true
	var min_speed := 50.0 * PI / 180.0 * 72.0
	var max_speed := 305.0 * PI / 180.0 * 72.0
	for i in range(pool.bird_count()):
		var speed := burst_velocities[i].length()
		if speed < min_speed - 0.01 or speed > max_speed + 0.01:
			burst_ok = false
		if burst_types[i] != ParticlePool.DEATH_BURST_TYPE:
			burst_ok = false
		if burst_counters[i] < 0 or burst_counters[i] > 7:
			burst_ok = false
		if burst_owners[i] != 2:
			burst_ok = false
	_check(burst_ok,
			"death burst is radial, type 0x15, shapes 0..7 (rand(7) = rng & 7), owner = player")
	_check(ParticlePool.PLUS_ARM_COLOR == Color8(0xff, 0xff, 0x00)
			and ParticlePool.PLUS_CORE_COLOR == Color8(0xff, 0x00, 0x00),
			"hit puffs use yellow arms and a red core (0xF0/0xCB)")

	print("DUST")
	pool.clear()
	pool._emit_dust(Vector2(300, 50), 4)
	_check(pool.bird_count() == 4, "death-burst contact emits dust particles")
	var dust_types := pool.bird_types()
	_check(dust_types.size() == 4 and dust_types[0] == ParticlePool.BIRD_DUST,
			"dust uses bird type 0x14")
	for i in range(pool.bird_count()):
		pool._bird_counter[i] = 100
	await _frames(1)
	var dust_counters := pool.bird_counters()
	var dust_fade_ok := pool.bird_count() > 0
	for i in range(dust_counters.size()):
		if dust_counters[i] != 81:
			dust_fade_ok = false
	_check(dust_fade_ok,
			"dust counts down ftol(dt * -16) = 19 per 60 Hz frame")
	pool.clear()

	print("SHRAPNEL")
	pool.clear()
	pool.emit_shrapnel(Vector2(200, 200), 350)
	_check(pool.exhaust_count() == 350, "shockwave spawns 350 shrapnel puffs")
	var shard_velocities := pool.exhaust_velocities()
	var shard_types := pool.exhaust_types()
	var shard_ok := true
	for i in range(pool.exhaust_count()):
		var speed := shard_velocities[i].length()
		if speed < 386.0 - 0.5 or speed > 450.0 + 0.5:
			shard_ok = false
		if shard_types[i] != 0xff:
			shard_ok = false
	_check(shard_ok, "shrapnel flies at 386-450 px/s, type 0xff")

	print("FRAG BURST")
	pool.clear()
	pool.emit_frag_burst(Vector2(200, 200), Vector2(10, 0))
	_check(pool.exhaust_count() == 250, "fragmentation emits 250 puffs")
	var frag_velocities := pool.exhaust_velocities()
	var frag_types := pool.exhaust_types()
	var frag_ok := true
	var frag_max_speed := 2047.0 * 0.05 * PI / 180.0 * 72.0
	for i in range(pool.exhaust_count()):
		if (frag_velocities[i] - Vector2(10, 0)).length() > frag_max_speed + 0.5:
			frag_ok = false
		if frag_types[i] < 0 or frag_types[i] > 511:
			frag_ok = false
	_check(frag_ok, "fragmentation puffs inherit 10 % velocity, type 0..511")

	print("BOOST")
	pool.clear()
	pool.emit_boost(Vector2(100, 100), Vector2.ZERO, 180.0)
	_check(pool.exhaust_count() == 100, "boost emits 100 puffs")
	var boost_positions := pool.exhaust_positions()
	var boost_velocities := pool.exhaust_velocities()
	var boost_types := pool.exhaust_types()
	var boost_ok := true
	for i in range(pool.exhaust_count()):
		var offset := boost_positions[i] - Vector2(100, 100)
		if absf(offset.x) > 0.001 or offset.y < 6.0 or offset.y > 31.0:
			boost_ok = false
		if absf(boost_velocities[i].length() - 360.0) > 0.01 \
				or boost_velocities[i].y <= 0.0:
			boost_ok = false
		if boost_types[i] != 0xff:
			boost_ok = false
	_check(boost_ok, "boost puffs sit 6-31 px behind at 5 units/tick, type 0xff")

	print("CAP")
	pool.clear()
	for _i in range(500):
		pool.emit_thrust(Vector2(100, 100), Vector2.ZERO, 180.0)
	_check(pool.exhaust_count() == ParticlePool.MAX_PARTICLES,
			"exhaust pool caps at 1500 entries")

	print("THRUSTER PUSH")
	# FUN_00406400: a puff that lands on a ship marker transfers velocity / 30
	# to that ship and dies; a puff that already bounced off a platform carries
	# the 0xff flag and cannot push.
	pool.clear()
	var spot: Variant = arena.level_map.find_free_spot(80, 80)
	_check(spot != null, "free spot for the thruster test")
	if spot != null:
		p1.state.is_docked = false
		p1.position = spot
		p1.state.velocity = Vector2.ZERO
		p1.state.angle_degrees = 180.0
		p1.view.update_orientation(p1.state.angle_step_index)
		var p2: ShipController = arena.ships[1]
		p2.state.is_docked = false
		p2.position = spot + Vector2(0, 18)
		p2.state.velocity = Vector2.ZERO
		p2.state.angle_degrees = 180.0
		p2.view.update_orientation(p2.state.angle_step_index)

		pool.emit_thrust(spot, Vector2.ZERO, 180.0)
		var emitted := pool.exhaust_count()
		await _frames(1)
		_check(p2.state.velocity.y > 5.0,
				"puffs in the exhaust flow push the other ship (+y)")
		_check(pool.exhaust_count() < emitted, "puffs that hit a ship are consumed")
		# Puffs that miss the narrow silhouette tip can hit on the next frame;
		# clear them so they cannot pollute the spent-puff check below.
		pool.clear()

		var spent_before := p2.state.velocity.y
		pool._exhaust_pos.append(p2.position + Vector2(0, -2))
		pool._exhaust_vel.append(Vector2(0, 60))
		pool._exhaust_type.append(0xc0)
		pool._exhaust_spent.append(0xff)
		await _frames(1)
		_check(absf(p2.state.velocity.y - spent_before) < 1.0,
				"a puff spent on a platform does not push")

		var push_before := p2.state.velocity.y
		pool._exhaust_pos.append(p2.position + Vector2(0, -2))
		pool._exhaust_vel.append(Vector2(0, 60))
		pool._exhaust_type.append(0xc0)
		pool._exhaust_spent.append(0)
		await _frames(1)
		_check(p2.state.velocity.y - push_before >= 1.5,
				"a fresh puff adds velocity / 30 (60 px/s -> 2 px/s)")
		pool.clear()

	print("SHIP INTEGRATION")
	pool.clear()
	p1.state.is_docked = false
	p1.position = Vector2(100, 100)
	p1.state.velocity = Vector2.ZERO
	p1.state.angle_degrees = 180.0
	p1.state.fuel = ShipState.MAX_RESOURCE_VALUE
	Input.action_press("p1_thrust")
	await _frames(2)
	Input.action_release("p1_thrust")
	_check(pool.exhaust_count() > 0, "ShipController feeds the pool while thrusting")

	await _run_shape_tests()

	pool.clear()
	arena.queue_free()
	await get_tree().process_frame

func _make_map(w: int, h: int) -> LevelMapService:
	var map := LevelMapService.new()
	map.width = w
	map.height = h
	map.codes = PackedByteArray()
	map.codes.resize(w * h)
	return map

func _set_cell(map: LevelMapService, x: int, y: int, code: int) -> void:
	map.codes[y * map.width + x] = code

func _append_bird(pos: Vector2, vel: Vector2, counter: int, type: int,
		owner_id: int = 0) -> void:
	pool._bird_pos.append(pos)
	pool._bird_vel.append(vel)
	pool._bird_counter.append(counter)
	pool._bird_type.append(type)
	pool._bird_owner.append(owner_id)

func _count_type(type: int) -> int:
	var total := 0
	for entry in pool._bird_type:
		if entry == type:
			total += 1
	return total

func _run_shape_tests() -> void:
	print("SHAPE 0x15")
	var p2: ShipController = arena.ships[1]
	# Freeze the ships: these tests drive the pool by hand with a synthetic map.
	p1.set_physics_process(false)
	p2.set_physics_process(false)
	p1.state.is_alive = true
	p1.state.is_docked = false
	p1.out_of_control = 0.0
	p1.state.shield = ShipState.MAX_RESOURCE_VALUE
	p1.state.velocity = Vector2.ZERO
	p1.state.score = 0
	p1.position = Vector2(100, 100)
	p1.state.position = p1.position
	p2.state.score = 0
	p2.position = Vector2(560, 380)
	p2.state.position = p2.position
	var offsets := p1.view.get_collision_offsets()
	_check(offsets.size() > 0, "p1 silhouette has opaque pixels")
	if offsets.size() == 0:
		return
	var origin := Vector2i(floori(p1.position.x), floori(p1.position.y))
	var target := origin + Vector2i(offsets[offsets.size() / 2])
	var map := _make_map(640, 480)
	pool.level_map = map
	var sfx: Array = []
	EventBus.play_sfx_requested.connect(func(name: String, _position: Vector2):
		sfx.append(name))

	# Ship hit: 0x40548b. Velocity (60, 0) moves exactly 1 px in one 60 Hz
	# frame; old_pos is chosen so that next lands on the silhouette pixel.
	print("SHAPE HIT SHIP")
	pool.clear()
	sfx.clear()
	var hit_vel := Vector2(60, 0)
	var hit_old := Vector2(float(target.x) - 0.5, float(target.y) + 0.5)
	# Pre-move cell is water (0x01): five droplets shed there.
	_set_cell(map, target.x - 1, target.y, LevelMapService.CODE_WATER)
	_append_bird(hit_old, hit_vel, 3, ParticlePool.BIRD_SHAPE, 1)
	await _frames(1)
	_check(p1.state.shield == ShipState.MAX_RESOURCE_VALUE - 2000,
			"a shape on a ship costs 2000 shield (shield %d)" % p1.state.shield)
	_check(is_equal_approx(p1.state.velocity.x, 60.0 * 0.25)
			and absf(p1.state.velocity.y - 1.152 * 0.25) < 0.01,
			"a shape pushes the ship by 25 %% of its velocity (%s)"
			% str(p1.state.velocity))
	_check(sfx.has("shipHit2"), "shape on a ship plays shipHit2")
	_check(pool.bird_count() == 150 and _count_type(ParticlePool.BIRD_DUST) == 150,
			"shape on a ship emits 150 dust puffs and dies")
	var dust_ok := true
	for entry in pool._bird_pos:
		if entry != hit_old:
			dust_ok = false
	_check(dust_ok, "dust spawns at the pre-move float position")
	_check(pool.bubble_count() == 5,
			"shape hitting a ship over water sheds 5 droplets")
	var bubbles_ok := pool.bubble_count() == 5
	for entry in pool._bubble_pos:
		if entry != hit_old:
			bubbles_ok = false
	_check(bubbles_ok, "droplets burst at the pre-move position")

	# Same hit with dry water cell and shape id 7: ship hits never split.
	print("SHAPE HIT SHIP (DRY, SHAPE 7)")
	pool.clear()
	sfx.clear()
	_set_cell(map, target.x - 1, target.y, LevelMapService.CODE_EMPTY)
	p1.state.shield = ShipState.MAX_RESOURCE_VALUE
	p1.state.velocity = Vector2.ZERO
	_append_bird(hit_old, hit_vel, ParticlePool.SHAPE_SPLIT_ID,
			ParticlePool.BIRD_SHAPE, 1)
	await _frames(1)
	_check(p1.state.shield == ShipState.MAX_RESOURCE_VALUE - 2000,
			"second ship hit costs another 2000")
	_check(pool.bird_count() == 150 and _count_type(ParticlePool.BIRD_SHAPE) == 0,
			"shape 7 hitting a ship dies without splitting")
	_check(pool.bubble_count() == 0, "no droplets when the pre-move cell is not water")

	# WAR balance: the leader takes 2000 * 1.15 = 2299 (f32 multiplier).
	print("SHAPE HIT SHIP (WAR LEADER)")
	pool.clear()
	p1.state.shield = ShipState.MAX_RESOURCE_VALUE
	p1.state.velocity = Vector2.ZERO
	p1.state.score = 10
	p2.state.score = 0
	var get_rules := p1.match_rules
	var war_rules := MatchRulesService.new(MatchRulesService.Mode.WAR, 2)
	p1.match_rules = war_rules
	p2.match_rules = war_rules
	_append_bird(hit_old, hit_vel, 0, ParticlePool.BIRD_SHAPE, 1)
	await _frames(1)
	_check(p1.state.shield == ShipState.MAX_RESOURCE_VALUE - 2299,
			"leading player's shape hit costs 2299 (shield %d)" % p1.state.shield)
	p1.match_rules = get_rules
	p2.match_rules = get_rules
	p1.state.score = 0

	# Terrain hit: 0x405562. velocity (60, 120) -> next = old + (1, 2).
	print("SHAPE HIT TERRAIN")
	pool.clear()
	sfx.clear()
	var terrain_cell := Vector2i(300, 200)
	_set_cell(map, terrain_cell.x, terrain_cell.y, LevelMapService.CODE_SOLID)
	var t_vel := Vector2(60, 120)
	var t_old := Vector2(float(terrain_cell.x) - 0.5, float(terrain_cell.y) - 1.5)
	_append_bird(t_old, t_vel, ParticlePool.SHAPE_SPLIT_ID,
			ParticlePool.BIRD_SHAPE, 2)
	await _frames(1)
	_check(pool.bird_count() == 54, "shape 7 on terrain: 50 dust + 4 split shapes (%d)"
			% pool.bird_count())
	_check(_count_type(ParticlePool.BIRD_DUST) == 50
			and _count_type(ParticlePool.BIRD_SHAPE) == 4,
			"terrain hit emits 50 dust and 4 new shapes")
	_check(sfx.has("shipHit2"), "shape 7 on terrain plays shipHit2")
	var split_pos_ok := true
	var split_counter_ok := true
	var split_owner_ok := true
	var split_vel_ok := true
	var split_vel_base := Vector2(60.0 * -0.25, (120.0 + 1.152) * -0.25)
	var split_jitter_max := 255.0 * 0.005 * 72.0 + 0.01
	var found_shapes := 0
	for i in range(pool.bird_count()):
		if pool._bird_type[i] != ParticlePool.BIRD_SHAPE:
			continue
		found_shapes += 1
		if pool._bird_pos[i] != Vector2(t_old.x, t_old.x):
			split_pos_ok = false
		if pool._bird_counter[i] < 0 or pool._bird_counter[i] > 6:
			split_counter_ok = false
		if pool._bird_owner[i] != 2:
			split_owner_ok = false
		var dv := pool._bird_vel[i] - split_vel_base
		if absf(dv.x) > split_jitter_max or absf(dv.y) > split_jitter_max:
			split_vel_ok = false
	_check(found_shapes == 4, "four split shapes appended")
	_check(split_pos_ok, "split shapes spawn at the original's (old_x, old_x) bug")
	_check(split_counter_ok, "split shape ids are rejection-sampled 0..6")
	_check(split_owner_ok, "split shapes inherit the parent owner")
	_check(split_vel_ok, "split velocity is -25 % of parent +/- 0.005 units/tick")
	var dust_at_old := true
	for i in range(pool.bird_count()):
		if pool._bird_type[i] == ParticlePool.BIRD_DUST \
				and pool._bird_pos[i] != t_old:
			dust_at_old = false
	_check(dust_at_old, "terrain dust spawns at the pre-move float position")

	# Non-7 shape on terrain: dust only, no sound, no split.
	print("SHAPE HIT TERRAIN (NON-7)")
	pool.clear()
	sfx.clear()
	_append_bird(t_old, t_vel, 3, ParticlePool.BIRD_SHAPE, 2)
	await _frames(1)
	_check(pool.bird_count() == 50 and _count_type(ParticlePool.BIRD_DUST) == 50,
			"non-7 shape on terrain emits only 50 dust")
	_check(not sfx.has("shipHit2"), "non-7 shape on terrain is silent")

	# Sparkle: rand(3) is rng & 3, so one in four frames in open air/water.
	print("SHAPE SPARKLE")
	_set_cell(map, 300, 50, LevelMapService.CODE_EMPTY)
	var sparkle_pos := Vector2(300.5, 50.5)
	var sparkle_max := 255.0 / 1024.0 * 72.0 + 0.01
	var sparkles := 0
	var sparkle_type_ok := true
	var sparkle_vel_ok := true
	var sparkle_pos_ok := true
	var trials := 400
	seed(424242)
	for _t in range(trials):
		pool.clear()
		_append_bird(sparkle_pos, Vector2.ZERO, 0, ParticlePool.BIRD_SHAPE, 1)
		await _frames(1)
		if pool.exhaust_count() == 0:
			continue
		sparkles += 1
		if pool.exhaust_count() != 1:
			sparkle_type_ok = false
			continue
		if pool._exhaust_type[0] != ParticlePool.PARTICLE_MAX_TYPE:
			sparkle_type_ok = false
		if absf(pool._exhaust_vel[0].x) > sparkle_max \
				or absf(pool._exhaust_vel[0].y) > sparkle_max:
			sparkle_vel_ok = false
		# Zero-velocity shape: post-move position = sparkle_pos (the gravity
		# term is applied after the move and only changes the next frame).
		if not pool._exhaust_pos[0].is_equal_approx(sparkle_pos):
			sparkle_pos_ok = false
	_check(sparkles >= 75 and sparkles <= 125,
			"sparkle fires about 1 frame in 4 (%d / %d)" % [sparkles, trials])
	_check(sparkle_type_ok and sparkle_vel_ok and sparkle_pos_ok,
			"sparkles are type 0xff at the new position, +/- 255/1024 units/tick")
	pool.clear()

	# Dust spot search (FUN_00408f10): only code 0x80 is rejected, at most 14
	# retries, emitted at position + integer offset.
	print("DUST SPOT")
	pool.clear()
	for yy in range(0, 480):
		for xx in range(0, 640):
			map.codes[yy * 640 + xx] = 0
	_set_cell(map, 50, 50, LevelMapService.CODE_REACTIVE)
	var reactive_spot: Variant = pool._spot_search(Vector2(50.25, 50.75))
	_check(reactive_spot == Vector2(50.25, 50.75),
			"only 0x80 is rejected: reactive cell keeps the exact float position")
	_set_cell(map, 50, 50, LevelMapService.CODE_SOLID)
	_set_cell(map, 49, 49, LevelMapService.CODE_PLATFORM_A)
	var platform_spot: Variant = pool._spot_search(Vector2(50.25, 50.75))
	var platform_ok: bool = platform_spot != null \
			and absf(platform_spot.x - 50.25) == 1.0 \
			and absf(platform_spot.y - 50.75) == 1.0
	_check(platform_ok, "retry offset (±1, ±1) is added to the float position, not a cell corner")
	_check(platform_spot == Vector2(49.25, 49.75),
			"retry keeps the fractional part and shifts by (-1, -1)")
	# rand(2) is rng & 2: a retry offset is never 0, so only the four diagonal
	# neighbours are ever tested. Solid 3x3 block: every retry fails -> null.
	for yy in range(48, 53):
		for xx in range(48, 53):
			_set_cell(map, xx, yy, LevelMapService.CODE_SOLID)
	var none_spot: Variant = pool._spot_search(Vector2(50.25, 50.75))
	_check(none_spot == null, "a 3x3 block of 0x80 fails after 15 tries (no emission)")
	# Only the diagonal (49, 49) is free: every non-null result must be
	# at_position + (-1, -1); 14 retries can also legitimately run out.
	_set_cell(map, 49, 49, LevelMapService.CODE_EMPTY)
	var saw_single := false
	var single_ok := true
	for _t in range(40):
		var single_spot: Variant = pool._spot_search(Vector2(50.25, 50.75))
		if single_spot == null:
			continue
		saw_single = true
		if single_spot != Vector2(49.25, 49.75):
			single_ok = false
	_check(saw_single and single_ok,
			"search only lands on diagonal neighbours, with the float offset")

	# Death burst cap: 0x6a4 (1700), while other emitters stay at 0x5dc (1500).
	print("BIRD POOL CAPS")
	pool.level_map = arena.level_map
	pool.clear()
	for _i in range(1450):
		_append_bird(Vector2(300, 50), Vector2.ZERO, 0, ParticlePool.BIRD_DUST, 0)
	pool.emit_death_burst(Vector2(100, 100), Vector2.ZERO, 1)
	_check(pool.bird_count() == 1550,
			"death burst goes past 1500 up to its own 1700 cap (%d)" % pool.bird_count())
	pool.emit_death_burst(Vector2(100, 100), Vector2.ZERO, 1)
	_check(pool.bird_count() == 1650, "a second death burst reaches 1650 (%d)"
			% pool.bird_count())
	pool.emit_death_burst(Vector2(100, 100), Vector2.ZERO, 1)
	_check(pool.bird_count() == ParticlePool.DEATH_BURST_CAP
			and ParticlePool.DEATH_BURST_CAP == 1700,
			"death burst fills up to 1700 entries (%d)" % pool.bird_count())
	pool.emit_death_burst(Vector2(100, 100), Vector2.ZERO, 1)
	_check(pool.bird_count() == 1700, "a full 1700 pool drops further bursts")
	pool.clear()
	for _i in range(1490):
		_append_bird(Vector2(300, 50), Vector2.ZERO, 0, ParticlePool.BIRD_DUST, 0)
	pool._emit_dust(Vector2(300, 50), 50)
	_check(pool.bird_count() == ParticlePool.MAX_BIRDS,
			"dust still caps at 1500 (%d)" % pool.bird_count())
	pool.clear()
