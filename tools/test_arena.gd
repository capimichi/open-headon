extends Node

## Headless integration test for the arena and Phase 1 mechanics.

var failures := 0
var _sfx: Array[String] = []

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

func _count_birds(pool: ParticlePool, bird_type: int) -> int:
	var total := 0
	for entry in pool.bird_types():
		if entry == bird_type:
			total += 1
	return total

func _run() -> void:
	EventBus.play_sfx_requested.connect(func(name: String, _position: Vector2):
		_sfx.append(name))
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 8
	scene.player_count = 2
	scene.layout = "vertical"
	scene.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	print("LEVEL 08 / vertical")
	_check(scene.level_map != null, "logical map loaded")
	_check(scene.map_size == Vector2i(1056, 800), "map size 1056x800")
	_check(scene.ships.size() == 2, "two ships")
	_check(scene.viewports.size() == 2, "two viewports")
	_check(scene.viewports[0].size == Vector2i(308, 418), "P1 viewport 308x418")
	_check(scene.viewports[1].size == Vector2i(308, 418), "P2 viewport 308x418")
	var frame_layer := scene.get_node("FrameLayer") as CanvasLayer
	var hud_layer := scene.get_node("HudLayer") as CanvasLayer
	_check(frame_layer.get_child(0).texture.resource_path.ends_with("framev640.png"), "vertical bezel")
	_check(hud_layer.get_child(0).get_child_count() == 14, "vertical HUD has P1+P2 meters, labels and timers")
	# Regression: the vertical frame prints Shield/Gun on the top row and
	# Fuel/Special on the bottom row. Deplete each meter to check its slot.
	var hud := hud_layer.get_child(0) as OriginalBezelHudController
	hud._on_fuel_changed(1, 0, ShipState.MAX_RESOURCE_VALUE)
	hud._on_ammo_changed(1, 1, 0)
	hud._on_ammo_changed(1, 2, 0)
	var fuel_cover := hud.get_node("P1_FuelCover") as ColorRect
	var gun_cover := hud.get_node("P1_GunCover") as ColorRect
	var special_cover := hud.get_node("P1_SpecialCover") as ColorRect
	_check(fuel_cover.position == Vector2(18, 463), "vertical fuel bar sits bottom-left")
	_check(gun_cover.position == Vector2(119, 446), "vertical gun bar sits top-right")
	_check(special_cover.position == Vector2(119, 463), "vertical special bar sits bottom-right")
	_check(scene.world_root.get_node_or_null("Foreground") != null, "foreground layer built")

	# Drop onto the level 08 platform (top row y=756).
	var ship := scene.ships[0]
	ship.state.is_docked = false
	ship.state.angle_degrees = 180.0
	ship.position = Vector2(100, 600)
	ship.state.velocity = Vector2(0, 240)
	ship.view.update_orientation(ship.state.angle_step_index)
	await _frames(90)
	print("  drop result: pos=%s docked=%s alive=%s" % [ship.position, ship.state.is_docked, ship.state.is_alive])
	_check(ship.state.is_docked, "ship docks on level 08 platform")
	_check(ship.position.y <= 756.0 and ship.position.y >= 740.0, "ship rests on the platform surface")

	# Assisted docking: a 192-degree impact is nudged to 182 and snapped to
	# 180 by the original per-impact docking assist.
	ship.state.is_docked = false
	ship.state.angle_degrees = 192.0
	ship.position = Vector2(100, 600)
	ship.state.velocity = Vector2(0, 240)
	ship.view.update_orientation(ship.state.angle_step_index)
	await _frames(90)
	print("  assisted drop result: pos=%s angle=%.1f docked=%s" % [
		ship.position, ship.state.angle_degrees, ship.state.is_docked
	])
	_check(ship.state.is_docked, "docking assist snaps an oblique approach upright")
	_check(is_equal_approx(ship.state.angle_degrees, 180.0), "assisted docking ends at 180 degrees")

	# A clean landing still pays the speed term: FUN_0040b820 evaluates it at
	# 0x40bf0f, before the docked flag check at 0x40bf4f, so only the flat 4096
	# is waived. 3 units/tick onto the level 08 platform (top row y=756).
	ship.state.is_docked = false
	ship.state.angle_degrees = 180.0
	ship.docking_cooldown = 0.0
	ship.state.shield = 60000
	ship.position = Vector2(100, 748)
	ship.state.position = ship.position
	ship.state.velocity = Vector2(0, 216)
	ship.view.update_orientation(ship.state.angle_step_index)
	ship._sim_step(ShipPhysicsService.SIM_STEP)
	print("  landing result: shield=%d docked=%s" % [ship.state.shield, ship.state.is_docked])
	_check(ship.state.is_docked, "an upright platform landing docks")
	_check(ship.state.shield == 60000 - 36000,
			"a clean landing pays 12000 per speed unit and no flat 4096")

	# A tilted ship resting on a platform is not a clean docking: the original
	# only skips the platform damage when the docked flag (bee6) is set, so the
	# contact must cost shield and must not recharge.
	ship.state.is_docked = false
	ship.state.angle_degrees = 90.0
	ship.position = Vector2(100, 746)
	ship.state.velocity = Vector2(0, 30)
	ship.state.shield = ShipState.MAX_RESOURCE_VALUE
	ship.docking_cooldown = 0.0
	ship.view.update_orientation(ship.state.angle_step_index)
	await _frames(8)
	_check(not ship.state.is_docked, "tilted platform contact does not dock")
	_check(ship.state.shield < ShipState.MAX_RESOURCE_VALUE,
			"tilted platform contact costs shield")

	scene.set_layout("horizontal")
	await get_tree().process_frame
	print("HORIZONTAL")
	_check(scene.viewports.size() == 2, "two viewports")
	_check(scene.viewports[0].size == Vector2i(624, 215), "top viewport 624x215")
	_check(scene.viewports[1].size == Vector2i(624, 215), "bottom viewport 624x215")
	_check(frame_layer.get_child(0).texture.resource_path.ends_with("frameh640.png"), "horizontal bezel")

	scene.set_layout("single")
	await get_tree().process_frame
	print("SINGLE")
	_check(scene.viewports.size() == 1, "one viewport")
	_check(scene.viewports[0].size == Vector2i(624, 439), "single viewport 624x439")
	_check(frame_layer.get_child(0).texture.resource_path.ends_with("frames640.png"), "single bezel")

	scene.set_layout("vertical")
	scene.load_level(0)
	await get_tree().process_frame
	await get_tree().physics_frame
	print("LEVEL 00 / collision + water")
	_check(scene.map_size == Vector2i(1480, 677), "map size 1480x677")

	# Takeoff and gun fire.
	ship = scene.ships[0]
	_check(ship.state.is_docked, "ship starts docked")
	Input.action_press("p1_thrust")
	await _frames(15)
	Input.action_release("p1_thrust")
	_check(not ship.state.is_docked, "thrust takes off from the platform")
	var ammo_before := ship.state.ammo_gun
	Input.action_press("p1_gun")
	await _frames(3)
	Input.action_release("p1_gun")
	_check(ship.state.ammo_gun < ammo_before, "gun consumes ammo")
	_check(_has_projectile(scene.world_root), "projectile spawned")

	# The config's Left Shift is tracked outside InputMap (Godot matches any
	# Shift), so verify the ShipController path too.
	await _frames(6)
	var ammo_shift := ship.state.ammo_gun
	KeyboardStateService.handle_event(_shift_event(KEY_LOCATION_LEFT, true))
	await _frames(3)
	KeyboardStateService.handle_event(_shift_event(KEY_LOCATION_LEFT, false))
	KeyboardStateService.reset()
	_check(ship.state.ammo_gun < ammo_shift, "Left Shift fires the P1 gun")

	# Fall onto solid terrain at x=121, top y=118.
	ship = scene.ships[0]
	ship.state.is_docked = false
	ship.state.angle_degrees = 180.0
	ship.position = Vector2(121, 88)
	ship.state.velocity = Vector2(0, 240)
	ship.view.update_orientation(ship.state.angle_step_index)
	await _frames(60)
	var mask_hits_solid := false
	for offset in ship.view.get_collision_offsets():
		var cell := Vector2i(floori(ship.position.x + offset.x), floori(ship.position.y + offset.y))
		if scene.level_map.is_solid_at(cell.x, cell.y):
			mask_hits_solid = true
			break
	print("  solid result: pos=%s vel=%s" % [ship.position, ship.state.velocity])
	_check(not mask_hits_solid, "ship mask does not penetrate solid terrain")
	_check(ship.position.y < 118.0, "ship did not tunnel through the terrain")

	# FUN_0040b820 wall damage: the impact leaves shield below maximum, and a
	# resting contact costs a flat 4096 per frame, plus 12000 per dt unit of
	# the fastest velocity component.
	_check(ship.state.shield < ShipState.MAX_RESOURCE_VALUE, "solid impact drains shield")
	ship.state.shield = 60000
	ship._on_impact(Vector2(24, 0), LevelMapService.CODE_SOLID)
	_check(ship.state.shield == 60000 - 4096, "resting on solid drains 4096 per frame")
	ship._on_impact(Vector2(0, 72), LevelMapService.CODE_SOLID)
	_check(ship.state.shield == 60000 - 4096 - 16096,
			"wall impact adds 12000 per dt unit of speed")

	# FUN_0040b820 impact effects (0x40be3b-0x40bec8): a hit above 0.5
	# units/tick bursts 25 type-0x14 dust puffs and adds shipHit1 on a wall;
	# below that a wall still plays shipHit2 only, and a slow platform touch is
	# completely silent.
	_sfx.clear()
	var birds_pre := scene.particle_pool.bird_count()
	ship.state.shield = ShipState.MAX_RESOURCE_VALUE
	ship._on_impact(Vector2(0, 72), LevelMapService.CODE_SOLID)
	_check(scene.particle_pool.bird_count() == birds_pre + 25,
			"a fast wall hit bursts 25 dust puffs")
	_check(_sfx == ["shipHit2", "shipHit1"], "a fast wall hit plays shipHit2 + shipHit1")
	_sfx.clear()
	ship._on_impact(Vector2(24, 0), LevelMapService.CODE_SOLID)
	_check(_sfx == ["shipHit2"], "a slow wall hit plays shipHit2 only")
	_sfx.clear()
	ship._on_impact(Vector2(0, 5), LevelMapService.CODE_PLATFORM_A)
	_check(_sfx.is_empty(), "a slow platform touch is silent")
	_check(scene.particle_pool.bird_count() == birds_pre + 25,
			"a slow platform touch emits no dust")
	# Above 0.5 units the original plays shipHitPLatform twice (0x40be3b and
	# again in the shared dust block) and bursts the same 25 puffs.
	_sfx.clear()
	ship._on_impact(Vector2(0, 72), LevelMapService.CODE_PLATFORM_A)
	_check(_sfx == ["shipHitPLatform", "shipHitPLatform"],
			"a fast platform hit plays shipHitPLatform twice")
	_check(scene.particle_pool.bird_count() == birds_pre + 50,
			"a fast platform hit bursts 25 dust puffs")

	# Water cells 0x01 at (948, 615..626): ship center must be 8 px above water.
	ship.state.is_docked = false
	ship.position = Vector2(948, 613)
	ship.state.velocity = Vector2.ZERO
	ship.state.angle_degrees = 180.0
	ship.view.update_orientation(ship.state.angle_step_index)
	await _frames(2)
	print("  water result: in_water=%s bubbles=%d pos=%s" % [
		ship.state.is_in_water, scene.particle_pool.bubble_count(), ship.position
	])
	_check(ship.state.is_in_water, "water detected at x, y+8")
	# Thrust exhaust lands on water (puffs at y+6..y+10, all 0x01), so the
	# original begins the bubble branch instead of spawning exhaust.
	Input.action_press("p1_thrust")
	await _frames(2)
	Input.action_release("p1_thrust")
	_check(scene.particle_pool.bubble_count() > 0, "bubbles emitted underwater")

	# FUN_0040b820 water branch: be38 arms to 127 + dt while in water and the
	# first dry frame (be38 == 127) plays outOfWater, then the ship sheds
	# bubble pops (type 0x12) with probability be38/128 per frame for ~1.76 s.
	_check(ship.water_timer > 120.0, "the water timer arms while in water")
	_sfx.clear()
	var pops_before := _count_birds(scene.particle_pool, ParticlePool.BIRD_POP)
	ship.position = Vector2(948, 585)
	ship.state.position = ship.position
	await _frames(2)
	print("  trail result: timer=%.2f water=%s pops=%d pre=%d" % [
		ship.water_timer, ship.state.is_in_water,
		_count_birds(scene.particle_pool, ParticlePool.BIRD_POP), pops_before
	])
	_check(ship.water_timer > 0.0 and not ship.state.is_in_water,
			"leaving the water keeps the trail timer running")
	_check(_count_birds(scene.particle_pool, ParticlePool.BIRD_POP) > pops_before,
			"leaving the water sheds bubble pops")
	_check(_sfx.has("outOfWater"), "the first dry frame plays outOfWater")

	# Reactive material: one projectile impact must register in the global counter.
	var reactive_cell := _find_code(scene.level_map, LevelMapService.CODE_REACTIVE)
	if reactive_cell.x >= 0:
		ship.position = Vector2(100, 100)
		var projectile = load("res://src/combat/views/projectile.tscn").instantiate()
		scene.world_root.add_child(projectile)
		projectile.setup(Vector2(reactive_cell.x + 0.5, reactive_cell.y + 0.5), Vector2.ZERO, 1, 1200, scene.level_map)
		await get_tree().physics_frame
		print("  reactive result: hits=%d" % scene.level_map.reactive_hits)
		_check(scene.level_map.reactive_hits >= 1, "reactive impact registered")
	else:
		_check(false, "reactive cell found")

	# Destruction and respawn (GET: no life is consumed).
	var lives_before := ship.state.lives
	scene.particle_pool.clear()
	ship.apply_damage(70000, Vector2.ZERO, 2)
	_check(not ship.state.is_alive, "ship destroyed at zero shield")
	_check(scene.particle_pool.bird_count() == ParticlePool.DEATH_BURST_COUNT,
			"death emits the 100-particle explosion burst")
	await get_tree().process_frame
	_check(scene.world_root.get_node_or_null("Explosion") != null,
			"death spawns the explosion flash")
	_check(ship.state.lives == lives_before, "GET destruction does not consume a life")
	await _frames(155)
	_check(ship.state.is_alive, "ship respawned after the timer")
	_check(ship.state.is_docked, "ship respawns docked")

	# Explosion visual path (reactive threshold / shockwave).
	EventBus.explosion_occurred.emit(Vector2(100, 100), 40.0)
	await get_tree().process_frame
	_check(scene.world_root.get_node_or_null("Explosion") != null, "explosion effect spawned")

	scene.queue_free()
	await get_tree().process_frame

func _shift_event(location: int, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = KEY_SHIFT
	event.location = location
	event.pressed = pressed
	return event

func _has_projectile(root: Node) -> bool:
	for child in root.get_children():
		if child is ProjectileController:
			return true
	return false

func _find_code(map: LevelMapService, code: int) -> Vector2i:
	for y in range(map.height):
		for x in range(map.width):
			if map.code_at(x, y) == code:
				return Vector2i(x, y)
	return Vector2i(-1, -1)
