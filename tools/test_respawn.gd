extends Node

## Respawn regression: a dead ship must reappear docked on a real platform,
## at the platform centre (top row - 8 px), with the platform code stored so the
## recharge works, and away from the other ship when another base is free.

var failures := 0

func _ready() -> void:
	await get_tree().process_frame
	for level_id in range(10):
		await _test_level(level_id, 1)
		await _test_level(level_id, 2)
	await _test_timing()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

## FUN_0040b820: the death timer is 180 dt units (150 frames = 2.5 s at 60 Hz)
## and the ship must come back on a platform through the normal countdown, not
## only when _try_respawn() is called directly.
func _test_timing() -> void:
	print("RESPAWN TIMING")
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 0
	scene.player_count = 1
	scene.layout = "single"
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	var ship: ShipController = scene.ships[0]
	ship._destroy_ship(0)
	_check(not ship.state.is_alive, "destroyed ship is dead")
	_check(is_equal_approx(ship.state.respawn_timer, 2.5),
		"death timer is 180 dt units (2.5 s)")

	for _i in range(120):
		await get_tree().physics_frame
	_check(not ship.state.is_alive, "still dead after 2.0 s")

	var frames := 0
	while not ship.state.is_alive and frames < 120:
		await get_tree().physics_frame
		frames += 1
	_check(ship.state.is_alive, "respawned through the timer")
	_check(frames >= 28 and frames <= 40, "respawn happens ~2.5 s after death")
	var top := scene.level_map.platform_top_below(int(ship.position.x), int(ship.position.y) + 2, 20)
	_check(top >= 0, "timed respawn lands on a platform")
	_check(ship.state.is_docked, "timed respawn is docked")

	scene.queue_free()
	await get_tree().process_frame

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _test_level(level_id: int, players: int) -> void:
	print("RESPAWN level %d p%d" % [level_id, players])
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = level_id
	scene.player_count = players
	scene.layout = "single" if players == 1 else "vertical"
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	var ship: ShipController = scene.ships[scene.ships.size() - 1]
	var other: ShipController = scene.ships[0] if players > 1 else null
	var base_count := _base_count(scene)
	var previous := Vector2.INF

	# The initial spawn is a platform base too and must already recharge.
	var initial_top := scene.level_map.platform_top_below(
		int(ship.position.x), int(ship.position.y) + 2, 20)
	_check(initial_top >= 0, "initial spawn sits on a platform")
	_check(LevelMapService.is_platform_code(ship.state.docked_platform_code),
		"initial dock stores the platform code")

	for i in range(6):
		ship.state.is_alive = false
		ship.state.respawn_timer = 0.0
		ship._try_respawn()
		await get_tree().physics_frame

		var at := ship.position
		var top := scene.level_map.platform_top_below(
			int(at.x), int(at.y) + 2, 20)
		_check(top >= 0, "respawn %d lands on a platform" % i)
		_check(ship.state.is_docked, "respawn %d is docked" % i)
		_check(LevelMapService.is_platform_code(ship.state.docked_platform_code),
			"respawn %d stores the platform code" % i)
		_check(is_equal_approx(at.y, float(top) - ShipController.DOCK_SNAP_OFFSET),
			"respawn %d sits 8 px above the top row" % i)
		_check(not _solid_overlap(scene, ship, at),
			"respawn %d mask does not overlap solid cells" % i)
		_check(_is_on_centre(scene, at, top),
			"respawn %d uses the platform centre" % i)
		if other != null and other.state.is_alive:
			_check(at.distance_to(other.position) >= 48.0,
				"respawn %d is away from the other ship" % i)
		if i > 0 and previous != Vector2.INF and base_count > 1 \
				and (other == null or not other.state.is_alive):
			_check(previous.distance_to(at) > 1.0,
				"respawn %d avoids the base used last" % i)
		previous = at

	scene.queue_free()
	await get_tree().process_frame

func _solid_overlap(scene: ArenaController, ship: ShipController, at: Vector2) -> bool:
	for offset in ship.view.get_collision_offsets():
		if LevelMapService.is_solid_code(scene.level_map.code_at(
				int(at.x + offset.x), int(at.y + offset.y))):
			return true
	return false

func _is_on_centre(scene: ArenaController, at: Vector2, top: int) -> bool:
	for plat in scene.platforms:
		if int(plat["y"]) != top:
			continue
		if at.x < float(plat["x_start"]) or at.x > float(plat["x_end"]):
			continue
		var centre := (float(plat["x_start"]) + float(plat["x_end"])) * 0.5
		return absf(at.x - centre) <= 8.0
	return false

## Counts the 0x81 bases the original scans (FUN_00411640).
func _base_count(scene: ArenaController) -> int:
	var count := 0
	for plat in scene.level_map.find_platforms():
		var centre_x := int((float(plat["x_start"]) + float(plat["x_end"])) * 0.5)
		if scene.level_map.code_at(centre_x, int(plat["y"])) \
				== LevelMapService.CODE_PLATFORM_A:
			count += 1
	return count
