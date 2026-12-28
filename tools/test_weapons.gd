extends Node

## Headless regression for Phase 3.1 weapons: Gun 1-4 patterns, costs and
## cooldowns, special projectiles, boost, and docked weapon selection.
## Expected values are decoded from FUN_00401000 / FUN_00405010 in the 1.1a
## binary (4 units/tick = 288 px/s, muzzle offsets 15/7/12/7 px, Gun 3 wing
## bullets at +/-70 degrees and +/-3 degree aim, Gun 4 spread 0.025 deg).

var failures := 0
var arena: ArenaController
var p1: ShipController
var p2: ShipController
## Sound cues requested during a section (hit feedback is part of the weapon
## behaviour: FUN_00405ab0 plays shipHit1 on a ship marker).
var _sfx: Array[String] = []
## Dust requests seen during a section as [position, count], straight from the
## EventBus so the pre-move position is checked before the pool moves anything.
var _dust_events: Array = []
## Type-0x10 puff requests seen during a section as [position, count, owner].
var _puff_events: Array = []
## Shrapnel requests as [position, count], recorded straight from the EventBus.
var _shrapnel_events: Array = []
## Death-burst (shape) requests as [position, velocity, owner].
var _shape_events: Array = []
## Position of every sound cue requested, parallel to _sfx.
var _sfx_positions: Array[Vector2] = []
## NOTE point 3 regression: snapshots of the bird pool taken in the
## ship_destroyed handler (the death burst is emitted just before the signal).
var _death_watch := false
var _death_arena: ArenaController = null
var _death_records: Array = []

func _ready() -> void:
	await get_tree().process_frame
	EventBus.play_sfx_requested.connect(func(name: String, position: Vector2):
		_sfx.append(name)
		_sfx_positions.append(position))
	EventBus.dust_puffs_requested.connect(_on_dust_requested)
	EventBus.hit_puffs_requested.connect(_on_puffs_requested)
	EventBus.shrapnel_requested.connect(func(pos: Vector2, count: int, _base: Vector2):
		_shrapnel_events.append([pos, count]))
	EventBus.shape_burst_requested.connect(func(pos: Vector2, vel: Vector2, owner_id: int):
		_shape_events.append([pos, vel, owner_id]))
	EventBus.ship_destroyed.connect(_on_ship_destroyed)
	await _run()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _clear_sfx() -> void:
	_sfx.clear()
	_sfx_positions.clear()

func _on_dust_requested(pos: Vector2, count: int) -> void:
	_dust_events.append([pos, count])

func _on_puffs_requested(pos: Vector2, count: int, owner_id: int) -> void:
	_puff_events.append([pos, count, owner_id])

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _frames(count: int) -> void:
	for _i in range(count):
		await get_tree().physics_frame

## Docked ships recharge 14400 * step (240) shield per physics frame, so a
## fixed wait can mask the hit. Poll every frame instead: the drop is visible
## on the frame after the detonation, before recharge can undo it.
func _wait_damage(ship: ShipController, max_frames: int = 120) -> bool:
	for _i in range(max_frames):
		await get_tree().physics_frame
		if ship.state.shield < ShipState.MAX_RESOURCE_VALUE:
			return true
	return false

