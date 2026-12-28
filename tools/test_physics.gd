extends SceneTree

## Verifies the fixed-step kinematics against a direct transcription of the
## original per-frame arithmetic (dt = 1.2 at 60 Hz).

func _init() -> void:
	var failures := 0
	var state := ShipState.new()
	state.is_alive = true
	state.is_docked = false
	state.angle_degrees = 90.0 # thrust to the right
	state.fuel = ShipState.MAX_RESOURCE_VALUE

	var pos := Vector2.ZERO
	var expected_pos := Vector2.ZERO
	var expected_v := Vector2.ZERO
	var step := 1.0 / 60.0

	for _i in range(60):
		var move_velocity := ShipPhysicsService.build_move_velocity(state, true, step)
		pos += move_velocity * step
		ShipPhysicsService.apply_post_move_forces(state, false, step)

		# Original units: units/tick. thrust 0.04*1.2, friction 0.988, gravity
		# 0.0096; the position advances by dt * v = 1.2 * v px and one unit is
		# 1.2 px per frame = 72 px/s.
		expected_v.x += 0.04 * 1.2
		expected_pos += expected_v * 1.2
		expected_v *= 1.0 - 0.01 * 1.2
		expected_v.y += 0.008 * 1.2

	var expected_state_v := expected_v * 72.0
	var pos_error := pos.distance_to(expected_pos)
	var vel_error := state.velocity.distance_to(expected_state_v)
	print("pos=%s expected=%s error=%.8f" % [pos, expected_pos, pos_error])
	print("vel=%s expected=%s error=%.8f" % [state.velocity, expected_state_v, vel_error])
	if pos_error > 1e-4 or vel_error > 1e-4:
		failures += 1
	# The 1.1a binary has no speed clamp: 5 s of thrust reach the ~286 px/s
	# terminal (plus the 57.6 px/s fall), far above the old 240 px/s limit.
	var long_run := ShipState.new()
	long_run.is_alive = true
	long_run.is_docked = false
	long_run.angle_degrees = 90.0 # straight right, gravity adds to the speed
	long_run.fuel = ShipState.MAX_RESOURCE_VALUE
	for _i in range(300):
		ShipPhysicsService.build_move_velocity(long_run, true, step)
		ShipPhysicsService.apply_post_move_forces(long_run, false, step)
	print("speed after 5 s of thrust = %.2f px/s" % long_run.velocity.length())
	if long_run.velocity.length() <= 240.0:
		print("FAIL: thrust is clamped at 240 px/s")
		failures += 1
	if not is_equal_approx(ShipPhysicsService.THRUST, 207.36) \
			or not is_equal_approx(ShipPhysicsService.GRAVITY, 41.472):
		print("FAIL: thrust/gravity constants are not the 72 px/s-per-unit values")
		failures += 1

	# Rotation is 3 * dt = 3.6 degrees per frame, 216 deg/s.
	var rotating := ShipState.new()
	rotating.angle_degrees = 180.0
	for _i in range(60):
		rotating.rotate_left_continuous(step)
	print("rotation after 1s = %.3f (expected 36.0)" % rotating.angle_degrees)
	if absf(rotating.angle_degrees - 36.0) > 1e-4:
		failures += 1

	# Collision response is -0.5 on both components.
	var bounced := ShipPhysicsService.bounce_velocity(Vector2(100, -40))
	print("bounce = %s (expected (-50, 20))" % bounced)
	if bounced != Vector2(-50, 20):
		failures += 1

	# 0x420640: a platform hit keeps half the x velocity (zeroed below 0.5
	# units = 36 px/s) while y keeps the -0.5 bounce.
	var plat_fast := ShipPhysicsService.platform_bounce_velocity(Vector2(100, 50))
	var plat_slow := ShipPhysicsService.platform_bounce_velocity(Vector2(20, -10))
	print("platform bounce = %s / %s (expected (50, -25) / (0, 5))" % [
		plat_fast, plat_slow
	])
	if plat_fast != Vector2(50, -25) or plat_slow != Vector2(0, 5):
		failures += 1

	# 0x4205e8 = 20 units/tick of fuel: ftol(dt * 20 * 1) = 24 per 60 Hz frame.
	var fuelled := ShipState.new()
	fuelled.is_alive = true
	fuelled.angle_degrees = 270.0
	fuelled.fuel = ShipState.MAX_RESOURCE_VALUE
	fuelled.velocity = Vector2.ZERO
	for _i in range(60):
		ShipPhysicsService.build_move_velocity(fuelled, true, step)
		ShipPhysicsService.apply_post_move_forces(fuelled, false, step)
	print("fuel after 1 s of thrust = %d (expected %d)" % [
		fuelled.fuel, ShipState.MAX_RESOURCE_VALUE - 1440
	])
	if fuelled.fuel != ShipState.MAX_RESOURCE_VALUE - 1440:
		failures += 1

	# Out of control (|flag| > 1.0): the engine adds 2.5 to the amount with no
	# key held, so the ship accelerates by itself and burns ftol(dt * 20 * 2.5)
	# = 60 fuel per frame (84 with the key, amount 3.5). The quiet flag
	# (exactly 1.0) thrusts nothing.
	var runaway := ShipState.new()
	runaway.is_alive = true
	runaway.angle_degrees = 90.0
	runaway.fuel = ShipState.MAX_RESOURCE_VALUE
	var calm := ShipState.new()
	calm.is_alive = true
	calm.angle_degrees = 90.0
	calm.fuel = ShipState.MAX_RESOURCE_VALUE
	for _i in range(10):
		ShipPhysicsService.build_move_velocity(runaway, false, step, 20.0)
		ShipPhysicsService.build_move_velocity(calm, false, step, 1.0)
	print("runaway vel=%s fuel=%d; calm vel=%s fuel=%d" % [
		runaway.velocity, runaway.fuel, calm.velocity, calm.fuel
	])
	if runaway.velocity.x <= 0.0 or runaway.fuel != ShipState.MAX_RESOURCE_VALUE - 600:
		failures += 1
	if calm.velocity != Vector2.ZERO or calm.fuel != ShipState.MAX_RESOURCE_VALUE:
		failures += 1

	# Water stacks its damping on top of the air drag (0.988 * 0.94 per 60 Hz
	# frame), it does not replace it: 100 px/s -> 92.872, not 94.
	var wet := ShipState.new()
	wet.is_alive = true
	wet.velocity = Vector2(100, 0)
	ShipPhysicsService.apply_post_move_forces(wet, true, step)
	print("water drag x = %.5f (expected 92.872)" % wet.velocity.x)
	if absf(wet.velocity.x - 92.872) > 0.001:
		failures += 1

	# Docked recharge: 200 * dt = 240 per 60 Hz frame. 0x81/0x82 refill gun and
	# special too; 0x83 refills only shield and fuel.
	var dock_a := ShipState.new()
	dock_a.is_docked = true
	dock_a.docked_platform_code = LevelMapService.CODE_PLATFORM_A
	dock_a.shield = 0
	dock_a.fuel = 0
	dock_a.ammo_gun = 0
	dock_a.ammo_special = 0
	ShipPhysicsService.process_docking(dock_a, step)
	print("dock 0x81 recharge: s=%d f=%d g=%d x=%d (expected 240 each)" % [
		dock_a.shield, dock_a.fuel, dock_a.ammo_gun, dock_a.ammo_special
	])
	if dock_a.shield != 240 or dock_a.fuel != 240 \
			or dock_a.ammo_gun != 240 or dock_a.ammo_special != 240:
		failures += 1
	var dock_c := ShipState.new()
	dock_c.is_docked = true
	dock_c.docked_platform_code = LevelMapService.CODE_PLATFORM_C
	dock_c.shield = 0
	dock_c.fuel = 0
	dock_c.ammo_gun = 0
	dock_c.ammo_special = 0
	ShipPhysicsService.process_docking(dock_c, step)
	print("dock 0x83 recharge: s=%d f=%d g=%d x=%d (expected 240/240/0/0)" % [
		dock_c.shield, dock_c.fuel, dock_c.ammo_gun, dock_c.ammo_special
	])
	if dock_c.shield != 240 or dock_c.fuel != 240 \
			or dock_c.ammo_gun != 0 or dock_c.ammo_special != 0:
		failures += 1

	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)
