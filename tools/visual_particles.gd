extends Node

## Renders the Phase 3.2 thrust exhaust (air) and bubbles (water) and saves
## screenshots for the on-screen check.

func _ready() -> void:
	await get_tree().process_frame
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 0
	scene.player_count = 1
	scene.layout = "single"
	get_tree().root.add_child(scene)
	await _settle()
	var ship: ShipController = scene.ships[0]
	ship.state.is_docked = false
	ship.state.is_alive = true
	ship.state.fuel = ShipState.MAX_RESOURCE_VALUE
	ship.state.angle_degrees = 180.0
	ship.state.velocity = Vector2.ZERO
	var air_spot: Variant = scene.level_map.find_free_spot(80, 80)
	if air_spot == null:
		air_spot = Vector2(300, 300)
	ship.position = air_spot
	ship.view.update_orientation(ship.state.angle_step_index)
	Input.action_press("p1_thrust")
	for _i in range(24):
		await get_tree().physics_frame
	print("air: alive=%s pos=%s exhaust=%d birds=%d" % [
		ship.state.is_alive, ship.position,
		scene.particle_pool.exhaust_count(), scene.particle_pool.bird_count()
	])
	await _settle()
	await _save("res://tools/shot_particles_air.png")
	Input.action_release("p1_thrust")

	ship.position = Vector2(948, 613)
	ship.state.velocity = Vector2.ZERO
	ship.state.is_docked = false
	ship.state.is_alive = true
	ship.state.shield = ShipState.MAX_RESOURCE_VALUE
	ship.state.fuel = ShipState.MAX_RESOURCE_VALUE
	await _settle()
	Input.action_press("p1_thrust")
	for _i in range(16):
		await get_tree().physics_frame
	print("water: pos=%s in_water=%s exhaust=%d bubbles=%d" % [
		ship.position, ship.state.is_in_water,
		scene.particle_pool.exhaust_count(), scene.particle_pool.bubble_count()
	])
	await _settle()
	print("after settle: exhaust=%d bubbles=%d" % [
		scene.particle_pool.exhaust_count(), scene.particle_pool.bubble_count()
	])
	await _save("res://tools/shot_particles_water.png")
	Input.action_release("p1_thrust")

	# Water splash: droplets in water plus the pop pixels above the surface.
	scene.particle_pool.clear()
	scene.particle_pool.emit_splash(Vector2(948, 618), 40)
	scene.particle_pool.emit_splash(Vector2(948, 614), 20)
	for _i in range(2):
		await get_tree().physics_frame
	await _settle()
	await _save("res://tools/shot_splash.png")

	# One Gun 1 bullet: the original blits a single pixel.
	ship.position = air_spot
	ship.state.is_alive = true
	ship.state.is_docked = false
	ship.state.shield = ShipState.MAX_RESOURCE_VALUE
	ship.state.velocity = Vector2.ZERO
	ship.state.angle_degrees = 180.0
	ship.state.selected_gun = 1
	ship.state.ammo_gun = ShipState.MAX_RESOURCE_VALUE
	ship.gun_cooldown = 0.0
	await _settle()
	ship._try_fire_gun()
	await get_tree().physics_frame
	await get_tree().physics_frame
	await _settle()
	await _save("res://tools/shot_bullet.png")

	# Fragmentation bomb: the 250-puff cloud plus its 250 shard bullets.
	scene.particle_pool.clear()
	ship.state.selected_special = 1
	ship.state.ammo_special = ShipState.MAX_RESOURCE_VALUE
	ship.special_cooldown = 0.0
	ship._try_fire_special()
	for _i in range(3):
		await get_tree().physics_frame
	await _settle()
	await _save("res://tools/shot_shrapnel.png")

	# Ship death burst: 100 type-0x15 shapes (2x2 blocks, pluses and the mixed
	# 5-px row) in the player's two-tone colours, plus dust as they hit terrain.
	scene.particle_pool.clear()
	ship.position = air_spot
	ship.state.velocity = Vector2.ZERO
	ship.state.is_docked = false
	ship.state.is_alive = true
	ship.state.shield = 0
	ship.apply_damage(1, Vector2.ZERO, 2)
	for _i in range(8):
		await get_tree().physics_frame
	print("death burst: birds=%d exhaust=%d" % [
		scene.particle_pool.bird_count(), scene.particle_pool.exhaust_count()
	])
	await _settle()
	await _save("res://tools/shot_death_burst.png")
	get_tree().quit(0)

func _settle() -> void:
	for _i in range(6):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _save(path: String) -> void:
	var image := get_viewport().get_texture().get_image()
	image.save_png(path)
	print("saved ", path, " ", image.get_size())