func _run() -> void:
	_check(ProjectileController.BULLET_COLOR == Color8(0xff, 0xff, 0xff),
		"ordinary bullets use the 0xe0 white pixel")
	_check(ProjectileController.SPECIAL_ARM_COLOR == Color8(0xff, 0xff, 0x00)
			and ProjectileController.SPECIAL_CORE_COLOR == Color8(0xff, 0x00, 0x00),
		"specials use the 0xf0/0xcb 3x3 plus")
	arena = load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	arena.current_level_id = 0
	arena.player_count = 2
	arena.layout = "vertical"
	# WAR: no GET star, so the per-frame star puff never pollutes the pool.
	arena.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(arena)
	await get_tree().process_frame
	await get_tree().physics_frame

	p1 = arena.ships[0]
	p2 = arena.ships[1]
	# Freeze both ships so only projectiles move.
	for ship in [p1, p2]:
		ship.state.is_docked = true
		ship.state.velocity = Vector2.ZERO
	p1.position = Vector2(100, 100)
	p1.state.angle_degrees = 180.0
	p2.position = Vector2(500, 100)

	# FUN_004046e0 type 9: special level 2 draws yellow arms around a red core,
	# every other level inverts the pair.
	var plus := load("res://src/combat/views/projectile.tscn").instantiate() as ProjectileController
	arena.world_root.add_child(plus)
	plus.setup(Vector2(100, 100), Vector2.ZERO, 1, 1200, arena.level_map)
	p1.state.selected_special = 1
	_check(plus.special_arm_color() == ProjectileController.SPECIAL_CORE_COLOR
			and plus.special_core_color() == ProjectileController.SPECIAL_ARM_COLOR,
			"non-level-2 specials invert the plus (red arms, yellow core)")
	p1.state.selected_special = 2
	_check(plus.special_arm_color() == ProjectileController.SPECIAL_ARM_COLOR
			and plus.special_core_color() == ProjectileController.SPECIAL_CORE_COLOR,
			"level-2 specials draw yellow arms and a red core")
	p1.state.selected_special = 1
	plus.free()

	print("GUN 1")
	var shots := _fire(p1, 1)
	_check(shots.size() == 1, "Gun 1 spawns one bullet")
	# FUN_00405ab0 blits a single pixel; no Line2D/sprite child may come back.
	_check(shots[0].get_child_count() == 0, "bullets are drawn as a single pixel")
	if shots.size() == 1:
		_check(shots[0].global_position.is_equal_approx(Vector2(100, 85)),
				"Gun 1 muzzle is 15 px ahead")
		_check(shots[0].velocity.is_equal_approx(Vector2(0, -288)),
				"Gun 1 bullet is 4 units/tick upward")
	_check(p1.state.ammo_gun == ShipState.MAX_RESOURCE_VALUE - 300, "Gun 1 costs 300")
	_check(is_equal_approx(p1.gun_cooldown, 4.0), "Gun 1 cooldown is 4 units")
	var ammo_after_first := p1.state.ammo_gun
	p1._try_fire_gun()
	_check(p1.state.ammo_gun == ammo_after_first, "Gun 1 cannot refire during cooldown")
	for _i in range(4):
		p1.gun_cooldown = maxf(0.0, p1.gun_cooldown - 1.2)
		p1._try_fire_gun()
	_check(p1.state.ammo_gun == ammo_after_first - 300, "Gun 1 fires again after 4 frames")

	print("GUN 2")
	# 0x401ed5: the muzzle alternates between quantize(angle + 70) and
	# quantize(angle - 70), starting with +70, while the bullet always flies
	# along quantize(angle). At 180 deg the muzzle angles are 247.5 and 106.875.
	p1.gun2_muzzle_side = 1.0
	shots = _fire(p1, 2)
	_check(shots.size() == 1, "Gun 2 spawns one bullet")
	if shots.size() == 1:
		_check(shots[0].global_position.is_equal_approx(Vector2(93.5328, 97.3212)),
				"Gun 2 first muzzle is 7 px out at quantize(angle + 70)")
		_check(shots[0].velocity.is_equal_approx(Vector2(0, -288)),
				"Gun 2 bullet is 4 units/tick upward")
	_check(p1.state.ammo_gun == ShipState.MAX_RESOURCE_VALUE - 300, "Gun 2 costs 300")
	shots = _fire(p1, 2)
	if shots.size() == 1:
		_check(shots[0].global_position.is_equal_approx(Vector2(106.6986, 97.9680)),
				"Gun 2 second muzzle alternates to quantize(angle - 70)")
	_check(p1.gun2_muzzle_side == 1.0, "Gun 2 alternation wraps back to +70")

	print("GUN 3")
	shots = _fire(p1, 3)
	_check(shots.size() == 3, "Gun 3 spawns three bullets")
	_check(p1.state.ammo_gun == ShipState.MAX_RESOURCE_VALUE - 900, "Gun 3 costs 900")
	_check(is_equal_approx(p1.gun_cooldown, 12.0), "Gun 3 cooldown is 12 units")
	var centre: ProjectileController = null
	var wings: Array[ProjectileController] = []
	for shot in shots:
		if absf(shot.global_position.x - 100.0) < 0.5:
			centre = shot
		else:
			wings.append(shot)
	_check(centre != null, "Gun 3 centre bullet found")
	if centre != null:
		_check(centre.global_position.is_equal_approx(Vector2(100, 88)),
				"Gun 3 centre muzzle is 12 px ahead")
		_check(is_equal_approx(centre.velocity.length(), 309.6),
				"Gun 3 centre bullet travels 4.3 units/tick")
	_check(wings.size() == 2, "Gun 3 has two wing bullets")
	if wings.size() == 2:
		wings.sort_custom(func(a, b): return a.global_position.x < b.global_position.x)
		_check(wings[0].global_position.x < 100.0 and wings[1].global_position.x > 100.0,
				"Gun 3 wing muzzles sit at quantize(angle +/- 70)")
		_check(absf(wings[0].global_position.y - 97.3212) < 0.01,
				"Gun 3 wing muzzles sit 2.68 px ahead at 247.5 degrees")
		_check(wings[0].velocity.x < 0.0 and wings[1].velocity.x > 0.0,
				"Gun 3 wing bullets diverge by +/-3 degrees")

	print("GUN 4")
	shots = _fire(p1, 4)
	_check(shots.size() == 1, "Gun 4 spawns one bullet")
	if shots.size() == 1:
		_check(shots[0].global_position.is_equal_approx(Vector2(100, 85)),
				"Gun 4 muzzle is 15 px ahead")
		_check(absf(shots[0].velocity.length() - 288.0) < 0.01,
				"Gun 4 bullet speed is 288 px/s")
		_check(absf(shots[0].velocity.x) <= 288.0 * sin(deg_to_rad(6.375)) + 0.01,
				"Gun 4 spread stays within +/-6.375 degrees")
	_check(p1.state.ammo_gun == ShipState.MAX_RESOURCE_VALUE - 300, "Gun 4 costs 300")

	print("BULLET LIFE AND SELF HITS")
	# FUN_00405ab0 has no lifetime: a bullet disappears only on a cell >= 0x80
	# or when it leaves the map ("Runaway Bullet").
	shots = _fire(p1, 1)
	if shots.size() == 1:
		var bullet := shots[0]
		bullet.free()
		var runaway = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(runaway)
		runaway.setup(Vector2(2, 2), Vector2(-288, 0), p1.player_id, 1200, arena.level_map)
		_check(is_inf(runaway.lifetime), "ordinary bullets have no lifetime")
		await _frames(2)
		_check(not is_instance_valid(runaway),
				"a bullet that leaves the map is removed")
	# The marker hit does not check the owner: the shooter hurts itself.
	var refuge: Variant = arena.level_map.find_free_spot(160, 160)
	_check(refuge != null, "free area for the self-hit test")
	if refuge != null:
		_clear_projectiles()
		p1.state.is_docked = false
		p1.state.velocity = Vector2.ZERO
		p1.state.angle_degrees = 180.0
		p1.position = refuge
		p1.state.shield = ShipState.MAX_RESOURCE_VALUE
		var own_shot = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(own_shot)
		own_shot.setup(refuge + Vector2(0, -6), Vector2.ZERO, p1.player_id, 1200,
				arena.level_map, ProjectileController.Kind.FRAGMENT)
		await _frames(2)
		_check(not is_instance_valid(own_shot) or own_shot.is_queued_for_deletion(),
				"a projectile hits the ship that fired it")
		_check(p1.state.shield < ShipState.MAX_RESOURCE_VALUE,
				"a projectile damages its own shooter")
		p1.state.is_docked = true
		p1.state.shield = ShipState.MAX_RESOURCE_VALUE
		p1.position = Vector2(100, 100)

	print("TERRAIN HIT BRANCH")
	# FUN_00405ab0 (0x405d2f-0x405e51): an ordinary bullet that dies on terrain
	# (0x80..0xEF) emits 50 dust puffs at old_x/old_y and plays shipHit2 (118/128)
	# or ric1/ric2/ric3 when the impact lies inside a player view rectangle;
	# outside every rectangle it dies silent.
	_check(arena.view_rects.size() == 2, "one view rect per ship")
	var ground_cell := _find_solid_cell(true)
	var far_cell := _find_solid_cell(false)
	_check(ground_cell.x >= 0, "solid cell inside a view rect")
	_check(far_cell.x >= 0, "solid cell outside every view rect")
	if ground_cell.x >= 0:
		arena.particle_pool.clear()
		_clear_sfx()
		_dust_events.clear()
		var start := Vector2(float(ground_cell.x) - 1.5, float(ground_cell.y) + 0.5)
		var wall_shot = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(wall_shot)
		wall_shot.setup(start, Vector2(288, 0), p1.player_id, 1200, arena.level_map)
		await _frames(1)
		_check(not is_instance_valid(wall_shot) or wall_shot.is_queued_for_deletion(),
				"a bullet dies on terrain")
		# At 60 Hz the bullet moves 4.8 px and crosses into the wall from a
		# cell 3 px wide: old_x/old_y is still the spawn point, the new position
		# is the wall cell. The dust request must carry the old position.
		_check(_dust_events.size() == 1
				and _dust_events[0][0] == start
				and _dust_events[0][1] == ProjectileController.TERRAIN_HIT_DUST,
				"terrain hit requests 50 dust puffs at old_x/old_y")
		_check(arena.particle_pool.bird_count() > 0,
				"the dust puffs reach the particle pool")
		var terrain_sfx := false
		for cue in _sfx:
			if cue == "shipHit2" or ProjectileController.TERRAIN_RIC_SOUNDS.has(cue):
				terrain_sfx = true
		_check(terrain_sfx, "terrain hit inside the view rect plays shipHit2 or a ric")
		# 80 more shots: the 118/128 branch must hit both shipHit2 and one ric.
		var heard_ship_hit2 := false
		var heard_ric := false
		for _i in range(80):
			_clear_sfx()
			arena.particle_pool.clear()
			var extra = load("res://src/combat/views/projectile.tscn").instantiate()
			arena.world_root.add_child(extra)
			extra.setup(start, Vector2(288, 0), p1.player_id, 1200, arena.level_map)
			await _frames(1)
			for cue in _sfx:
				if cue == "shipHit2":
					heard_ship_hit2 = true
				elif ProjectileController.TERRAIN_RIC_SOUNDS.has(cue):
					heard_ric = true
		_check(heard_ship_hit2 and heard_ric,
				"terrain sounds cover both shipHit2 and the ric branch")
	# Outside every view rectangle: silent death, no dust request. Other
	# bullets flying around (none here: _clear_projectiles above) could still
	# hit things, so only the far shot's own request is observed.
	_clear_projectiles()
	if far_cell.x >= 0:
		arena.particle_pool.clear()
		_clear_sfx()
		_dust_events.clear()
		var far_start := Vector2(float(far_cell.x) - 1.5, float(far_cell.y) + 0.5)
		var far_shot = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(far_shot)
		far_shot.setup(far_start, Vector2(288, 0), p1.player_id, 1200, arena.level_map)
		await _frames(1)
		_check(not is_instance_valid(far_shot) or far_shot.is_queued_for_deletion(),
				"a bullet dies on terrain outside the view rects")
		_check(_dust_events.is_empty(), "no dust outside the view rects")
		_check(arena.particle_pool.bird_count() == 0,
				"no dust reaches the pool outside the view rects")
		_check(_sfx.is_empty(), "no sound outside the view rects")
	_clear_projectiles()

	# The marker branch of FUN_00405ab0 plays shipHit1 for every bullet that
	# lands on a ship.
	_clear_projectiles()
	_clear_sfx()
	p1.state.is_docked = false
	p1.state.shield = ShipState.MAX_RESOURCE_VALUE
	p1.state.velocity = Vector2.ZERO
	p1.state.angle_degrees = 180.0
	p1.position = refuge
	var marker_shot = load("res://src/combat/views/projectile.tscn").instantiate()
	arena.world_root.add_child(marker_shot)
	marker_shot.setup(refuge + Vector2(0, -6), Vector2.ZERO, p1.player_id, 1200,
			arena.level_map)
	await _frames(2)
	_check(_sfx.has("shipHit1"), "a bullet landing on a ship plays shipHit1")
	_check(p1.state.shield < ShipState.MAX_RESOURCE_VALUE,
			"the ordinary bullet damages the ship")
	p1.state.is_docked = true
	p1.state.shield = ShipState.MAX_RESOURCE_VALUE
	p1.position = Vector2(100, 100)

	print("SPECIAL 1 / fragmentation")
	_reset_special(p1, 1)
	shots = _special_shots(p1)
	_check(shots.size() == 1 and shots[0].kind == ProjectileController.Kind.FRAGMENT,
			"Special 1 spawns a fragmentation projectile")
	_check(p1.state.ammo_special == ShipState.MAX_RESOURCE_VALUE - 13107,
			"Special 1 costs 13107")
	_check(is_equal_approx(p1.special_cooldown, 180.0), "Special cooldown is 180 units")
	# FUN_00405010: the bomb's timer starts at 0xff and loses ftol(6 * dt) per
	# tick. At the original 72 Hz reference that is 6 per tick, so it flies for
	# 43 ticks = 43/72 s (~172 px) before FUN_00409360 bursts it. Drop a fresh
	# bomb in a free corridor with p2 50 px below the burst point.
	_clear_projectiles()
	var frag_spot: Variant = arena.level_map.find_free_spot(220, 140)
	_check(frag_spot != null, "free corridor for the fragmentation test")
	var bomb: ProjectileController = null
	if frag_spot != null:
		bomb = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(bomb)
		bomb.setup(
			frag_spot - Vector2(105, 0), Vector2(288, 0), p1.player_id, 1200,
			arena.level_map, ProjectileController.Kind.FRAGMENT
		)
		p2.position = frag_spot + Vector2(72, 50)
		p2.state.shield = ShipState.MAX_RESOURCE_VALUE
	await _frames(20)
	_check(bomb != null and is_instance_valid(bomb)
			and bomb.global_position.x - (frag_spot.x - 105.0) > 80.0,
			"the fragmentation bomb travels before bursting")
	await _frames(10)
	_check(bomb != null and is_instance_valid(bomb),
			"the fragmentation bomb is still flying after 0.5 s")
	# Burst on the 43rd original tick: 43/72 s = 0.597 s, i.e. the 36th 60 Hz
	# frame; seven more frames leave the burst safely behind us.
	await _frames(7)
	# FUN_00409360: 150 random shards + a ring of 100, all real bullets.
	_check(_projectiles().size() == 250, "fragmentation bursts into 250 shard bullets")
	_check(arena.particle_pool.exhaust_count() >= 200,
			"fragmentation spawns a 250-puff cloud")
	var frag_hit: bool = await _wait_damage(p2)
	_check(frag_hit, "fragmentation debris damages a nearby ship")

	print("SPECIAL 1 / direct hit")
	if frag_spot != null:
		_reset_special(p1, 1)
		arena.particle_pool.clear()
		p2.position = frag_spot
		p2.state.is_docked = false
		p2.state.velocity = Vector2.ZERO
		p2.state.shield = 60000
		# FUN_00405010: a bird that reaches a ship marker dies on it with the
		# shield formula and a 2/3 velocity push instead of bursting. Start
		# 3 px left of an opaque mask cell so the first frame flies into it.
		var mask := p2.view.get_collision_offsets()
		var hit_cell := Vector2.ZERO
		var found := false
		for off in mask:
			if mask.has(off + Vector2(1, 0)) and off.x < hit_cell.x:
				hit_cell = off
				found = true
		_check(found, "found a ship mask edge for the direct hit")
		if found:
			var direct: ProjectileController = load("res://src/combat/views/projectile.tscn").instantiate()
			arena.world_root.add_child(direct)
			direct.setup(
				p2.position + hit_cell + Vector2(-3, 0), Vector2(288, 0),
				p1.player_id, 1200, arena.level_map,
				ProjectileController.Kind.FRAGMENT
			)
			await _frames(2)
			_check(not is_instance_valid(direct),
					"the fused bomb is consumed on a direct hit")
			_check(_projectiles().is_empty(),
					"a direct hit does not burst into shards")
			_check(p2.state.shield == floori(60000.0 * 0.85) - 5000,
					"direct hit sets shield to int(0.85 * shield) - 5000")
			_check(p2.state.velocity.x > 100.0,
					"direct hit adds 2/3 of the bomb velocity to the ship")
		p2.state.is_docked = true
		p2.state.velocity = Vector2.ZERO
	# Restore the fixed positions used by the following specials.
	p1.position = Vector2(100, 100)
	p1.state.angle_degrees = 180.0
	p2.position = Vector2(500, 100)
	_clear_projectiles()

	print("SPECIAL 2 / homing")
	_reset_special(p1, 2)
	p2.position = Vector2(300, 100)
	p2.state.shield = ShipState.MAX_RESOURCE_VALUE
	shots = _special_shots(p1)
	_check(shots.size() == 1 and shots[0].kind == ProjectileController.Kind.HOMING,
			"Special 2 spawns a homing projectile")
	if shots.size() == 1:
		var missile := shots[0]
		# FUN_00405010 has no "enemy" filter: the shooter is a candidate too.
		# From (100, 300) p1 (distance 200) is nearer than p2 (282.8), so the
		# missile climbs straight up toward its own owner and does not drift
		# sideways: homing overwrites both axes with +/- 1.3 px per dt.
		missile.global_position = Vector2(100, 300)
		missile.velocity = Vector2.ZERO
		missile.age = ProjectileController.HOMING_DELAY + 0.05
		await _frames(10)
		_check(is_instance_valid(missile), "the homing missile survives in open air")
		if is_instance_valid(missile):
			_check(absf(missile.global_position.x - 100.0) < 0.01,
					"homing moves each axis independently (no sideways drift)")
			_check(missile.global_position.y < 300.0,
					"the nearest ship can be the shooter itself")
			_check(absf(missile.velocity.y) <= ProjectileController.HOMING_SPEED + 0.01,
					"homing replaces the fired velocity with the 1.3 px/dt crawl")
		# From (300, 300) p2 (200) is nearer than p1 (255): same behaviour
		# toward the other ship.
		if is_instance_valid(missile):
			missile.global_position = Vector2(300, 300)
			await _frames(6)
			_check(is_instance_valid(missile)
					and missile.global_position.y < 300.0
					and absf(missile.global_position.x - 300.0) < 0.01,
					"homing re-targets the nearest ship every frame")
	# FUN_00405010 special 2 impact: 100 real bullets and 50 type-0x10 exhaust
	# puffs, but no direct shield damage.
	_clear_projectiles()
	arena.particle_pool.clear()
	p2.state.is_docked = true
	p2.state.shield = ShipState.MAX_RESOURCE_VALUE
	var impact_spot: Variant = arena.level_map.find_free_spot(48, 48)
	_check(impact_spot != null, "free spot for the homing impact test")
	if impact_spot != null:
		var impact: ProjectileController = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(impact)
		impact.setup(impact_spot, Vector2.ZERO, p1.player_id, 1200,
				arena.level_map, ProjectileController.Kind.HOMING)
		impact.age = 1.0
		impact._impact_homing()
		await _frames(1)
		var spray := _projectiles()
		_check(spray.size() == ProjectileController.HOMING_BULLETS,
				"the homing impact releases 100 ordinary bullets")
		var all_normal := true
		for bullet in spray:
			all_normal = all_normal and bullet.kind == ProjectileController.Kind.NORMAL
		_check(all_normal, "the spray consists of ordinary bullets")
		_check(arena.particle_pool.exhaust_count() == 50,
				"the homing impact emits 50 exhaust puffs")
		_check(p2.state.shield == ShipState.MAX_RESOURCE_VALUE,
				"the homing impact deals no direct shield damage")
		# The spray and the puffs use old_x/old_y (pre-move position): call
		# the impact with last_old_position != global_position directly.
		_clear_projectiles()
		arena.particle_pool.clear()
		var roaming_old: Vector2 = impact_spot
		var roaming_new: Vector2 = impact_spot + Vector2(10, 0)
		var roaming: ProjectileController = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(roaming)
		roaming.setup(roaming_new, Vector2(-288, 0), p1.player_id, 1200,
				arena.level_map, ProjectileController.Kind.HOMING)
		roaming.set_physics_process(false)
		roaming.last_old_position = roaming_old
		roaming.age = 1.0
		roaming._impact_homing()
		var roaming_bullets: Array[ProjectileController] = []
		for proj in _projectiles():
			if proj != roaming:
				roaming_bullets.append(proj)
		var roaming_bullet_old := roaming_bullets.size() == ProjectileController.HOMING_BULLETS
		for bullet in roaming_bullets:
			roaming_bullet_old = roaming_bullet_old and bullet.global_position == roaming_old
		_check(roaming_bullet_old, "the homing spray spawns at old_x/old_y, not the new position")
		var roaming_puffs := arena.particle_pool.exhaust_positions()
		_check(roaming_puffs.size() == 50 and roaming_puffs[0] == roaming_old,
				"the homing impact puffs use old_x/old_y")
		await _frames(1)
		_clear_projectiles()
		arena.particle_pool.clear()
		# Moving missile through the real _physics_process: the bird saves
		# old_x/old_y at the top of the frame, so a missile that crosses into
		# a wall emits its impact at the frame-start position.
		if far_cell.x >= 0:
			_puff_events.clear()
			_clear_sfx()
			var bird_old := Vector2(float(far_cell.x) - 1.5, float(far_cell.y) + 0.5)
			var bird: ProjectileController = load("res://src/combat/views/projectile.tscn").instantiate()
			arena.world_root.add_child(bird)
			bird.setup(bird_old, Vector2(288, 0), p1.player_id, 1200,
					arena.level_map, ProjectileController.Kind.HOMING)
			bird.age = 0.6
			await _frames(1)
			_check(not is_instance_valid(bird) or bird.is_queued_for_deletion(),
					"the homing missile dies on the wall")
			_check(_puff_events.size() == 1 and _puff_events[0][0] == bird_old
					and _puff_events[0][1] == ProjectileController.FRAG_HIT_PUFFS,
					"the impact puffs of a moving missile use its frame-start position")
			_check(_sfx.has("S2_3") and _sfx.has("S3_2"),
					"the wall impact plays S2_3 and S3_2")
			await _frames(1)
			_clear_projectiles()
			arena.particle_pool.clear()
		# FUN_004046e0: the pulsing ring around the homing missile, radius
		# ((counter >> 3) & 0x1F) + 1, unlocked with the steering at 512.
		var ring: ProjectileController = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(ring)
		ring.setup(Vector2(100, 100), Vector2.ZERO, p1.player_id, 1200,
				arena.level_map, ProjectileController.Kind.HOMING)
		ring.age = 0.5
		_check(not ring.homing_ring_active(), "the ring waits for the homing lock")
		ring.age = 0.0
		_check(ring.homing_counter() == 0 and ring.homing_ring_radius() == 1,
				"the ring starts at radius 1")
		ring.age = 160.5 / ProjectileController.HOMING_COUNTER_PER_SECOND
		_check(ring.homing_ring_radius() == 21,
				"the ring radius follows ((counter >> 3) & 31) + 1")
		ring.age = 256.5 / ProjectileController.HOMING_COUNTER_PER_SECOND
		_check(ring.homing_ring_radius() == 1,
				"the ring radius wraps after 256 counter units")
		ring.age = ProjectileController.HOMING_DELAY
		_check(ring.homing_ring_active(), "the ring pulses once the missile locks on")
		ring.queue_free()
		_clear_projectiles()
		# FUN_00408f10 type 8 and type 0x10 run the spot search first
		# (0x409220-0x409270, 0x4090bf-0x40910f): a 3x3 solid block rejects all
		# 15 checks, so the missile emits neither the 100 bullets nor the 50
		# puffs. In a reactive cell the float position is kept as is.
		var map := arena.level_map
		var saved_codes := map.codes.duplicate()
		for yy in range(49, 52):
			for xx in range(49, 52):
				map.codes[yy * map.width + xx] = LevelMapService.CODE_SOLID
		arena.particle_pool.clear()
		var blocked: ProjectileController = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(blocked)
		blocked.setup(Vector2(50.25, 50.75), Vector2.ZERO, p1.player_id, 1200,
				map, ProjectileController.Kind.HOMING)
		blocked.set_physics_process(false)
		blocked.age = 1.0
		blocked._impact_homing()
		var blocked_bullets := 0
		for proj in _projectiles():
			if proj != blocked:
				blocked_bullets += 1
		_check(blocked_bullets == 0,
				"a spray inside a solid block emits no bullets (15 failed spot checks)")
		_check(arena.particle_pool.exhaust_count() == 0,
				"a spray inside a solid block emits no exhaust puffs")
		await _frames(1)
		_clear_projectiles()
		map.codes[50 * map.width + 50] = LevelMapService.CODE_REACTIVE
		var reactive_impact: ProjectileController = load("res://src/combat/views/projectile.tscn").instantiate()
		arena.world_root.add_child(reactive_impact)
		reactive_impact.setup(Vector2(50.25, 50.75), Vector2.ZERO, p1.player_id, 1200,
				map, ProjectileController.Kind.HOMING)
		reactive_impact.set_physics_process(false)
		reactive_impact.age = 1.0
		reactive_impact._impact_homing()
		var reactive_spray: Array[ProjectileController] = []
		for proj in _projectiles():
			if proj != reactive_impact:
				reactive_spray.append(proj)
		var spot_ok := reactive_spray.size() == ProjectileController.HOMING_BULLETS
		for bullet in reactive_spray:
			spot_ok = spot_ok and bullet.global_position == Vector2(50.25, 50.75)
		_check(spot_ok, "the 100 spray bullets spawn at the exact float spot (0x84 accepted)")
		var puff_positions := arena.particle_pool.exhaust_positions()
		_check(puff_positions.size() == 50
				and puff_positions[0] == Vector2(50.25, 50.75),
				"the 50 puffs spawn at the same spot")
		map.codes = saved_codes
		arena.particle_pool.clear()
		_clear_projectiles()
	p2.state.is_docked = true

	print("SPECIAL 3 / shockwave")
	_reset_special(p1, 3)
	p2.position = Vector2(160, 100)
	p2.state.shield = ShipState.MAX_RESOURCE_VALUE
	shots = _special_shots(p1)
	_check(shots.size() == 1 and shots[0].kind == ProjectileController.Kind.SHOCKWAVE,
			"Special 3 spawns a shockwave projectile")
	if shots.size() == 1:
		# FUN_004096f0: the timer burst has no damage radius and no shards, it
		# only spawns 350 exhaust-pool puffs that inherit 25 % of the bird
		# velocity; only those puffs can push a ship.
		var wave := shots[0]
		var spot: Variant = arena.level_map.find_free_spot(48, 48)
		arena.particle_pool.clear()
		wave.global_position = spot
		wave.velocity = Vector2(0, -288)
		wave.age = ProjectileController.SHOCKWAVE_DELAY
		await _frames(1)
		_check(arena.particle_pool.exhaust_count()
						== ProjectileController.SHOCKWAVE_PUFFS,
				"the shockwave spawns 350 shrapnel puffs")
		_check(_projectiles().is_empty(), "the shockwave releases no bullets")
		_check(p2.state.shield == ShipState.MAX_RESOURCE_VALUE,
				"the shockwave deals no direct shield damage")
		var puff_velocities := arena.particle_pool.exhaust_velocities()
		var mean := Vector2.ZERO
		for puff_velocity in puff_velocities:
			mean += puff_velocity
		mean /= float(maxi(1, puff_velocities.size()))
		# 350 random directions average out, leaving the base velocity
		# (0, -288) * 0.25 = (0, -72) px/s.
		_check(absf(mean.x) < 40.0 and mean.y < -20.0 and mean.y > -140.0,
				"timer puffs inherit 25%% of the bird velocity (mean %s)" % mean)

		# A bird that lands on a ship marker bursts with a zero base velocity
		# and still leaves the hull intact.
		arena.particle_pool.clear()
		var marker_wave = _spawn_wave(p2.global_position)
		await _frames(1)
		_check(not is_instance_valid(marker_wave) or marker_wave.is_queued_for_deletion(),
				"the shockwave bursts on a ship marker")
		_check(arena.particle_pool.exhaust_count()
						== ProjectileController.SHOCKWAVE_PUFFS,
				"the ship-marker burst spawns 350 shrapnel puffs")
		_check(p2.state.shield == ShipState.MAX_RESOURCE_VALUE,
				"the ship-marker burst deals no direct shield damage")

		# On a solid cell FUN_004096f0 returns immediately: no sound, no puff.
		arena.particle_pool.clear()
		var solid_cell := _find_code(arena.level_map, LevelMapService.CODE_SOLID)
		_check(solid_cell.x >= 0, "solid cell found")
		if solid_cell.x >= 0:
			var solid_wave = _spawn_wave(Vector2(solid_cell) + Vector2(0.5, 0.5))
			await _frames(1)
			_check(not is_instance_valid(solid_wave) or solid_wave.is_queued_for_deletion(),
					"the shockwave is consumed on a solid cell")
			_check(arena.particle_pool.exhaust_count() == 0,
					"a solid-cell burst spawns no puffs")

	print("SPECIAL 4 / boost")
	arena.particle_pool.clear()
	_reset_special(p1, 4)
	p1.state.velocity = Vector2.ZERO
	shots = _special_shots(p1)
	_check(arena.particle_pool.exhaust_count() == 100, "boost spawns 100 puffs")
	_check(shots.is_empty(), "boost does not spawn a projectile")
	_check(p1.state.velocity.is_equal_approx(Vector2(0, -288)),
			"boost adds 4 units/tick along the facing axis")
	# FUN_00410b80 reads be24, the velocity of the previous physics pass: the
	# +4 of the boost itself is not part of the plume, so from a standstill the
	# puffs fly backwards at exactly 5 units/tick (360 px/s).
	var plume_ok := true
	for plume_velocity in arena.particle_pool.exhaust_velocities():
		if absf(plume_velocity.length() - 360.0) > 0.01:
			plume_ok = false
	_check(plume_ok, "boost puffs carry the pre-boost velocity (5 units/tick)")
	_check(p1.state.ammo_special == ShipState.MAX_RESOURCE_VALUE - 13107,
			"boost costs 13107")

	print("REACTIVE MATERIAL")
	# FUN_00405ab0: every bullet on 0x84 material emits 30 dust puffs; the
	# 51st hit ("0x32 < counter") bursts with 350 shrapnel puffs, the shipExp
	# sound and 100 death-burst shapes.
	var reactive_cell := _find_code(arena.level_map, LevelMapService.CODE_REACTIVE)
	_check(reactive_cell.x >= 0, "reactive cell found")
	if reactive_cell.x >= 0:
		_clear_projectiles()
		arena.particle_pool.clear()
		arena.level_map.reactive_hits = 0
		_clear_sfx()
		# Spawn two pixels left in open air: at 60 Hz the bullet travels 4.8 px
		# per frame and its new position lands inside the 0x84 cell while
		# old_x/old_y stays at the spawn point (the dust spot search needs a
		# non-solid old cell).
		var reactive_old := Vector2(float(reactive_cell.x) - 1.5, float(reactive_cell.y) + 0.5)
		_check(arena.level_map.code_at(floori(reactive_old.x), floori(reactive_old.y)) != LevelMapService.CODE_SOLID,
				"reactive approach cell is not solid")
		_dust_events.clear()
		for i in range(50):
			_spawn_reactive_bullet(reactive_old)
			await _frames(1)
		_check(arena.level_map.reactive_hits == 50, "50 reactive hits counted")
		_check(arena.particle_pool.exhaust_count() == 0,
				"the first 50 hits emit no shrapnel")
		_check(arena.particle_pool.bird_count() > 0,
				"each reactive hit emits dust puffs")
		var dust_at_old := _dust_events.size() == 50
		for event in _dust_events:
			dust_at_old = dust_at_old and event[0] == reactive_old and event[1] == 30
		_check(dust_at_old, "every reactive hit requests 30 dust puffs at old_x/old_y")
		_check(not _sfx.has("shipExp"), "no explosion sound before the 51st hit")
		_dust_events.clear()
		_shrapnel_events.clear()
		_shape_events.clear()
		_clear_sfx()
		_spawn_reactive_bullet(reactive_old)
		await _frames(1)
		_check(arena.level_map.reactive_hits == 0, "the 51st hit resets the counter")
		_check(arena.particle_pool.exhaust_count() == 350,
				"the 51st hit releases 350 shrapnel puffs")
		_check(arena.particle_pool.bird_count() >= 100,
				"the 51st hit releases 100 shape particles")
		_check(_sfx.has("shipExp"), "the 51st hit plays the ship explosion sound")
		# 0x405bb7-0x405c06: the 30 reactive dust and the 51st-hit blast (350
		# shrapnel, 100 shapes, shipExp) all use old_x/old_y.
		_check(_dust_events.size() == 1 and _dust_events[0] == [reactive_old, 30],
				"the reactive dust puff uses old_x/old_y")
		_check(_shrapnel_events.size() == 1 and _shrapnel_events[0][0] == reactive_old
				and _shrapnel_events[0][1] == 350,
				"the reactive blast shrapnel starts at old_x/old_y")
		_check(_shape_events.size() == 1 and _shape_events[0][0] == reactive_old
				and _shape_events[0][1] == Vector2.ZERO and _shape_events[0][2] == 2,
				"the reactive blast shapes start at old_x/old_y with owner 2")
		var exp_old := false
		for i in range(_sfx.size()):
			if _sfx[i] == "shipExp" and _sfx_positions[i] == reactive_old:
				exp_old = true
		_check(exp_old, "the reactive shipExp sound is anchored at old_x/old_y")
		_clear_projectiles()
		arena.particle_pool.clear()
		p1.position = Vector2(100, 100)
		p2.position = Vector2(500, 100)

	print("DOCKED SELECTION")
	p1.state.is_docked = true
	p1.weapon_select_mode = 0
	p1._weapon_switch_cooldown = 0.0
	p1.state.selected_gun = 1
	p1.state.selected_special = 1
	Input.action_press("p1_special")
	await _frames(2)
	Input.action_release("p1_special")
	_check(p1.weapon_select_mode == 1, "docked special press enters gun selection")
	await _frames(2)
	Input.action_press("p1_right")
	await _frames(2)
	Input.action_release("p1_right")
	_check(p1.state.selected_gun == 2, "Right picks the next gun while docked")
	p1.state.selected_gun = 4
	await _frames(2)
	Input.action_press("p1_right")
	await _frames(2)
	Input.action_release("p1_right")
	_check(p1.state.selected_gun == 4, "Right clamps the gun selection at 4")
	p1._weapon_switch_cooldown = 0.0
	Input.action_press("p1_special")
	await _frames(2)
	Input.action_release("p1_special")
	_check(p1.weapon_select_mode == 2, "second special press enters special selection")
	await _frames(2)
	Input.action_press("p1_left")
	await _frames(2)
	Input.action_release("p1_left")
	_check(p1.state.selected_special == 1, "Left clamps the special selection at 1")
	p1._weapon_switch_cooldown = 0.0
	Input.action_press("p1_special")
	await _frames(2)
	Input.action_release("p1_special")
	_check(p1.weapon_select_mode == 0, "third special press wraps back to off")
	# The gun button must not cycle the mode any more; it only fires in flight.
	p1._weapon_switch_cooldown = 0.0
	Input.action_press("p1_gun")
	await _frames(2)
	Input.action_release("p1_gun")
	_check(p1.weapon_select_mode == 0, "gun press does not cycle the docked mode")

	print("DEATH BURST ON KILL (NOTE point 3)")
	await _death_burst_war()
	await _death_burst_get()
	await _death_burst_saturated()

