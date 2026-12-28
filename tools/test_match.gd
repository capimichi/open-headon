extends Node

## Phase 2 rules test: GET timer/star/score and WAR points/lives/elimination.

var failures := 0
var finished_results: Array = []

func _ready() -> void:
	await get_tree().process_frame
	EventBus.match_finished.connect(func(result: Dictionary) -> void:
		finished_results.append(result)
	)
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
	await _test_get()
	await _test_war()
	await _test_single_player_get()

func _test_get() -> void:
	print("GET / 2 players")
	# 0x402f2e: one FUN_00408f10 type-0x10 puff per GET frame from the
	# integer-truncated star position with owner 0, after the pickup test.
	var puff_requests: Array = []
	var puff_sink := func(pos: Vector2, count: int, owner_id: int):
		puff_requests.append([pos, count, owner_id])
	EventBus.hit_puffs_requested.connect(puff_sink)
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 0
	scene.player_count = 2
	scene.layout = "vertical"
	scene.game_mode = MatchRulesService.Mode.GET
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	var rules := scene.match_rules
	_check(rules != null and rules.is_get(), "GET rules active")
	_check(rules.player_count == 2, "two players")
	_check(rules.timer <= MatchRulesService.TIMER_START and rules.timer > MatchRulesService.TIMER_START - 100.0,
		"timer starts at 65535")
	_check(scene.star_sprite != null and scene.star_sprite.visible, "star spawned before first tick")
	_check(rules.star_active, "star is active")

	var star_pos := rules.star_position
	_check(scene.level_map.code_at(floori(star_pos.x), floori(star_pos.y)) == LevelMapService.CODE_EMPTY,
		"star sits on free map space")
	var star_region := scene.star_sprite.region_rect
	_check(star_region.position.y == 234.0 and star_region.size == Vector2(24, 24)
			and star_region.position.x == scene.match_rules.star_frame() * 24.0
			and not scene.star_sprite.centered,
		"star uses the 24x24 spin frames from row 234 with a top-left origin")
	_check(scene.star_sprite.position == Vector2(floorf(star_pos.x) - 12.0, floorf(star_pos.y) - 12.0),
		"star cell top-left is the star position minus 12")
	var star_image := scene.star_sprite.texture.get_image()
	star_image.convert(Image.FORMAT_RGBA8)
	var star_pixel := star_image.get_pixel(11, 238)
	_check(star_pixel.r8 == 0xff and star_pixel.g8 == 0xff and star_pixel.b8 == 0x00,
		"star frames use the original yellow-red palette")
	_check(scene.star_label is BitmapText and scene.star_label.text == "GET ME!",
		"star carries the original bitmap GET ME! label")
	if scene.star_label is BitmapText:
		_check(scene.star_label.position == Vector2(-6, -10),
			"label sits 6 px left and 10 px above the star cell")
		_check(scene.star_label.pixel_scale == 1 and scene.star_label.spacing == 1,
			"arena text uses scale 1 and spacing 1")
		_check(scene.star_label.primary_color == Color8(0xee, 0xb3, 0x00)
				and scene.star_label.secondary_color == Color8(0x00, 0x38, 0x2f),
			"label uses sprite palette entries 200/192")
		_check(scene.star_label.visible,
			"GET ME! blinks at match start (bit 0x2000 of the intro counter)")
		var saved_timer := scene.star_label_timer
		scene.star_label_timer = 0
		scene._update_star_view()
		_check(not scene.star_label.visible,
			"GET ME! hides once the intro counter stops")
		scene.star_label_timer = saved_timer
		scene._update_star_view()

	var expected_puff := Vector2(float(floori(star_pos.x)), float(floori(star_pos.y)))
	# A headless frame can run several physics ticks before the awaits resume,
	# so the absolute count varies; the per-tick ratio below is exact.
	var puffs_at_start := puff_requests.size()
	_check(puffs_at_start >= 1, "every GET frame requests a star puff")
	var puffs_ok := puffs_at_start >= 1
	for request in puff_requests:
		puffs_ok = puffs_ok and request[0] == expected_puff and request[1] == 1 \
				and request[2] == 0
	_check(puffs_ok,
		"the star puff is emitted at the integer star position with count 1 / owner 0")
	_check(scene.particle_pool.exhaust_count() >= 1,
		"the star puff lands in the exhaust pool")

	var timer_before := rules.timer
	await _frames(60)
	_check(rules.timer < timer_before - 600.0, "timer decreases 9.1*dt per tick")
	var expected_seconds := int(floor((timer_before - 60.0 * MatchRulesService.TIMER_DECAY_PER_TICK) / 655.0))
	_check(rules.displayed_seconds() == expected_seconds,
		"displayed seconds match the 655-units-per-second clock")
	_check(puff_requests.size() == puffs_at_start + 60,
		"GET emits one star puff per physics tick")
	var seen_at_star := true
	for request in puff_requests:
		seen_at_star = seen_at_star and request[0] == expected_puff
	_check(seen_at_star, "every star puff sits at the integer star position")

	var ship: ShipController = scene.ships[0]
	var score_before := ship.state.score
	puff_requests.clear()
	ship.position = rules.star_position
	await _frames(1)
	_check(ship.state.score == score_before + MatchRulesService.GET_STAR_POINTS,
		"collecting the star gives 100 points")
	_check(not rules.star_active, "star disappears after collection")
	_check(puff_requests.size() == 1 and puff_requests[0][0] == expected_puff
			and puff_requests[0][2] == 0,
		"the collection frame still emits the star puff at the collected star")
	# A new star can spawn within STAR_PICKUP_RADIUS of the ship still sitting
	# on the old one and be collected on the same tick; move both ships to a
	# free spot far from the old star so the spawn tick is deterministic.
	for away_ship in scene.ships:
		for _attempt in range(50):
			var away: Variant = scene.level_map.find_free_spot(48, 48)
			if away != null and (away as Vector2).distance_to(rules.star_position) > 80.0:
				away_ship.position = away
				break
	puff_requests.clear()
	await _frames(1)
	_check(rules.star_active, "a new star spawns on the next tick")
	_check(puff_requests.size() == 1 and puff_requests[0][0] == Vector2(
			float(floori(rules.star_position.x)), float(floori(rules.star_position.y))),
		"the spawn frame emits its puff at the new star")
	EventBus.hit_puffs_requested.disconnect(puff_sink)

	rules.timer = 1.0
	await _frames(2)
	_check(rules.match_over, "GET match ends when the timer expires")
	_check(finished_results.size() == 1, "match_finished emitted once")
	if finished_results.size() == 1:
		var result: Dictionary = finished_results[0]
		_check(int(result.get("winner_id", -1)) == 1, "higher GET score wins")
		_check(int(result.get("score_p1", 0)) == 100, "result carries P1 score")

	scene.queue_free()
	await get_tree().process_frame

