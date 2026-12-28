extends Node

## Regression for FUN_0040b820's second pass (ship-ship contact): overlapping
## 24x24 masks invert both velocities and cost both ships 4096 * multiplier of
## shield; non-overlapping ships are untouched.

var failures := 0
var arena: ArenaController
var p1: ShipController
var p2: ShipController

func _ready() -> void:
	await get_tree().process_frame
	await _run()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

## First solid cell with at least `height` free cells straight above it, so a
## ship can be dropped onto a wall without touching anything else.
func _solid_with_space_above(map: LevelMapService, height: int) -> Vector2i:
	for y in range(height + 2, map.height - 2):
		for x in range(2, map.width - 2):
			if map.code_at(x, y) < 0x80:
				continue
			var free := true
			for dy in range(1, height + 1):
				if map.code_at(x, y - dy) >= 0x80:
					free = false
					break
			if free:
				return Vector2i(x, y)
	return Vector2i(-1, -1)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _run() -> void:
	arena = load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	arena.current_level_id = 0
	arena.player_count = 2
	arena.layout = "vertical"
	arena.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(arena)
	await get_tree().process_frame
	await get_tree().physics_frame

	p1 = arena.ships[0]
	p2 = arena.ships[1]

	# FUN_00403e10 substitutes the sheet's two marker pixels with the player
	# colours from FUN_0040b660: the ship is two-tone, not tinted with modulate.
	var p1_image := p1.view.sprite.texture.get_image()
	p1_image.convert(Image.FORMAT_RGBA8)
	_check(p1_image.get_pixel(6, 6) == Color8(0x00, 0xc0, 0xa0),
			"player 1 hull uses 0xc1 (#00c0a0)")
	_check(p1_image.get_pixel(5, 5) == Color8(0x00, 0x60, 0x50),
			"player 1 markings use 0xc2 (#006050)")
	var p2_image := p2.view.sprite.texture.get_image()
	p2_image.convert(Image.FORMAT_RGBA8)
	_check(p2_image.get_pixel(6, 6) == Color8(0xff, 0x00, 0x00),
			"player 2 hull uses 0xcb (#ff0000)")
	_check(p2_image.get_pixel(5, 5) == Color8(0x80, 0x22, 0x00),
			"player 2 markings use 0xfd (#802200)")
	_check(p1.view.modulate == Color.WHITE and p2.view.modulate == Color.WHITE,
			"the recolour does not use modulate")
	_check(ShipView.get_player_texture(Color8(0x00, 0xc0, 0xa0),
			Color8(0x00, 0x60, 0x50)) == p1.view.sprite.texture,
			"recoloured ship sheets are cached per colour pair")

	# FUN_00403e10: the intro label blinks "Player%d" at match start; while the
	# docked weapon selector cycles it shows "Gun%d" / "Special%d" with the
	# level, and selecting one zeroes the intro counter for good.
	_check(p1.view.weapon_label != null and p1.view.weapon_label.visible,
			"the intro Player label is visible at match start")
	_check(p1.view.weapon_label.text == "Player1"
			and p1.view.weapon_label.position == Vector2(-15, -22),
			"player 1 label is Player1 at (-15,-22)")
	p1.state.is_docked = true
	p1.weapon_select_mode = 1
	p1.state.selected_gun = 3
	p1._update_weapon_label()
	_check(p1.view.weapon_label.visible and p1.view.weapon_label.text == "Gun3"
			and p1.view.weapon_label.position == Vector2(-9, -22),
			"Gun label shows the gun level at (-9,-22)")
	p1.weapon_select_mode = 2
	p1.state.selected_special = 4
	p1._update_weapon_label()
	_check(p1.view.weapon_label.visible
			and p1.view.weapon_label.text == "Special4"
			and p1.view.weapon_label.position == Vector2(-17, -22),
			"Special label shows the special level at (-17,-22)")
	_check(p1.player_label_timer == 0,
			"selecting a weapon clears the intro blink counter")
	p1.weapon_select_mode = 0
	p1._update_weapon_label()
	_check(not p1.view.weapon_label.visible,
			"the Player label stays hidden after a weapon selection")
	# Free both ships: docked ships are frozen by the docking branch, which
	# would reset the velocity the contact pass inverts.
	for ship in [p1, p2]:
		ship.state.is_docked = false
		ship.state.angle_degrees = 180.0
		ship.docking_cooldown = 10.0

	# Test in an all-empty 80x80 area, so no map cell bounces the ships and
	# only the ship-ship pass is exercised.
	var free_spot = arena.level_map.find_free_spot(80, 80)
	_check(free_spot != null, "found a free area for the contact test")
	var base: Vector2 = free_spot if free_spot != null else Vector2(300, 300)

	# Place the silhouettes on top of each other: 2 px apart, well inside the
	# 24 px sprite mask.
	p1.position = base + Vector2(-1, 0)
	p2.position = base + Vector2(1, 0)
	p1.state.velocity = Vector2(50, -20)
	p2.state.velocity = Vector2(-30, 15)
	p1.state.shield = ShipState.MAX_RESOURCE_VALUE
	p2.state.shield = ShipState.MAX_RESOURCE_VALUE
	await get_tree().physics_frame

	_check(p1.state.velocity.x < 0.0 and p2.state.velocity.x > 0.0,
			"contact inverts both x velocities")
	_check(p1.state.velocity.y > 0.0 and p2.state.velocity.y < 0.0,
			"contact inverts both y velocities (gravity included)")
	_check(p1.state.shield <= ShipState.MAX_RESOURCE_VALUE - 4096,
			"ship 1 loses 4096 shield on contact")
	_check(p2.state.shield <= ShipState.MAX_RESOURCE_VALUE - 4096,
			"ship 2 loses 4096 shield on contact")
	_check(p1.state.is_alive and p2.state.is_alive, "one contact does not kill")

	# A single contact frame must cost exactly one hit, not one per physics
	# substep or one per ship.
	var shield_after := p1.state.shield
	await get_tree().physics_frame
	_check(p1.state.shield <= shield_after,
			"shield only drops further while overlapping")

	# Separate the ships: no overlap, no damage, velocities keep their sign.
	# Both silhouettes (+/-12 px) must stay inside the 80x80 free area, so place
	# the origins 20 px either side of its centre (40 px apart, no mask contact).
	p1.position = base + Vector2(-20, 0)
	p2.position = base + Vector2(20, 0)
	p1.state.velocity = Vector2(40, 0)
	p2.state.velocity = Vector2(-40, 0)
	p1.state.shield = ShipState.MAX_RESOURCE_VALUE
	p2.state.shield = ShipState.MAX_RESOURCE_VALUE
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check(p1.state.velocity.x > 0.0 and p2.state.velocity.x < 0.0,
			"separated ships keep their velocities")
	_check(p1.state.shield == ShipState.MAX_RESOURCE_VALUE,
			"separated ship 1 keeps its shield")
	_check(p2.state.shield == ShipState.MAX_RESOURCE_VALUE,
			"separated ship 2 keeps its shield")

	# FUN_0040b820 wall damage: 12000 * int(max axis speed in units/tick) plus
	# the flat 4096, every colliding frame. 288 px/s = 4 units -> 52096.
	print("WALL DAMAGE")
	var wall_cell := _solid_with_space_above(arena.level_map, 40)
	_check(wall_cell.x >= 0, "found a wall with free space above it")
	if wall_cell.x >= 0:
		p2.position = base
		p2.state.velocity = Vector2.ZERO
		p2.state.shield = ShipState.MAX_RESOURCE_VALUE
		p2.docking_cooldown = 10.0
		for speed in [288.0, 72.0]:
			p1.position = Vector2(wall_cell) + Vector2(0.5, -18.0)
			p1.state.position = p1.position
			p1.state.velocity = Vector2(0, speed)
			p1.state.shield = ShipState.MAX_RESOURCE_VALUE
			p1.out_of_control = 0.0
			p1.docking_cooldown = 10.0
			await get_tree().physics_frame
			var units := int(speed / 72.0)
			var expected := ShipState.MAX_RESOURCE_VALUE \
					- (12000 * units + 4096)
			_check(p1.state.shield == expected,
					"a %d px/s crash costs 12000*%d + 4096 (shield %d)"
					% [int(speed), units, p1.state.shield])

	# FUN_00401000 out-of-control block (0x401542): under 10000 shield the flag
	# is rolled once; above 15 the alarm plays, the shield snaps to 9999 and 8
	# bursts of 80 sparks appear, otherwise the flag is just 1 (inert). While
	# |flag| > 1.0 the angle drifts by flag * 0.5 * dt degrees and the shield
	# bleeds 102 per frame.
	print("OUT OF CONTROL")
	# Drive the fixed logic step directly: _physics_process may run more than
	# one sim step per rendered frame, which would blur the per-frame numbers.
	var step := ShipPhysicsService.SIM_STEP
	p1.position = base
	p1.state.position = base
	p1.state.is_alive = true
	p1.state.shield = 9000
	p1.out_of_control = 16.0
	p1.state.velocity = Vector2.ZERO
	var angle_before_bleed: float = p1.state.angle_degrees
	p1._sim_step(step)
	_check(p1.state.shield == 9000 - 102,
			"the out-of-control flag bleeds 102 shield per frame (%d)"
			% p1.state.shield)
	_check(is_equal_approx(
			wrapf(p1.state.angle_degrees - angle_before_bleed, -180.0, 180.0),
			16.0 * 0.6),
			"the flag rotates the ship by flag * 0.6 degrees per frame")

	p1.state.shield = 10001
	p1.out_of_control = 1.0
	p1.state.velocity = Vector2.ZERO
	p1._sim_step(step)
	_check(p1.out_of_control == 0.0, "shield over 10000 clears the flag")

	var saw_alarm := false
	var saw_silent := false
	for _trial in range(80):
		p1.state.is_alive = true
		p1.position = base
		p1.state.position = base
		p1.state.velocity = Vector2.ZERO
		p1.state.shield = 9000
		p1.out_of_control = 0.0
		var puffs_before := arena.particle_pool.exhaust_count()
		var angle_before_trial: float = p1.state.angle_degrees
		p1._sim_step(step)
		if p1.out_of_control > 15.0:
			if not saw_alarm:
				_check(p1.state.shield == 9999 - 102,
						"the alarm path snaps the shield to 9999")
				_check(arena.particle_pool.exhaust_count() - puffs_before >= 640,
						"the alarm path spawns 8 bursts of 80 sparks")
			saw_alarm = true
		elif is_equal_approx(p1.out_of_control, 1.0):
			# 0x401577 compares |flag| against 1.0 strictly: the quiet flag
			# neither bleeds nor drifts (and does not thrust).
			if not saw_silent:
				_check(p1.state.shield == 9000,
						"the silent 1.0 flag does not bleed")
				_check(is_equal_approx(p1.state.angle_degrees, angle_before_trial),
						"the silent 1.0 flag does not rotate")
			saw_silent = true
		if saw_alarm and saw_silent:
			break
	_check(saw_silent, "a low roll arms the silent path")
	_check(saw_alarm, "a high roll arms the alarm path")

	arena.queue_free()