## NOTE point 3 — death burst (FUN_004095c0): every death, whatever kills the
## ship, leaves the 100 type-0x15 radial shapes at the ship's position in the
## ship's player colours. At the time of the report a port-side cap bug (the
## burst used MAX_BIRDS = 1500) dropped the burst whenever the bomb-2 spray had
## already filled the bird pool with 150 puffs per hit: the binary's
## FUN_004095c0 caps its burst at 0x6a4 = 1700 instead.
func _on_ship_destroyed(victim_id: int, killer_id: int) -> void:
	if not _death_watch or _death_arena == null or _death_arena.particle_pool == null:
		return
	var victim: ShipController = null
	for ship in _death_arena.ships:
		if ship.player_id == victim_id:
			victim = ship
			break
	if victim == null:
		return
	var pool: ParticlePool = _death_arena.particle_pool
	var types := pool.bird_types()
	var positions := pool.bird_positions()
	var owners := pool.bird_owners()
	var shapes := 0
	var dust := 0
	var owners_ok := true
	var all_at_ship := true
	for i in range(types.size()):
		if types[i] == ParticlePool.DEATH_BURST_TYPE:
			shapes += 1
			if owners[i] != victim_id:
				owners_ok = false
			if positions[i].distance_to(victim.position) > 0.01:
				all_at_ship = false
		elif types[i] == ParticlePool.BIRD_DUST:
			dust += 1
	_death_records.append({
		"victim": victim_id,
		"killer": killer_id,
		"total": types.size(),
		"shapes": shapes,
		"dust": dust,
		"owners_ok": owners_ok,
		"all_at_ship": all_at_ship,
	})