func _test_war() -> void:
	print("WAR / 2 players")
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 0
	scene.player_count = 2
	scene.layout = "vertical"
	scene.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	var rules := scene.match_rules
	_check(rules != null and rules.is_war(), "WAR rules active")
	_check(not rules.star_active, "no GET star in WAR")

	var p1: ShipController = scene.ships[0]
	var p2: ShipController = scene.ships[1]
	_check(p1.state.lives == 4 and p2.state.lives == 4, "both players start with 4 lives")

	p2.apply_damage(1200, Vector2.ZERO, 1)
	_check(p1.state.score == MatchRulesService.WAR_HIT_POINTS, "gun hit gives 1 point to the shooter")
	_check(p2.state.shield == ShipState.MAX_RESOURCE_VALUE - 1200, "trailing player takes normal damage")

	var shield_before := p1.state.shield
	p1.apply_damage(1000, Vector2.ZERO, 2)
	# The binary's multiplier is the float32 1.15f = 1.1499999761581421, so
	# 1000 * mult truncates to 1149, not 1150.
	_check(shield_before - p1.state.shield == 1149,
			"leading player takes float32 1.15x damage (1149)")

	var score_before_kill := p1.state.score
	p2.apply_damage(999999, Vector2.ZERO, 1)
	_check(not p2.state.is_alive, "WAR ship destroyed at zero shield")
	_check(p2.state.lives == 3, "WAR destruction consumes one life")
	_check(p1.state.score == score_before_kill + MatchRulesService.WAR_KILL_POINTS + MatchRulesService.WAR_HIT_POINTS,
		"kill gives 250 points plus the hit point")

	await _frames(155)
	_check(p2.state.is_alive, "WAR ship respawns while lives remain")
	_check(p2.state.is_docked, "respawned ship is docked on a base")
	var respawn_top: int = scene.level_map.platform_top_below(
		int(p2.position.x), int(p2.position.y) + 2, 20)
	_check(respawn_top >= 0, "respawn lands on a platform")
	_check(LevelMapService.is_platform_code(p2.state.docked_platform_code),
		"respawn stores the platform code (recharge works)")
	_check(p2.position.distance_to(p1.position) >= 48.0,
		"respawn avoids the other ship's base")
	p2.state.lives = 1
	p2.apply_damage(999999, Vector2.ZERO, 1)
	_check(p2.state.lives == 0, "last life is consumed")
	await _frames(155)

	_check(rules.match_over, "WAR ends after the last-life respawn delay")
	_check(finished_results.size() == 2, "second match_finished emitted")
	if finished_results.size() == 2:
		var result: Dictionary = finished_results[1]
		_check(str(result.get("reason", "")) == "elimination", "result reason is elimination")
		_check(int(result.get("winner_id", -1)) == 1, "surviving/higher-score player wins")
		_check(int(result.get("score_p2", -1)) == 1, "P2 score is carried in the result")

	scene.queue_free()
	await get_tree().process_frame

func _test_single_player_get() -> void:
	print("GET / 1 player")
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 8
	scene.player_count = 1
	scene.layout = "vertical"
	scene.game_mode = MatchRulesService.Mode.WAR
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	_check(scene.player_count == 1, "single-player count")
	_check(scene.layout == "single", "single-player layout is forced to single")
	_check(scene.match_rules.is_get(), "WAR is disabled for one player")
	_check(scene.ships.size() == 1, "one ship spawned")

	scene.queue_free()
	await get_tree().process_frame