func _death_reset(arena_for_check: ArenaController, ships: Array) -> void:
	_death_arena = arena_for_check
	for ship in ships:
		ship.state.reset_resources()
		ship.state.is_alive = true
		ship.state.is_docked = false
		ship.state.velocity = Vector2.ZERO
		ship.state.score = 0
		ship.state.lives = 4
		ship.state.shield = ShipState.MAX_RESOURCE_VALUE
		ship.state.fuel = ShipState.MAX_RESOURCE_VALUE
		ship.state.respawn_timer = 0.0
		ship.out_of_control = 0.0
		ship.view.reset_view()
		# No docked recharge (14400/s) and no gravity drift during the checks.
		ship.set_physics_process(false)
	_death_arena.particle_pool.clear()
	for child in _death_arena.world_root.get_children():
		if child is ProjectileController:
			child.free()
	_death_records.clear()

## Opaque collision offset closest to the ship centre: a shot placed there hits
## the hull on the first step (the docked angle 180 and the spot are free).
func _death_center_offset(target: ShipController) -> Vector2:
	var best := Vector2i(1000, 1000)
	for raw in target.view.get_collision_offsets():
		var off := Vector2i(raw)
		if absi(off.x) + absi(off.y) < absi(best.x) + absi(best.y):
			best = off
	return Vector2(best)

func _death_far_spot(avoid: Vector2) -> Vector2:
	var best := Vector2(-1, -1)
	var best_dist := -1.0
	for _i in range(60):
		var spot: Variant = _death_arena.level_map.find_free_spot(32, 32)
		if spot == null:
			continue
		var d: float = (spot as Vector2).distance_to(avoid)
		if d > best_dist:
			best_dist = d
			best = spot
	return best

## Places the target in open air at a free spot, docked, with the shooter far
## away so no stray projectile curls onto it.
func _death_place(target: ShipController, shooter: ShipController) -> Vector2:
	var spot: Variant = _death_arena.level_map.find_free_spot(64, 64)
	if spot == null:
		return Vector2(-1, -1)
	var center: Vector2 = spot
	target.position = center
	target.state.angle_degrees = 180.0
	target.state.is_docked = true
	if shooter != null and shooter != target:
		var far := _death_far_spot(center)
		if far.x >= 0.0:
			shooter.position = far
		shooter.state.is_docked = true
	return center

func _spawn_death_projectile(kind: ProjectileController.Kind, shooter_id: int,
		at: Vector2) -> void:
	var shot := load("res://src/combat/views/projectile.tscn").instantiate() as ProjectileController
	_death_arena.world_root.add_child(shot)
	shot.setup(at, Vector2.ZERO, shooter_id, ProjectileController.BULLET_DAMAGE,
			_death_arena.level_map, kind)
	if kind == ProjectileController.Kind.HOMING:
		# Past HOMING_DELAY so the missile detonates on the first frame.
		shot.age = ProjectileController.HOMING_DELAY + 0.1

func _wait_death(target: ShipController, max_frames: int) -> bool:
	for _i in range(max_frames):
		if not target.state.is_alive:
			return true
		await get_tree().physics_frame
	return not target.state.is_alive

func _check_death(label: String, target: ShipController, killer_id: int,
		expect_dust: int) -> void:
	_check(_death_records.size() == 1
			and target.player_id == _death_records[0]["victim"],
			"%s: target P%d died once" % [label, target.player_id])
	if _death_records.is_empty():
		return
	var rec: Dictionary = _death_records[0]
	_check(rec["shapes"] == ParticlePool.DEATH_BURST_COUNT
			and rec["all_at_ship"] and rec["owners_ok"],
			"%s: %d type-0x15 shapes at the ship, owned by P%d (total %d, dust %d)" % [
				label, rec["shapes"], rec["victim"], rec["total"], rec["dust"]])
	_check(rec["total"] <= ParticlePool.DEATH_BURST_CAP
			and rec["dust"] == expect_dust,
			"%s: pool within the 1700 cap with %d dust" % [label, rec["dust"]])
	_check(rec["killer"] == killer_id, "%s: killer recorded as P%d" % [label, killer_id])

func _check_shapes_survive(label: String, target: ShipController) -> void:
	# Two physics frames: the death may land in idle time (direct damage) and
	# physics_frame resumes before the pool's own _physics_process update.
	await get_tree().physics_frame
	await get_tree().physics_frame
	var types := _death_arena.particle_pool.bird_types()
	var positions := _death_arena.particle_pool.bird_positions()
	var shapes := 0
	var moved := false
	for i in range(types.size()):
		if types[i] == ParticlePool.DEATH_BURST_TYPE:
			shapes += 1
			if positions[i].distance_to(target.position) > 0.5:
				moved = true
	_check(shapes >= ParticlePool.DEATH_BURST_COUNT - 10 and moved,
			"%s: %d of 100 shapes survive the next frame and move" % [label, shapes])

## Ordinary bullet on a 1000-shield ship: the control case, no dust in the pool
## before the hit (only the 150 hit puffs).
func _death_by_normal_bullet(label: String, shooter: ShipController,
		target: ShipController) -> void:
	_death_reset(arena, arena.ships)
	var center := _death_place(target, shooter)
	if center.x < 0.0:
		_check(false, "%s: no free spot" % label)
		return
	target.state.shield = 1000
	_death_watch = true
	_spawn_death_projectile(ProjectileController.Kind.NORMAL, shooter.player_id,
			target.position + _death_center_offset(target))
	await _wait_death(target, 10)
	_death_watch = false
	_check_death(label, target, shooter.player_id, 150)
	await _check_shapes_survive(label, target)

## Real bomb 2 (homing): the missile detonates on the target and its 100-bullet
## spray kills it; each hit leaves 150 dust puffs, filling the bird pool to 1500
## before the kill, so this is the case that used to lose the burst.
func _death_by_bomb2(label: String, shooter: ShipController,
		target: ShipController) -> void:
	_death_reset(arena, arena.ships)
	var center := _death_place(target, shooter)
	if center.x < 0.0:
		_check(false, "%s: no free spot" % label)
		return
	_death_watch = true
	_spawn_death_projectile(ProjectileController.Kind.HOMING, shooter.player_id,
			target.position + _death_center_offset(target))
	await _wait_death(target, 120)
	_death_watch = false
	# Enough spray hits landed to saturate the dust pool at 1500.
	_check_death(label, target, shooter.player_id, ParticlePool.MAX_BIRDS)
	await _check_shapes_survive(label, target)

func _death_burst_war() -> void:
	print("DEATH BURST ON KILL — WAR")
	await _death_by_normal_bullet("WAR normal P2", p1, p2)
	await _death_by_normal_bullet("WAR normal P1", p2, p1)
	await _death_by_bomb2("WAR bomb2 P2", p1, p2)
	await _death_by_bomb2("WAR bomb2 P1", p2, p1)

## GET: one ship, killed by its own bomb 2 (the missile is spawned on it).
func _death_burst_get() -> void:
	print("DEATH BURST ON KILL — GET")
	var get_arena := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	get_arena.current_level_id = 0
	get_arena.player_count = 1
	get_arena.layout = "single"
	get_arena.game_mode = MatchRulesService.Mode.GET
	get_tree().root.add_child(get_arena)
	await get_tree().process_frame
	await get_tree().physics_frame
	var ship: ShipController = get_arena.ships[0]
	_death_reset(get_arena, [ship])
	var center := _death_place(ship, null)
	if center.x < 0.0:
		_check(false, "GET bomb2: no free spot")
	else:
		_death_watch = true
		_spawn_death_projectile(ProjectileController.Kind.HOMING, ship.player_id,
				ship.position + _death_center_offset(ship))
		await _wait_death(ship, 120)
		_death_watch = false
		_check_death("GET bomb2", ship, ship.player_id, ParticlePool.MAX_BIRDS)
		await _check_shapes_survive("GET bomb2", ship)
	get_arena.queue_free()
	await get_tree().process_frame

## Pool already full of dust (1500) and direct lethal damage: FUN_004095c0 caps
## at 1700, so the 100 shapes still fit.
func _death_burst_saturated() -> void:
	print("DEATH BURST ON KILL — SATURATED POOL")
	_death_reset(arena, arena.ships)
	var center := _death_place(p2, p1)
	if center.x < 0.0:
		_check(false, "saturated: no free spot")
		return
	arena.particle_pool.emit_dust_puffs(center + Vector2(20, 20), ParticlePool.MAX_BIRDS)
	_death_watch = true
	p2.apply_damage(70000, Vector2.ZERO, p1.player_id)
	_death_watch = false
	_check_death("saturated + lethal hit", p2, p1.player_id, ParticlePool.MAX_BIRDS)
	await _check_shapes_survive("saturated", p2)

func _fire(ship: ShipController, gun: int) -> Array[ProjectileController]:
	_clear_projectiles()
	ship.state.selected_gun = gun
	ship.state.ammo_gun = ShipState.MAX_RESOURCE_VALUE
	ship.gun_cooldown = 0.0
	ship.position = Vector2(100, 100)
	ship.state.angle_degrees = 180.0
	ship.state.velocity = Vector2.ZERO
	ship._try_fire_gun()
	return _projectiles()

func _reset_special(ship: ShipController, special: int) -> void:
	_clear_projectiles()
	ship.state.selected_special = special
	ship.state.ammo_special = ShipState.MAX_RESOURCE_VALUE
	ship.special_cooldown = 0.0
	ship.position = Vector2(100, 100)
	ship.state.angle_degrees = 180.0
	ship.state.velocity = Vector2.ZERO

func _special_shots(ship: ShipController) -> Array[ProjectileController]:
	ship._try_fire_special()
	return _projectiles()

func _find_code(map: LevelMapService, code: int) -> Vector2i:
	for y in range(map.height):
		for x in range(map.width):
			if map.code_at(x, y) == code:
				return Vector2i(x, y)
	return Vector2i(-1, -1)

## A solid cell (0x80..0x83, not reactive 0x84) whose impact point (cell +
## (0.5, 0.5)) lies inside (inside_view true) or outside every current view
## rectangle, with three empty cells to its left so the bullet's pre-move
## position sits in open air: the terrain branch reads old_x/old_y and runs
## the dust spot search there.
func _find_solid_cell(inside_view: bool) -> Vector2i:
	var map := arena.level_map
	for y in range(map.height):
		for x in range(3, map.width):
			var code := map.code_at(x, y)
			if code < LevelMapService.CODE_SOLID or code > LevelMapService.CODE_PLATFORM_C:
				continue
			var impact := Vector2(float(x) + 0.5, float(y) + 0.5)
			if arena.view_rect_hit(impact) != inside_view:
				continue
			var open := true
			for dx in range(1, 4):
				if map.code_at(x - dx, y) != LevelMapService.CODE_EMPTY:
					open = false
			if open:
				return Vector2i(x, y)
	return Vector2i(-1, -1)

func _spawn_wave(at: Vector2):
	var wave = load("res://src/combat/views/projectile.tscn").instantiate()
	arena.world_root.add_child(wave)
	wave.setup(
		at, Vector2.ZERO, p1.player_id, ProjectileController.BULLET_DAMAGE,
		arena.level_map, ProjectileController.Kind.SHOCKWAVE
	)
	return wave

func _spawn_reactive_bullet(at: Vector2) -> void:
	var bullet = load("res://src/combat/views/projectile.tscn").instantiate()
	arena.world_root.add_child(bullet)
	# 288 px/s = 4.8 px per 60 Hz frame: from at.x (1.5 px left of the 0x84
	# cell) the first substep lands inside the reactive cell.
	bullet.setup(at, Vector2(288, 0), p1.player_id, 1200, arena.level_map)

func _clear_projectiles() -> void:
	for child in arena.world_root.get_children():
		if child is ProjectileController:
			child.free()

func _projectiles() -> Array[ProjectileController]:
	var result: Array[ProjectileController] = []
	for child in arena.world_root.get_children():
		if child is ProjectileController:
			result.append(child)
	return result
