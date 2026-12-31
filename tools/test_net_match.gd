extends Node

## Phase 5 online match test: host -> guest replication through the real
## MainGameController flow (two "machines" in one process on LoopbackHub) plus
## the deterministic pieces of MatchNetwork: snapshot encode/decode round trip,
## interpolation (shortest arc, respawn/teleport snap), projectile replicas
## with the 150 ms extrapolation cap, EVENT replay decoder, host freeze before
## READY + READY timeout, guest INPUT reaching the host's RemoteInputSource
## (including a one-tick gun tap), projectiles reconciled by id, EV_PARTICLES
## replication (field-exact values, chunking over PARTICLE_BATCH, offline
## guardrail), ship events, visual_only guest pool, MATCH_RESULT, disconnect
## mid-match, Escape leaves the room, EventBus callbacks disconnected on arena
## exit. The deterministic replay test lives in _test_replay_events; the
## `_emitting_replay` guard keeps the host MatchNetwork from capturing the
## guest's own EventBus re-emissions in this single-process setup.
## Run with `godot --headless --path . res://tools/test_net_match.tscn`.

const TEST_URL := "loopback://net-match"
const PROBE_URL := "loopback://net-match-probe"
const LEVEL_ID := 0

var failures := 0
var hub: LoopbackHub = null

# Observers on the shared EventBus (in one process both machines see them).
var _sfx: Array = []
var _explosions: Array = []
var _destroyed: Array = []
var _spawned: Array = []
var _projectile_fired: Array = []
var _match_finished: Array = []
## Any EventBus particle-request emission (the old replay path re-emitted
## these; EV_PARTICLES must never do it).
var _particle_requests: Array = []

func _ready() -> void:
	EventBus.play_sfx_requested.connect(func(sfx_name: String, pos: Vector2):
		_sfx.append([sfx_name, pos]))
	EventBus.shrapnel_requested.connect(func(_p: Vector2, _c: int, _v: Vector2):
		_particle_requests.append("shrapnel"))
	EventBus.frag_burst_requested.connect(func(_p: Vector2, _v: Vector2):
		_particle_requests.append("frag"))
	EventBus.hit_puffs_requested.connect(func(_p: Vector2, _c: int, _o: int):
		_particle_requests.append("hit_puffs"))
	EventBus.dust_puffs_requested.connect(func(_p: Vector2, _c: int):
		_particle_requests.append("dust"))
	EventBus.shape_burst_requested.connect(func(_p: Vector2, _v: Vector2, _o: int):
		_particle_requests.append("shapes"))
	EventBus.splash_requested.connect(func(_p: Vector2, _c: int):
		_particle_requests.append("splash"))
	EventBus.boost_requested.connect(func(_p: Vector2, _v: Vector2, _a: float, _o: int):
		_particle_requests.append("boost"))
	EventBus.explosion_occurred.connect(func(pos: Vector2, radius: float):
		_explosions.append([pos, radius]))
	EventBus.ship_destroyed.connect(func(victim: int, killer: int):
		_destroyed.append([victim, killer]))
	EventBus.ship_spawned.connect(func(pid: int, pos: Vector2):
		_spawned.append([pid, pos]))
	EventBus.projectile_fired.connect(func(pid: int, weapon_id: int, origin: Vector2,
			velocity: Vector2):
		_projectile_fired.append([pid, weapon_id, origin, velocity]))
	EventBus.match_finished.connect(func(result: Dictionary):
		_match_finished.append(result.duplicate(true)))
	await get_tree().process_frame
	await _run()
	LoopbackHub.reset_all()
	get_tree().paused = false
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	KeyboardStateService.reset()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _pump(frames: int = 4) -> void:
	for _i in range(frames):
		await get_tree().process_frame

func _physics_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().physics_frame

func _wait_until(cond: Callable, max_frames: int = 120) -> bool:
	for _i in range(max_frames):
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()

func _key(code: int, unicode: int = 0) -> InputEventKey:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	event.unicode = unicode
	return event

func _count_hits(entries: Array, first: Variant) -> int:
	var total := 0
	for entry in entries:
		if entry[0] == first:
			total += 1
	return total

func _names(entries: Array) -> Array:
	var out: Array = []
	for entry in entries:
		out.append(entry[0])
	return out

# --- Machine helpers ---------------------------------------------------------

func _new_net(owner_name: String) -> Node:
	var script: Script = load("res://src/net/services/net_service.gd")
	var node: Node = script.new()
	node.name = "Net_%s" % owner_name
	add_child(node)
	return node

func _spawn_main(owner_name: String) -> MainGameController:
	var main := load("res://src/main.tscn").instantiate() as MainGameController
	main.name = owner_name
	main.net = _new_net(owner_name)
	get_tree().root.add_child(main)
	return main

func _free_main(main: MainGameController) -> void:
	if main == null or not is_instance_valid(main):
		return
	var net: Node = main.net
	main.queue_free()
	if net != null and is_instance_valid(net):
		net.leave_room()
		net.queue_free()

func _find_menu(main: MainGameController) -> MainMenuController:
	for child in main.ui_container.get_children():
		if child is MainMenuController:
			return child
	return null

func _find_level_select(main: MainGameController) -> LevelSelectController:
	for child in main.ui_container.get_children():
		if child is LevelSelectController:
			return child
	return null

func _enter_online_from_menu(main: MainGameController) -> void:
	var menu := _find_menu(main)
	menu.selected_index = MainMenuController.Item.MODE
	while not menu.online_mode:
		menu.activate_selection()
	menu.selected_index = MainMenuController.Item.START
	menu.activate_selection()
	await _pump(2)

func _type_code(ctrl: OnlineCodeController, text: String) -> void:
	for i in range(text.length()):
		var ch := text.substr(i, 1)
		ctrl._unhandled_input(_key(0, ch.to_lower().unicode_at(0)))

## Host opens a room on LEVEL_ID and fires; the guest joins the code and gets
## START_MATCH. True when both reached MATCH_PLAYING and the host received
## the guest's READY (simulation unpaused).
func _open_match(host_main: MainGameController, guest_main: MainGameController) -> bool:
	await _enter_online_from_menu(host_main)
	var hmenu := host_main._online_menu_node
	hmenu.selected_index = OnlineMenuController.Item.HOST
	hmenu.activate_selection()
	await _pump(2)
	var lsel := _find_level_select(host_main)
	lsel.selected_index = LEVEL_ID
	lsel.activate()
	await _pump(8)
	var host_lobby := host_main._online_lobby_node
	if host_lobby == null or host_lobby.room_code.length() != 5:
		_check(false, "host lobby with a room code")
		return false
	var code: String = host_lobby.room_code
	await _enter_online_from_menu(guest_main)
	var gmenu := guest_main._online_menu_node
	gmenu.selected_index = OnlineMenuController.Item.JOIN
	gmenu.activate_selection()
	await _pump(2)
	_type_code(guest_main._online_code_node, code)
	await _pump(8)
	if guest_main.current_state != MainGameController.GameState.ONLINE_LOBBY:
		_check(false, "guest joined the lobby")
		return false
	host_lobby._unhandled_input(_key(KEY_ENTER))
	var ready_check := func() -> bool:
		if host_main.current_state != MainGameController.GameState.MATCH_PLAYING \
				or guest_main.current_state != MainGameController.GameState.MATCH_PLAYING:
			return false
		var h_arena := host_main.active_arena_node as ArenaController
		var g_arena := guest_main.active_arena_node as ArenaController
		return h_arena != null and g_arena != null \
				and h_arena.match_network != null and g_arena.match_network != null \
				and h_arena.match_network._started and not h_arena.simulation_paused \
				and h_arena.match_network._tick > 0 \
				and g_arena.match_network.snapshot_count() >= 1
	return await _wait_until(ready_check, 120)

# --- Deterministic protocol tests --------------------------------------------

func _test_round_trip() -> void:
	print("SNAPSHOT encode/decode round trip")
	var host_ship := {
		"position": Vector2(123.5, 456.25),
		"velocity": Vector2(-12.0, 34.5),
		"angle": 271.875,
		"alive": true, "docked": false, "in_water": true,
		"docked_platform_code": 0,
		"respawn_timer": 0.0, "lives": 3, "score": 261,
		"shield": 12345, "fuel": 54321, "ammo_gun": 65535, "ammo_special": 13107,
		"selected_gun": 3, "selected_special": 4,
		"weapon_select_mode": 2, "player_label_timer": 0x1f400,
		"out_of_control": -12.5, "water_timer": 127.0,
		"docking_cooldown": 0.4, "gun_cooldown": 0.0625,
		"special_cooldown": 2.5, "weapon_switch_cooldown": 0.0,
		"gun2_muzzle_side": -1.0, "thrusting": true, "hit_flash": true,
	}
	var guest_ship := host_ship.duplicate()
	guest_ship["position"] = Vector2(10.0, 20.0)
	guest_ship["alive"] = false
	guest_ship["docked"] = true
	guest_ship["in_water"] = false
	guest_ship["docked_platform_code"] = 0x81
	guest_ship["thrusting"] = false
	guest_ship["hit_flash"] = false
	guest_ship["score"] = 1234
	var projectiles := [
		{"id": 1, "kind": 0, "owner": 1, "pos": Vector2(5.5, 6.25),
				"vel": Vector2(-288.0, 12.0), "age": 0.0},
		{"id": 2, "kind": 2, "owner": 2, "pos": Vector2(700.0, 300.0),
				"vel": Vector2(216.0, -4.0), "age": 0.72},
	]
	var payload := MatchNetwork.encode_snapshot(
		42, 65432.5, true, Vector2(111.0, 222.0), 3.5,
		[host_ship, guest_ship], projectiles)
	var decoded := MatchNetwork.decode_snapshot(payload)
	_check(not decoded.is_empty(), "snapshot decodes")
	if decoded.is_empty():
		return
	_check(decoded["tick"] == 42 and is_equal_approx(decoded["timer"], 65432.5),
			"header: tick and timer")
	_check(decoded["star_active"] and decoded["star_pos"] == Vector2(111.0, 222.0)
			and is_equal_approx(decoded["star_anim"], 3.5),
			"header: star state and animation timer")
	var ships: Array = decoded["ships"]
	_check(ships.size() == 2, "two ships decoded")
	var bad_fields: Array = []
	for key in host_ship.keys():
		var expected = host_ship[key]
		var actual = ships[0][key]
		var ok := false
		if expected is Vector2:
			ok = actual.is_equal_approx(expected)
		elif expected is float:
			ok = is_equal_approx(actual, expected)
		else:
			ok = actual == expected
		if not ok:
			bad_fields.append("%s (%s vs %s)" % [key, str(actual), str(expected)])
	_check(bad_fields.is_empty(), "every ship field round trips: %s" % str(bad_fields))
	_check(ships[1]["alive"] == false and ships[1]["docked"] == true
			and ships[1]["docked_platform_code"] == 0x81 and ships[1]["score"] == 1234
			and ships[1]["thrusting"] == false and ships[1]["hit_flash"] == false
			and ships[1]["in_water"] == false,
			"ship 2 flags and values round trip")
	var proj: Array = decoded["projectiles"]
	_check(proj.size() == 2 and proj[0]["id"] == 1 and proj[0]["kind"] == 0
			and proj[0]["owner"] == 1 and proj[0]["pos"].is_equal_approx(Vector2(5.5, 6.25))
			and proj[0]["vel"].is_equal_approx(Vector2(-288.0, 12.0))
			and is_equal_approx(proj[0]["age"], 0.0),
			"projectile 1 round trip")
	_check(proj[1]["id"] == 2 and proj[1]["kind"] == 2 and proj[1]["owner"] == 2
			and proj[1]["pos"].is_equal_approx(Vector2(700.0, 300.0))
			and is_equal_approx(proj[1]["age"], 0.72), "projectile 2 round trip")
	_check(payload.size() > 100 and payload.size() < 260,
			"snapshot payload size %d bytes (plan ~100-250)" % payload.size())
	_check(MatchNetwork.decode_snapshot(payload.slice(0, 30)).is_empty(),
			"truncated snapshot is rejected")

func _test_interpolation() -> void:
	print("Interpolation rules")
	var a := {"position": Vector2(100, 100), "velocity": Vector2(60, 0),
			"angle": 350.0, "alive": true}
	var b := {"position": Vector2(130, 100), "velocity": Vector2(120, 0),
			"angle": 10.0, "alive": true}
	var mid: Dictionary = MatchNetwork.interpolate_ship(a, b, 0.5)
	_check(mid["position"].is_equal_approx(Vector2(115, 100)), "position lerp")
	_check(mid["velocity"].is_equal_approx(Vector2(90, 0)), "velocity lerp")
	_check(absf(wrapf(mid["angle"] - 0.0, -180.0, 180.0)) < 0.01,
			"angle follows the shortest arc across 0/360: %.2f" % mid["angle"])
	var far: Dictionary = b.duplicate()
	far["position"] = Vector2(400, 400)
	var snapped: Dictionary = MatchNetwork.interpolate_ship(a, far, 0.5)
	_check(snapped["position"].is_equal_approx(Vector2(400, 400)),
			"position jump over 48 px snaps to the newer snapshot")
	var dead_a := a.duplicate()
	dead_a["alive"] = false
	var respawn: Dictionary = MatchNetwork.interpolate_ship(dead_a, b, 0.25)
	_check(respawn["position"].is_equal_approx(b["position"])
			and respawn["alive"] == true,
			"alive false -> true snaps directly (respawn)")

func _test_projectile_extrapolation() -> void:
	print("Projectile replica extrapolation and cap")
	var scene: PackedScene = load("res://src/combat/views/projectile.tscn")
	var proj := scene.instantiate() as ProjectileController
	add_child(proj)
	proj.setup(Vector2(100, 100), Vector2(288, 0), 1,
			ProjectileController.BULLET_DAMAGE, null, ProjectileController.Kind.NORMAL)
	proj.replica = true
	proj.apply_replica_snapshot(Vector2(100, 100), Vector2(288, 0), 0.0, 1000.0)
	_check(proj.global_position.is_equal_approx(Vector2(100, 100)), "snapshot position applied")
	# 100 ms later: x + 28.8, y + 0.5 * 69.12 * 0.01 = 0.3456.
	proj._update_replica(1100.0)
	_check(absf(proj.global_position.x - 128.8) < 0.01
			and absf(proj.global_position.y - 100.3456) < 0.01,
			"NORMAL extrapolates with gravity at 100 ms: %s" % str(proj.global_position))
	# Way past the cap: stops at EXTRAPOLATION_CAP = 150 ms.
	proj._update_replica(5000.0)
	var at_cap := Vector2(100.0 + 288.0 * 0.15, 100.0 + 0.5 * 69.12 * 0.15 * 0.15)
	_check(proj.global_position.is_equal_approx(at_cap),
			"extrapolation is capped at 150 ms: %s" % str(proj.global_position))
	_check(is_equal_approx(proj.age, 0.15), "age follows the capped elapsed time")
	# A fragment has no gravity and no lifetime simulation on the guest.
	var frag := scene.instantiate() as ProjectileController
	add_child(frag)
	frag.setup(Vector2(50, 50), Vector2(-144, 72), 2,
			ProjectileController.BULLET_DAMAGE, null, ProjectileController.Kind.FRAGMENT)
	frag.replica = true
	frag.apply_replica_snapshot(Vector2(50, 50), Vector2(-144, 72), 0.5, 1000.0)
	frag._update_replica(1100.0)
	_check(frag.global_position.is_equal_approx(Vector2(35.6, 57.2)),
			"FRAGMENT extrapolates linearly: %s" % str(frag.global_position))
	_check(is_equal_approx(frag.age, 0.6), "FRAGMENT age follows snapshot + elapsed (%.3f)" %
			frag.age)
	frag._update_replica(5000.0)
	_check(frag.global_position.is_equal_approx(Vector2(28.4, 60.8)),
			"FRAGMENT extrapolation is capped at 150 ms: %s" % str(frag.global_position))
	_check(not frag.is_queued_for_deletion(), "replica never detonates or frees by itself")
	proj.queue_free()
	frag.queue_free()

## Wire layout helpers for the EV_PARTICLES decoder tests: written from the
## protocol description in docs/novita-multiplayer.md, independent of
## MatchNetwork._encode_particle.
func _put_p_exhaust(buf: StreamPeerBuffer, pos: Vector2, vel: Vector2,
		ptype: int, spent: int) -> void:
	buf.put_u8(MatchNetwork.PT_EXHAUST)
	buf.put_float(pos.x)
	buf.put_float(pos.y)
	buf.put_float(vel.x)
	buf.put_float(vel.y)
	buf.put_u16(ptype)
	buf.put_u8(spent)

func _put_p_bird(buf: StreamPeerBuffer, pos: Vector2, vel: Vector2,
		counter: int, bird_type: int, owner_id: int) -> void:
	buf.put_u8(MatchNetwork.PT_BIRD)
	buf.put_float(pos.x)
	buf.put_float(pos.y)
	buf.put_float(vel.x)
	buf.put_float(vel.y)
	buf.put_u8(counter)
	buf.put_u8(bird_type)
	buf.put_u8(owner_id)

func _put_p_bubble(buf: StreamPeerBuffer, pos: Vector2, vel: Vector2) -> void:
	buf.put_u8(MatchNetwork.PT_BUBBLE)
	buf.put_float(pos.x)
	buf.put_float(pos.y)
	buf.put_float(vel.x)
	buf.put_float(vel.y)

func _put_sfx(buf: StreamPeerBuffer, sfx_name: String) -> void:
	buf.put_u8(MatchNetwork.EV_SFX)
	buf.put_utf8_string(sfx_name)
	buf.put_float(0.0)
	buf.put_float(0.0)

func _replay_with_pool(pool: ParticlePool, data: PackedByteArray) -> void:
	var stub := _fake_arena_for_pool(pool)
	var decoder := MatchNetwork.new()
	decoder.arena = stub
	decoder._replay_events(data)
	decoder.free()
	stub.free()

func _test_replay_events(guest_pool: ParticlePool) -> void:
	print("EVENT replay decoder")
	_sfx.clear()
	_particle_requests.clear()
	_explosions.clear()
	_destroyed.clear()
	_spawned.clear()
	guest_pool.clear()
	# One payload: SFX, EXPLOSION, a 5-record EV_PARTICLES batch (exhaust with
	# frag type > 255 and spent 0xff, dust with owner 0, shape with owner 2,
	# bubble), then SFX again to prove the decoder continues.
	var buf := StreamPeerBuffer.new()
	_put_sfx(buf, "replaySfx")
	buf.put_u8(MatchNetwork.EV_EXPLOSION)
	buf.put_float(1.0)
	buf.put_float(2.0)
	buf.put_float(48.0)
	buf.put_u8(MatchNetwork.EV_PARTICLES)
	buf.put_u16(5)
	_put_p_exhaust(buf, Vector2(1.5, -2.25), Vector2(3.5, 4.25), 0xff, 0)
	_put_p_exhaust(buf, Vector2(2.0, 3.0), Vector2(-1.0, 0.5), 511, 0xff)
	_put_p_bird(buf, Vector2(10.0, 20.0), Vector2(-30.0, 40.0), 3,
			ParticlePool.BIRD_DUST, 0)
	_put_p_bird(buf, Vector2(5.5, 6.5), Vector2(7.0, 8.0), 7,
			ParticlePool.BIRD_SHAPE, 2)
	_put_p_bubble(buf, Vector2(-3.25, 9.5), Vector2(0.25, -0.5))
	_put_sfx(buf, "afterParticles")
	buf.put_u8(MatchNetwork.EV_SHIP_DESTROYED)
	buf.put_u8(2)
	buf.put_u8(1)
	buf.put_u8(MatchNetwork.EV_SHIP_SPAWNED)
	buf.put_u8(2)
	buf.put_float(50.0)
	buf.put_float(60.0)
	_replay_with_pool(guest_pool, buf.data_array)
	_check(_sfx.size() == 2 and _sfx[0][0] == "replaySfx"
			and _sfx[0][1] == Vector2(0, 0) and _sfx[1][0] == "afterParticles",
			"EV_SFX replays play_sfx_requested and decoding continues after EV_PARTICLES (%s)" %
			str(_names(_sfx)))
	_check(_explosions.size() == 1 and _explosions[0][0] == Vector2(1, 2)
			and is_equal_approx(_explosions[0][1], 48.0), "EV_EXPLOSION replayed")
	_check(_destroyed.size() == 1 and _destroyed[0] == [2, 1], "EV_SHIP_DESTROYED replayed")
	_check(_spawned.size() == 1 and _spawned[0][0] == 2 and _spawned[0][1] == Vector2(50, 60),
			"EV_SHIP_SPAWNED replayed")
	_check(_particle_requests.is_empty(),
			"EV_PARTICLES emits no particle-request EventBus signal (%s)" %
			str(_particle_requests))
	_check(guest_pool.exhaust_count() == 2 and guest_pool.bird_count() == 2
			and guest_pool.bubble_count() == 1,
			"EV_PARTICLES appends 2 exhaust, 2 bird, 1 bubble (%d/%d/%d)" %
			[guest_pool.exhaust_count(), guest_pool.bird_count(), guest_pool.bubble_count()])
	if guest_pool.exhaust_count() == 2 and guest_pool.bird_count() == 2 \
			and guest_pool.bubble_count() == 1:
		var ex_pos: PackedVector2Array = guest_pool.exhaust_positions()
		var ex_vel: PackedVector2Array = guest_pool.exhaust_velocities()
		var ex_type: PackedInt32Array = guest_pool.exhaust_types()
		var ex_spent: PackedByteArray = guest_pool._exhaust_spent
		_check(ex_pos[0] == Vector2(1.5, -2.25) and ex_vel[0] == Vector2(3.5, 4.25)
				and ex_type[0] == 0xff and ex_spent[0] == 0,
				"exhaust record round trips exact values (type %d spent %d)" %
				[ex_type[0], ex_spent[0]])
		_check(ex_pos[1] == Vector2(2.0, 3.0) and ex_vel[1] == Vector2(-1.0, 0.5)
				and ex_type[1] == 511 and ex_spent[1] == 0xff,
				"exhaust type > 255 (frag cloud) and spent 0xff round trip (%d/%d)" %
				[ex_type[1], ex_spent[1]])
		var b_pos: PackedVector2Array = guest_pool.bird_positions()
		var b_vel: PackedVector2Array = guest_pool.bird_velocities()
		var b_counter: PackedInt32Array = guest_pool.bird_counters()
		var b_type: PackedInt32Array = guest_pool.bird_types()
		var b_owner: PackedInt32Array = guest_pool.bird_owners()
		_check(b_pos[0] == Vector2(10.0, 20.0) and b_vel[0] == Vector2(-30.0, 40.0)
				and b_counter[0] == 3 and b_type[0] == ParticlePool.BIRD_DUST
				and b_owner[0] == 0,
				"dust bird record round trips with owner 0 (owner %d)" % b_owner[0])
		_check(b_pos[1] == Vector2(5.5, 6.5) and b_vel[1] == Vector2(7.0, 8.0)
				and b_counter[1] == 7 and b_type[1] == ParticlePool.BIRD_SHAPE
				and b_owner[1] == 2,
				"shape bird record round trips with owner 2 (owner %d counter %d)" %
				[b_owner[1], b_counter[1]])
		_check(guest_pool.bubble_positions()[0] == Vector2(-3.25, 9.5)
				and guest_pool.bubble_velocities()[0] == Vector2(0.25, -0.5),
				"bubble record round trips exact values")
	# count == 0: an empty batch is accepted and decoding continues.
	guest_pool.clear()
	_sfx.clear()
	var empty_buf := StreamPeerBuffer.new()
	empty_buf.put_u8(MatchNetwork.EV_PARTICLES)
	empty_buf.put_u16(0)
	_put_sfx(empty_buf, "afterEmpty")
	_replay_with_pool(guest_pool, empty_buf.data_array)
	_check(guest_pool.exhaust_count() == 0 and guest_pool.bird_count() == 0
			and guest_pool.bubble_count() == 0, "count 0 batch appends nothing")
	_check(_sfx.size() == 1 and _sfx[0][0] == "afterEmpty",
			"decoding continues after an empty EV_PARTICLES batch")
	# Unknown tag: the whole batch is dropped, even the valid record before it,
	# and nothing after it is interpreted.
	guest_pool.clear()
	_sfx.clear()
	var unknown_buf := StreamPeerBuffer.new()
	unknown_buf.put_u8(MatchNetwork.EV_PARTICLES)
	unknown_buf.put_u16(2)
	_put_p_bird(unknown_buf, Vector2(1.0, 2.0), Vector2(3.0, 4.0), 1,
			ParticlePool.BIRD_DUST, 0)
	unknown_buf.put_u8(9)
	unknown_buf.put_float(0.0)
	_put_sfx(unknown_buf, "afterUnknown")
	_replay_with_pool(guest_pool, unknown_buf.data_array)
	_check(guest_pool.bird_count() == 0,
			"unknown tag drops the whole batch (%d birds appended)" % guest_pool.bird_count())
	_check(_sfx.is_empty(), "nothing after a corrupt EV_PARTICLES batch is replayed")
	# Truncated second record: all-or-nothing, nothing appended.
	guest_pool.clear()
	var truncated := StreamPeerBuffer.new()
	truncated.put_u8(MatchNetwork.EV_PARTICLES)
	truncated.put_u16(2)
	_put_p_bird(truncated, Vector2(1.0, 2.0), Vector2(3.0, 4.0), 1,
			ParticlePool.BIRD_DUST, 0)
	truncated.put_u8(MatchNetwork.PT_EXHAUST)
	truncated.put_float(1.0)
	_replay_with_pool(guest_pool, truncated.data_array)
	_check(guest_pool.bird_count() == 0 and guest_pool.exhaust_count() == 0,
			"truncated EV_PARTICLES record drops the whole batch (%d/%d)" %
			[guest_pool.bird_count(), guest_pool.exhaust_count()])
	# A count larger than the payload (corrupt) is rejected without appending.
	guest_pool.clear()
	var huge := StreamPeerBuffer.new()
	huge.put_u8(MatchNetwork.EV_PARTICLES)
	huge.put_u16(65535)
	_put_p_bubble(huge, Vector2(1.0, 2.0), Vector2.ZERO)
	_replay_with_pool(guest_pool, huge.data_array)
	_check(guest_pool.bubble_count() == 0 and guest_pool.bird_count() == 0,
			"oversized count drops the batch (%d bubbles)" % guest_pool.bubble_count())
	# A payload too short for the count field drops the batch.
	guest_pool.clear()
	var short_count := PackedByteArray([MatchNetwork.EV_PARTICLES, 0x00])
	_replay_with_pool(guest_pool, short_count)
	_check(guest_pool.exhaust_count() == 0 and guest_pool.bird_count() == 0
			and guest_pool.bubble_count() == 0, "EV_PARTICLES without count is rejected")
	guest_pool.clear()

## Minimal arena stand-in for the decoder: MatchNetwork only reads
## arena.particle_pool in _replay_events. Caller must free() it.
func _fake_arena_for_pool(pool: ParticlePool) -> ArenaController:
	var stub := ArenaController.new()
	stub.particle_pool = pool
	return stub

func _test_offline_capture_guardrail(pool: ParticlePool) -> void:
	print("Offline guardrail: net_capture = false logs nothing")
	pool.clear()
	pool.net_capture = false
	pool.visual_only = false
	pool.emit_thrust(Vector2(64, 64), Vector2.ZERO, 180.0, 1.0)
	pool.emit_shrapnel(Vector2(64, 64), 10)
	pool.emit_frag_burst(Vector2(64, 64), Vector2.ZERO)
	pool.emit_hit_puffs(Vector2(64, 64), 5, 1)
	pool.emit_boost(Vector2(64, 64), Vector2.ZERO, 0.0, 5)
	pool.emit_death_burst(Vector2(64, 64), Vector2.ZERO, 1)
	pool.emit_dust_puffs(Vector2(64, 64), 5)
	pool.emit_splash(Vector2(64, 64), 5)
	pool.emit_water_trail(Vector2(64, 64))
	var spawned := pool.exhaust_count() + pool.bird_count() + pool.bubble_count()
	_check(spawned > 0, "offline pool still spawns particles (%d)" % spawned)
	_check(pool.drain_captured().is_empty(),
			"net_capture = false leaves the capture log empty")
	pool.clear()
	# Same emitters with net_capture on log one record per spawned particle.
	pool.net_capture = true
	pool.emit_death_burst(Vector2(64, 64), Vector2.ZERO, 2)
	var logged := pool.drain_captured()
	_check(pool.bird_count() == ParticlePool.DEATH_BURST_COUNT
			and logged.size() == ParticlePool.DEATH_BURST_COUNT,
			"net_capture = true logs one record per death-burst shape (%d/%d)" %
			[logged.size(), pool.bird_count()])
	pool.net_capture = false
	pool.clear()

## Guest pool (visual_only): every public/internals emitter is a no-op, and
## add_replica_particles is the only way particles enter the pool.
func _test_visual_only_emitters(pool: ParticlePool) -> void:
	print("visual_only pool: emitters are no-ops, add_replica_particles works")
	pool.clear()
	pool.visual_only = true
	pool.net_capture = false
	pool.emit_thrust(Vector2.ZERO, Vector2.ZERO, 0.0, 1.0)
	pool.emit_shrapnel(Vector2.ZERO, 50)
	pool.emit_frag_burst(Vector2.ZERO, Vector2.ZERO)
	pool.emit_hit_puffs(Vector2.ZERO, 10, 1)
	pool.emit_boost(Vector2.ZERO, Vector2.ZERO, 0.0, 10)
	pool.emit_death_burst(Vector2.ZERO, Vector2.ZERO, 1)
	pool.emit_dust_puffs(Vector2.ZERO, 10)
	pool.emit_splash(Vector2.ZERO, 10)
	pool.emit_water_trail(Vector2.ZERO)
	pool._emit_puff(Vector2.ZERO, Vector2.ZERO, 0.0)
	pool._emit_birds(Vector2.ZERO, 5, ParticlePool.BIRD_DUST, 0, 0.01)
	pool._emit_dust(Vector2.ZERO, 5)
	pool._emit_sparkle(Vector2.ZERO)
	pool._emit_bubble(Vector2.ZERO, Vector2.ZERO, 0.0)
	pool._emit_pops(Vector2.ZERO, 5)
	pool._emit_water_particles(Vector2.ZERO, 5)
	pool._spawn_shape_split(Vector2.ZERO, Vector2.ZERO, 1)
	_check(pool.exhaust_count() == 0 and pool.bird_count() == 0
			and pool.bubble_count() == 0,
			"every pool emitter is a no-op in visual_only (%d/%d/%d)" %
			[pool.exhaust_count(), pool.bird_count(), pool.bubble_count()])
	_check(pool.drain_captured().is_empty(), "visual_only pool logs nothing")
	# add_replica_particles appends directly and never captures, even if
	# net_capture were switched on by mistake.
	pool.net_capture = true
	pool.add_replica_particles([
		{"kind": "exhaust", "pos": Vector2(1, 2), "vel": Vector2(3, 4),
				"type": 0xc0, "spent": 0},
		{"kind": "bird", "pos": Vector2(5, 6), "vel": Vector2(7, 8),
				"counter": 2, "type": ParticlePool.BIRD_SHAPE, "owner": 1},
		{"kind": "bubble", "pos": Vector2(9, 10), "vel": Vector2(11, 12)},
	])
	_check(pool.exhaust_count() == 1 and pool.bird_count() == 1
			and pool.bubble_count() == 1,
			"add_replica_particles appends each kind (%d/%d/%d)" %
			[pool.exhaust_count(), pool.bird_count(), pool.bubble_count()])
	_check(pool.drain_captured().is_empty(),
			"add_replica_particles never re-captures records")
	# Same caps as the host: a full pool refuses new entries.
	pool.net_capture = false
	pool.visual_only = false
	pool.clear()
	pool.net_capture = true
	var chores: Array = []
	for _i in range(ParticlePool.MAX_PARTICLES):
		chores.append({"kind": "exhaust", "pos": Vector2.ZERO, "vel": Vector2.ZERO,
				"type": 1, "spent": 0})
	pool.add_replica_particles(chores)
	pool.drain_captured()
	pool.add_replica_particles([{"kind": "exhaust", "pos": Vector2.ONE,
			"vel": Vector2.ZERO, "type": 1, "spent": 0}])
	_check(pool.exhaust_count() == ParticlePool.MAX_PARTICLES,
			"full exhaust pool refuses new replica records (%d)" % pool.exhaust_count())
	pool.net_capture = false
	pool.clear()

# --- Probe: host freeze before READY and READY timeout -----------------------

func _test_host_freeze_and_timeout() -> void:
	print("Host freeze before READY + READY timeout")
	LoopbackHub.reset_all()
	ConfigService.config.online_server = PROBE_URL
	ConfigService.apply()
	var probe_hub := LoopbackHub.for_url(PROBE_URL)
	probe_hub.relay_binary = true
	var probe_main := _spawn_main("ProbeHostMain")
	probe_main.change_state(MainGameController.GameState.MAIN_MENU)
	await _pump(2)
	await _enter_online_from_menu(probe_main)
	var pmenu := probe_main._online_menu_node
	pmenu.selected_index = OnlineMenuController.Item.HOST
	pmenu.activate_selection()
	await _pump(2)
	var plsel := _find_level_select(probe_main)
	plsel.selected_index = LEVEL_ID
	plsel.activate()
	await _pump(8)
	var plobby := probe_main._online_lobby_node
	_check(plobby != null and plobby.room_code.length() == 5, "probe host opened a room")
	if plobby == null or plobby.room_code.length() != 5:
		_free_main(probe_main)
		return
	var code: String = plobby.room_code
	# A silent guest joins the room but never builds an arena (no READY).
	var silent_guest := _new_net("SilentGuest")
	silent_guest.join_room(code)
	await _pump(6)
	_check(plobby.peer_present, "silent guest joined the probe room")
	plobby._unhandled_input(_key(KEY_ENTER))
	await _pump(4)
	await _physics_frames(2)
	var probe_arena := probe_main.active_arena_node as ArenaController
	_check(probe_arena != null and probe_arena.match_network != null
			and probe_arena.match_network.is_host, "host enters the arena before READY")
	if probe_arena == null or probe_arena.match_network == null:
		_free_main(probe_main)
		silent_guest.queue_free()
		return
	_check(probe_arena.simulation_paused and not probe_arena.match_network._started,
			"host arena frozen while waiting for READY")
	var probe_ship: ShipController = probe_arena.ships[0]
	var label_before := probe_ship.player_label_timer
	var pos_before := probe_ship.position
	_sfx.clear()
	await _physics_frames(10)
	_check(not probe_ship.is_physics_processing()
			and not probe_arena.particle_pool.is_physics_processing(),
			"ships and particle pool physics stopped while frozen")
	_check(probe_ship.player_label_timer == label_before
			and probe_ship.position == pos_before,
			"frozen host: no timer countdown, no movement")
	_check(probe_arena.match_network._tick == 0, "no snapshot sent before READY")
	_check(_sfx.is_empty(), "frozen host emits no sound")
	# READY timeout: lower the timeout; _process fires it on the next frame.
	probe_arena.match_network.ready_timeout_ms = 1
	await _pump(3)
	_check(probe_main.current_state == MainGameController.GameState.ONLINE_MENU
			and not probe_main._online_match,
			"READY timeout cancels the match back to the online menu")
	_check(probe_main._online_message == "AVVERSARIO NON PRONTO",
			"timeout message stored: '%s'" % probe_main._online_message)
	var timeout_menu := probe_main._online_menu_node
	_check(timeout_menu != null and timeout_menu._message_label.visible
			and timeout_menu._message_label.text == "AVVERSARIO NON PRONTO",
			"online menu shows AVVERSARIO NON PRONTO")
	_check(not probe_main.net.is_online() and probe_hub.room_count() == 0,
			"host left the room on timeout")
	_free_main(probe_main)
	silent_guest.queue_free()
	await _pump(2)
	LoopbackHub.reset_all()
	ConfigService.config.online_server = TEST_URL
	ConfigService.apply()

# --- Live two-machine tests --------------------------------------------------

func _match_network_connections() -> int:
	var total := 0
	for info in EventBus.get_signal_list():
		var sig_name := String(info["name"])
		for conn in EventBus.get_signal_connection_list(sig_name):
			var cb: Callable = conn["callable"]
			var obj: Object = cb.get_object()
			if obj is MatchNetwork:
				total += 1
	return total

func _count_type(pool: ParticlePool, bird_type: int) -> int:
	var total := 0
	for t in pool.bird_types():
		if t == bird_type:
			total += 1
	return total

func _max_projectile_id(network: MatchNetwork) -> int:
	var highest := 0
	for id in network._projectiles.keys():
		if int(id) > highest:
			highest = int(id)
	return highest

func _run() -> void:
	ConfigService.config = GameConfig.defaults()
	ConfigService.config.online_server = TEST_URL
	ConfigService.apply()
	LoopbackHub.reset_all()

	_test_round_trip()
	_test_interpolation()
	_test_projectile_extrapolation()
	var scratch_pool := ParticlePool.new()
	add_child(scratch_pool)
	_test_replay_events(scratch_pool)
	_test_offline_capture_guardrail(scratch_pool)
	_test_visual_only_emitters(scratch_pool)
	scratch_pool.queue_free()
	await _test_host_freeze_and_timeout()

	# --- Match A: replication, input, projectiles, events, end ---------------
	LoopbackHub.reset_all()
	ConfigService.config.online_server = TEST_URL
	ConfigService.apply()
	hub = LoopbackHub.for_url(TEST_URL)
	hub.relay_binary = true
	var host_main := _spawn_main("HostMain")
	var guest_main := _spawn_main("GuestMain")
	host_main.change_state(MainGameController.GameState.MAIN_MENU)
	guest_main.change_state(MainGameController.GameState.MAIN_MENU)
	await _pump(3)
	_check(_find_menu(host_main) != null and _find_menu(guest_main) != null,
			"both machines on the main menu")
	var opened := await _open_match(host_main, guest_main)
	_check(opened, "host + guest reach MATCH_PLAYING, READY unpauses the host")
	if opened:
		var host_arena := host_main.active_arena_node as ArenaController
		var guest_arena := guest_main.active_arena_node as ArenaController
		_test_arena_setup(host_arena, guest_arena)
		await _test_replication(host_arena, guest_arena)
		await _test_guest_input(host_arena, guest_arena)
		await _test_projectiles_over_net(host_arena, guest_arena)
		_test_visual_only(guest_arena)
		await _test_particle_replication(host_arena, guest_arena)
		await _test_particle_chunking(host_arena, guest_arena)
		await _test_events_and_shapes(host_arena, guest_arena)
		await _test_match_end(host_main, guest_main)
	_free_main(host_main)
	_free_main(guest_main)
	await _pump(3)
	await _test_match_result_path()
	await _test_disconnect_mid_match()
	await _test_escape_leaves_room()

func _test_arena_setup(host_arena: ArenaController, guest_arena: ArenaController) -> void:
	print("Arena setup online")
	_check(host_arena.online and guest_arena.online, "arenas are online")
	_check(host_arena.game_mode == MatchRulesService.Mode.WAR
			and guest_arena.game_mode == MatchRulesService.Mode.WAR, "online forces WAR")
	_check(host_arena.player_count == 2 and guest_arena.player_count == 2,
			"online forces two players")
	_check(host_arena.layout == "single" and guest_arena.layout == "single",
			"single full view on each machine")
	_check(host_arena.viewports.size() == 1 and host_arena.cameras.size() == 1,
			"one viewport and one camera")
	_check(host_arena.ships.size() == 2 and guest_arena.ships.size() == 2,
			"both ships spawned on both machines")
	_check(host_arena.ships[0].replica == false and host_arena.ships[1].replica == false,
			"host ships simulate")
	_check(guest_arena.ships[0].replica and guest_arena.ships[1].replica,
			"guest ships are replicas")
	_check(host_arena.local_player_id == 1 and guest_arena.local_player_id == 2,
			"host is P1, guest is P2")
	_check(host_arena.match_network.is_host and not guest_arena.match_network.is_host,
			"MatchNetwork role matches NetService")
	_check(host_arena.remote_input != null
			and host_arena.ships[1].input_source == host_arena.remote_input,
			"host P2 reads the RemoteInputSource")
	_check(host_arena.ships[0].input_source is LocalInputSource,
			"host P1 keeps its LocalInputSource")
	_check(host_arena.hud._slot_for_player == {1: 1}
			and guest_arena.hud._slot_for_player == {2: 1},
			"single HUD slot shows the local ship on both machines")
	_check(host_arena.ship_group != guest_arena.ship_group
			and host_arena.ships[0].is_in_group(host_arena.ship_group)
			and not guest_arena.ships[0].is_in_group(host_arena.ship_group)
			and guest_arena.ships[1].is_in_group(guest_arena.ship_group),
			"each arena has its own ship group")
	_check(host_arena.particle_pool.net_capture and not host_arena.particle_pool.visual_only,
			"host particle pool captures spawns")
	_check(guest_arena.particle_pool.visual_only and not guest_arena.particle_pool.net_capture,
			"guest particle pool is visual_only")
	_check(host_arena.cameras[0].position.distance_to(host_arena.ships[0].position) < 1.0,
			"host camera follows the local (P1) ship")
	_check(guest_arena.cameras[0].position.distance_to(guest_arena.ships[1].position) < 1.0,
			"guest camera follows the local (P2) ship")
	_check(host_arena.match_network._started and not host_arena.simulation_paused,
			"host unpaused after READY")
	_check(host_arena.match_network._tick > 0, "host sends snapshots")
	_check(guest_arena.match_network.snapshot_count() >= 1,
			"guest receives snapshots (%d buffered)" % guest_arena.match_network.snapshot_count())

func _test_replication(host_arena: ArenaController, guest_arena: ArenaController) -> void:
	print("Ship state replication host -> guest")
	var p2: ShipController = host_arena.ships[1]
	var g2: ShipController = guest_arena.ships[1]
	var p1: ShipController = host_arena.ships[0]
	var spot: Variant = host_arena.level_map.find_free_spot(48, 48)
	var pos: Vector2 = Vector2(320, 200) if spot == null else (spot as Vector2)
	p2.state.is_docked = false
	p2.state.is_alive = true
	p2.position = pos
	p2.state.position = pos
	p2.state.velocity = Vector2.ZERO
	p2.state.angle_degrees = 90.0
	p2.out_of_control = 0.0
	p2.docking_cooldown = 0.0
	p2.state.shield = 40000
	p2.state.fuel = 40000
	p2.state.ammo_gun = 12345
	p2.state.ammo_special = 23456
	p2.state.lives = 4
	p2.state.score = 7
	p1.state.score = 3
	await _physics_frames(2)
	var synced_check := func() -> bool:
		return g2.state.shield == 40000 and g2.state.score == 7 \
				and g2.state.ammo_gun == 12345 and g2.state.ammo_special == 23456 \
				and not g2.state.is_docked and g2.state.lives == 4
	var synced := await _wait_until(synced_check, 30)
	_check(synced, "guest P2 replica takes shield/score/ammo/lives/docked from snapshots")
	var angle_diff := absf(g2.state.angle_degrees - p2.state.angle_degrees)
	angle_diff = minf(angle_diff, 360.0 - angle_diff)
	_check(angle_diff < 3.0, "angle replicated (guest %.2f, host %.2f)" %
			[g2.state.angle_degrees, p2.state.angle_degrees])
	var lag := g2.position.distance_to(p2.position)
	_check(lag < 12.0, "guest P2 replica follows the host position (lag %.2f px)" % lag)
	_check(guest_arena.hud._scores.get(1, -1) == 7,
			"guest HUD score slot shows the local ship score from the snapshot")
	var cover := guest_arena.hud._covers.get("1_0") as ColorRect
	_check(cover != null and cover.position.x < 95.0,
			"guest HUD shield meter reflects the snapshot (cover x %.1f)" %
			(cover.position.x if cover != null else -1.0))
	var g1: ShipController = guest_arena.ships[0]
	_check(g1.state.is_docked and g1.state.is_alive
			and g1.position.distance_to(p1.position) < 4.0,
			"guest P1 replica matches the docked host P1")
	# Hit flash: the host owns the timer; the replica draws from the flag.
	p2.view.play_hit_effect()
	var flash_on := await _wait_until(func() -> bool: return g2.view.flash_active, 20)
	_check(flash_on, "guest hit flash turns on from the snapshot flag")
	var flash_off_check := func() -> bool:
		return not p2.view.flash_active and not g2.view.flash_active
	var flash_off := await _wait_until(flash_off_check, 40)
	_check(flash_off, "hit flash turns off on both machines")

func _test_guest_input(host_arena: ArenaController, guest_arena: ArenaController) -> void:
	print("Guest INPUT -> host RemoteInputSource")
	var p2: ShipController = host_arena.ships[1]
	var g2: ShipController = guest_arena.ships[1]
	var spot: Variant = host_arena.level_map.find_free_spot(48, 48)
	var pos: Vector2 = Vector2(320, 200) if spot == null else (spot as Vector2)
	p2.state.is_docked = false
	p2.state.is_alive = true
	p2.position = pos
	p2.state.position = pos
	p2.state.velocity = Vector2.ZERO
	p2.state.angle_degrees = 180.0
	p2.out_of_control = 0.0
	p2.docking_cooldown = 0.0
	p2.state.shield = 40000
	p2.state.fuel = 40000
	p2.gun_cooldown = 0.0
	p2.special_cooldown = 0.0
	p2.state.ammo_gun = 65535
	KeyboardStateService.reset()
	await _physics_frames(2)

	# Thrust held on the guest -> host P2 lifts off along its heading (up).
	var y_before := p2.position.y
	var fuel_before := p2.state.fuel
	Input.action_press("p1_thrust")
	await _physics_frames(8)
	Input.action_release("p1_thrust")
	await _physics_frames(4)
	_check(p2.position.y < y_before - 1.0,
			"p1_thrust held on the guest moves host P2 upward (dy=%.2f)" %
			(p2.position.y - y_before))
	_check(p2.state.fuel < fuel_before, "thrust paid fuel on the host (%d -> %d)" %
			[fuel_before, p2.state.fuel])
	_check(host_arena.remote_input.queued_count() <= RemoteInputSource.QUEUE_CAP,
			"remote input queue stays bounded (%d)" % host_arena.remote_input.queued_count())
	_check(guest_arena.remote_input == null, "guest has no RemoteInputSource")
	var tracked := await _wait_until(func() -> bool: return g2.position.distance_to(p2.position) < 10.0, 40)
	_check(tracked, "guest P2 replica tracks the ship it drives (lag %.2f px)" %
			g2.position.distance_to(p2.position))

	# Left rotates counter-clockwise (angle increases).
	var angle_before := p2.state.angle_degrees
	Input.action_press("p1_left")
	await _physics_frames(4)
	Input.action_release("p1_left")
	await _physics_frames(2)
	_check(p2.state.angle_degrees > angle_before + 2.0,
			"p1_left rotates host P2 (%.1f -> %.1f)" % [angle_before, p2.state.angle_degrees])

	# One-tick gun tap: press, hold for exactly one physics tick, release.
	p2.state.velocity = Vector2.ZERO
	p2.gun_cooldown = 0.0
	p2.state.ammo_gun = 65535
	p2.state.is_docked = false
	p2.state.is_alive = true
	_projectile_fired.clear()
	var guest_ids_before := _max_projectile_id(guest_arena.match_network)
	Input.action_press("p1_gun")
	await _physics_frames(2)
	Input.action_release("p1_gun")
	var fired := await _wait_until(func() -> bool: return p2.state.ammo_gun < 65535, 20)
	_check(fired, "a one-tick p1_gun tap on the guest fires host P2's gun")
	_check(65535 - p2.state.ammo_gun == ShipController.GUN_COST,
			"host P2 paid exactly one gun cost (%d)" % (65535 - p2.state.ammo_gun))
	await _physics_frames(2)
	# The host's own P1 reads the same p1_* actions in this one-process test,
	# so only the P2 entry is meaningful here.
	var p2_shots := _projectile_fired.filter(func(e): return int(e[0]) == 2)
	_check(p2_shots.size() == 1,
			"exactly one projectile spawned on the host for P2: %s" %
			str(_projectile_fired.map(func(e): return e[0])))
	var replica_check := func() -> bool:
		return _max_projectile_id(guest_arena.match_network) > guest_ids_before
	var replica_seen := await _wait_until(replica_check, 20)
	_check(replica_seen, "guest spawns a replica for the guest-fired bullet")
	if replica_seen:
		var new_id := _max_projectile_id(guest_arena.match_network)
		var replica: ProjectileController = guest_arena.match_network._projectiles.get(new_id)
		_check(replica != null and replica.replica and replica.shooter_player_id == 2
				and replica.kind == ProjectileController.Kind.NORMAL,
				"replica has the host's id, owner P2 and kind NORMAL")
	KeyboardStateService.reset()

func _test_projectiles_over_net(host_arena: ArenaController, guest_arena: ArenaController) -> void:
	print("Projectiles reconciled by id")
	var guest_net := guest_arena.match_network
	var p1: ShipController = host_arena.ships[0]
	var spot: Variant = host_arena.level_map.find_free_spot(48, 48)
	var pos: Vector2 = Vector2(320, 200) if spot == null else (spot as Vector2)
	p1.state.is_docked = false
	p1.state.is_alive = true
	p1.position = pos
	p1.state.position = pos
	p1.state.velocity = Vector2.ZERO
	p1.state.angle_degrees = 90.0
	p1.out_of_control = 0.0
	p1.docking_cooldown = 0.0
	p1.state.shield = 40000
	p1.state.fuel = 40000
	var max_before := _max_projectile_id(guest_net)
	var bullet := p1._spawn_bullet(pos + Vector2(20, 0), Vector2(288, -72))
	_check(bullet.net_id == 0, "fresh host projectile has no id yet")
	var got_id := await _wait_until(func() -> bool: return bullet.net_id != 0, 20)
	_check(got_id and bullet.net_id > max_before, "host assigns a monotonic id (%d > %d)" %
			[bullet.net_id, max_before])
	if not got_id:
		return
	var seen_check := func() -> bool:
		return guest_net._projectiles.has(bullet.net_id)
	var seen := await _wait_until(seen_check, 30)
	_check(seen, "guest spawns a replica for the host projectile id")
	if seen:
		var replica: ProjectileController = guest_net._projectiles[bullet.net_id]
		_check(replica != null and replica.replica
				and replica.ships_group == guest_arena.ship_group
				and replica.kind == ProjectileController.Kind.NORMAL
				and replica.shooter_player_id == 1,
				"replica carries the host projectile fields and the arena ship group")
		await _physics_frames(3)
		var dist := replica.global_position.distance_to(bullet.global_position)
		_check(dist < 16.0, "replica extrapolates along the host bullet (%.1f px)" % dist)
		_check(is_equal_approx(replica.velocity.x, bullet.velocity.x)
				and absf(replica.age - bullet.age) < 0.08,
				"replica velocity and age follow the host (age %.3f vs %.3f)" %
				[replica.age, bullet.age])
		var bullet_id := int(bullet.net_id)
		bullet.queue_free()
		var removed_check := func() -> bool:
			return not guest_net._projectiles.has(bullet_id)
		var removed := await _wait_until(removed_check, 30)
		await _physics_frames(1)
		_check(removed and not is_instance_valid(replica),
				"guest frees the replica when the host projectile is gone")
	# Replica collision is disabled: a replica on the guest ship does nothing.
	var g2: ShipController = guest_arena.ships[1]
	var shield_before := g2.state.shield
	var scene: PackedScene = load("res://src/combat/views/projectile.tscn")
	var fake := scene.instantiate() as ProjectileController
	fake.setup(g2.position, Vector2.ZERO, 1, ProjectileController.BULLET_DAMAGE,
			guest_arena.level_map, ProjectileController.Kind.NORMAL, guest_arena)
	fake.replica = true
	fake.net_id = 999999
	fake.ships_group = guest_arena.ship_group
	guest_arena.world_root.add_child(fake)
	await _physics_frames(6)
	_check(g2.state.shield == shield_before and g2.state.is_alive,
			"a projectile replica never damages the guest ship")
	fake.queue_free()

func _test_visual_only(guest_arena: ArenaController) -> void:
	print("Guest ParticlePool is visual_only")
	var pool := guest_arena.particle_pool
	_check(pool.visual_only and not pool.net_capture, "guest pool flags")
	var target: ShipController = guest_arena.ships[1]
	var other: ShipController = guest_arena.ships[0]
	_check(target.state.is_alive and other.state.is_alive, "both guest replicas alive")
	# 1) Shape on a ship silhouette: removed silently, no damage, push, dust.
	var cell := _silhouette_empty_cell(guest_arena.level_map, target)
	_check(cell != Vector2i(-1, -1), "found a silhouette cell of the local ship over empty terrain")
	if cell != Vector2i(-1, -1):
		pool.clear()
		var shield_before := target.state.shield
		var vel_before := target.state.velocity
		_sfx.clear()
		pool.add_replica_particles([{"kind": "bird",
				"pos": Vector2(cell.x + 0.5, cell.y + 0.5), "vel": Vector2.ZERO,
				"counter": 7, "type": ParticlePool.BIRD_SHAPE, "owner": 1}])
		_check(pool.bird_count() == 1, "shape added to the guest pool")
		pool._update_birds(1.0 / 60.0)
		_check(pool.bird_count() == 0, "shape removed on contact with the ship")
		_check(target.state.shield == shield_before, "no shield damage on the guest")
		_check(target.state.velocity == vel_before, "no push on the guest ship")
		_check(pool.bubble_count() == 0 and _count_type(pool, ParticlePool.BIRD_DUST) == 0,
				"no droplets or dust spawned by the guest pool")
		_check(not _names(_sfx).has("shipHit2"), "no shipHit2 sound emitted by the guest pool")
	# 2) Shape id 7 touching terrain: removed without dust, split or sound.
	var terrain_cell := Vector2i(-1, -1)
	var map := guest_arena.level_map
	for y in range(0, map.height):
		for x in range(1, map.width):
			if map.code_at(x, y) == LevelMapService.CODE_EMPTY and map.code_at(x - 1, y) > 0x7f:
				terrain_cell = Vector2i(x, y)
				break
		if terrain_cell != Vector2i(-1, -1):
			break
	_check(terrain_cell != Vector2i(-1, -1), "found an empty cell next to terrain")
	if terrain_cell != Vector2i(-1, -1):
		pool.clear()
		_sfx.clear()
		pool.add_replica_particles([{"kind": "bird",
				"pos": Vector2(terrain_cell.x + 0.5, terrain_cell.y + 0.5),
				"vel": Vector2(-60.0, 0.0), "counter": ParticlePool.SHAPE_SPLIT_ID,
				"type": ParticlePool.BIRD_SHAPE, "owner": 1}])
		pool._update_birds(1.0 / 60.0)
		_check(pool.bird_count() == 0, "shape touching terrain is removed on the guest")
		_check(_count_type(pool, ParticlePool.BIRD_SHAPE) == 0, "shape id 7 does not split on the guest")
		_check(_count_type(pool, ParticlePool.BIRD_DUST) == 0, "no terrain dust on the guest")
		_check(not _names(_sfx).has("shipHit2"), "no split sound from the guest pool")
	# 3) Exhaust puff over a ship silhouette does not push the ship.
	var other_cell := _silhouette_empty_cell(guest_arena.level_map, other)
	_check(other_cell != Vector2i(-1, -1), "found a silhouette cell of the remote ship")
	if other_cell != Vector2i(-1, -1):
		pool.clear()
		pool._exhaust_pos.append(Vector2(other_cell.x + 0.25, other_cell.y + 0.25))
		pool._exhaust_vel.append(Vector2(30.0, 0.0))
		pool._exhaust_type.append(0xc0)
		pool._exhaust_spent.append(0)
		var other_vel_before := other.state.velocity
		pool._update_exhaust(1.0 / 60.0)
		_check(other.state.velocity == other_vel_before, "exhaust puff does not push a ship on the guest")
		_check(pool.exhaust_count() == 0, "puff is consumed by the silhouette")
	pool.clear()

## Compares the guest pool entries (in append order) with the host records
## cloned before the flush frame. Exact equality: positions/velocities are
## 32-bit floats and make the round trip through the wire unchanged.
## Returns "" when everything matches, else the first mismatch.
func _replica_mismatch(pool: ParticlePool, records: Array) -> String:
	var ex := 0
	var bird := 0
	var bub := 0
	for rec in records:
		match String(rec["kind"]):
			"exhaust":
				if ex >= pool.exhaust_count():
					return "missing exhaust record %d" % ex
				var want_spent := int(rec["spent"]) & 0xFF
				if pool.exhaust_positions()[ex] != rec["pos"] \
						or pool.exhaust_velocities()[ex] != rec["vel"] \
						or pool.exhaust_types()[ex] != int(rec["type"]) \
						or pool._exhaust_spent[ex] != want_spent:
					return ("exhaust %d mismatch: got pos %s vel %s type %d spent %d, " +
							"want pos %s vel %s type %d spent %d") % [
						ex, pool.exhaust_positions()[ex], pool.exhaust_velocities()[ex],
						pool.exhaust_types()[ex], pool._exhaust_spent[ex],
						rec["pos"], rec["vel"], int(rec["type"]), want_spent]
				ex += 1
			"bird":
				if bird >= pool.bird_count():
					return "missing bird record %d" % bird
				if pool.bird_positions()[bird] != rec["pos"] \
						or pool.bird_velocities()[bird] != rec["vel"] \
						or pool.bird_counters()[bird] != int(rec["counter"]) \
						or pool.bird_types()[bird] != int(rec["type"]) \
						or pool.bird_owners()[bird] != int(rec["owner"]):
					return ("bird %d mismatch: got pos %s vel %s counter %d type %d owner %d, " +
							"want pos %s vel %s counter %d type %d owner %d") % [
						bird, pool.bird_positions()[bird], pool.bird_velocities()[bird],
						pool.bird_counters()[bird], pool.bird_types()[bird],
						pool.bird_owners()[bird], rec["pos"], rec["vel"],
						int(rec["counter"]), int(rec["type"]), int(rec["owner"])]
				bird += 1
			"bubble":
				if bub >= pool.bubble_count():
					return "missing bubble record %d" % bub
				if pool.bubble_positions()[bub] != rec["pos"] \
						or pool.bubble_velocities()[bub] != rec["vel"]:
					return "bubble %d mismatch: got pos %s vel %s, want pos %s vel %s" % [
						bub, pool.bubble_positions()[bub], pool.bubble_velocities()[bub],
						rec["pos"], rec["vel"]]
				bub += 1
	if ex != pool.exhaust_count() or bird != pool.bird_count() \
			or bub != pool.bubble_count():
		return "extra guest entries: exhaust %d/%d bird %d/%d bubble %d/%d" % [
			pool.exhaust_count(), ex, pool.bird_count(), bird,
			pool.bubble_count(), bub]
	return ""

## Freezes host ships and both pools for the duration of `body` (called with
## no arguments) so the exact particle batch is not polluted by thrust/water
## trail emitted during the wait frames.
func _quiet_host_ships(host_arena: ArenaController) -> Array:
	var frozen: Array = []
	for ship in host_arena.ships:
		if is_instance_valid(ship) and ship.is_physics_processing():
			ship.set_physics_process(false)
			frozen.append(ship)
	return frozen

func _unquiet_host_ships(frozen: Array) -> void:
	for ship in frozen:
		if is_instance_valid(ship):
			ship.set_physics_process(true)

func _test_particle_replication(host_arena: ArenaController,
		guest_arena: ArenaController) -> void:
	print("EV_PARTICLES replication: host -> guest exact values")
	var host_pool := host_arena.particle_pool
	var guest_pool := guest_arena.particle_pool
	# Let any pending capture flush, then start from empty pools and stop the
	# pool physics on both sides so entries stay exactly as appended.
	await _physics_frames(1)
	var frozen := _quiet_host_ships(host_arena)
	host_pool.clear()
	guest_pool.clear()
	host_pool.set_physics_process(false)
	guest_pool.set_physics_process(false)
	_particle_requests.clear()
	var spot: Variant = host_arena.level_map.find_free_spot(64, 64)
	var pos: Vector2 = Vector2(320, 200) if spot == null else (spot as Vector2)
	_check(spot != null, "free 64x64 spot for the particle batch (%s)" % str(pos))
	# Host-side generation through the real paths: thrust emitter, EventBus
	# dust, splash, death burst, frag cloud; plus one direct exhaust push for
	# the spent 0xff / type > 255 edge values.
	host_pool.emit_thrust(pos, Vector2(12.0, -4.0), 90.0, 1.0)
	EventBus.dust_puffs_requested.emit(pos, 30)
	EventBus.splash_requested.emit(pos, 5)
	EventBus.shape_burst_requested.emit(pos, Vector2.ZERO, 2)
	EventBus.frag_burst_requested.emit(pos, Vector2.ZERO)
	host_pool._push_exhaust(pos, Vector2(1.0, -1.0), 300, 0xff)
	# Clone the capture log BEFORE the flush frame: MatchNetwork drains it in
	# the host's _physics_process.
	var records: Array = host_pool._captured.duplicate(true)
	# The observers above saw the host's own trigger signals in this
	# single-process setup; from here on only a replay could emit them.
	_particle_requests.clear()
	var exhaust_n := 0
	var dust_n := 0
	var shape_n := 0
	var bubble_n := 0
	var high_type_n := 0
	var spent_ff_n := 0
	for rec in records:
		match String(rec["kind"]):
			"exhaust":
				exhaust_n += 1
				if int(rec["type"]) > 255:
					high_type_n += 1
				if int(rec["spent"]) == 0xff:
					spent_ff_n += 1
			"bird":
				if int(rec["type"]) == ParticlePool.BIRD_DUST:
					dust_n += 1
				elif int(rec["type"]) == ParticlePool.BIRD_SHAPE:
					shape_n += 1
			"bubble":
				bubble_n += 1
	_check(records.size() == exhaust_n + dust_n + shape_n + bubble_n
			and exhaust_n >= 1 + 250 and dust_n == 30
			and shape_n == ParticlePool.DEATH_BURST_COUNT and bubble_n == 5,
			"host captured thrust exhaust + frag cloud, 30 dust, 100 shapes, 5 bubbles (%d: %d/%d/%d/%d)" %
			[records.size(), exhaust_n, dust_n, shape_n, bubble_n])
	_check(high_type_n >= 1 and spent_ff_n >= 1,
			"host capture includes frag type > 255 (%d) and a spent 0xff puff (%d)" %
			[high_type_n, spent_ff_n])
	# Flush frame + guest poll.
	var received := await _wait_until(func() -> bool:
		return guest_pool.exhaust_count() + guest_pool.bird_count() \
				+ guest_pool.bubble_count() >= records.size(), 12)
	_check(received, "guest received the EV_PARTICLES batch (%d records, guest %d/%d/%d)" %
			[records.size(), guest_pool.exhaust_count(), guest_pool.bird_count(),
			guest_pool.bubble_count()])
	var mismatch := _replica_mismatch(guest_pool, records)
	_check(mismatch == "", "guest pool matches every host record field-by-field: %s" %
			("ok" if mismatch == "" else mismatch))
	_check(_count_type(guest_pool, ParticlePool.BIRD_SHAPE) == ParticlePool.DEATH_BURST_COUNT
			and _count_type(guest_pool, ParticlePool.BIRD_DUST) == 30,
			"guest pool has 100 shapes and 30 dust birds (%d/%d)" %
			[_count_type(guest_pool, ParticlePool.BIRD_SHAPE),
			_count_type(guest_pool, ParticlePool.BIRD_DUST)])
	_check(_particle_requests.is_empty(),
			"replication emitted no particle-request EventBus signal (%s)" %
			str(_particle_requests))
	# Restore the normal per-frame particle simulation.
	host_pool.clear()
	guest_pool.clear()
	host_pool.set_physics_process(true)
	guest_pool.set_physics_process(true)
	_unquiet_host_ships(frozen)
	await _physics_frames(1)
	host_pool.clear()
	guest_pool.clear()

## One frame with more than PARTICLE_BATCH records must be split into
## multiple EV_PARTICLES packets, none over the batch size, all delivered.
func _test_particle_chunking(host_arena: ArenaController,
		guest_arena: ArenaController) -> void:
	print("EV_PARTICLES chunking over PARTICLE_BATCH")
	var host_pool := host_arena.particle_pool
	var guest_pool := guest_arena.particle_pool
	await _physics_frames(1)
	var frozen := _quiet_host_ships(host_arena)
	host_pool.clear()
	guest_pool.clear()
	host_pool.set_physics_process(false)
	guest_pool.set_physics_process(false)
	var guest_link := guest_arena.net._link as LoopbackLink
	_check(guest_link != null, "guest loopback link available")
	if guest_link == null:
		_unquiet_host_ships(frozen)
		host_pool.set_physics_process(true)
		guest_pool.set_physics_process(true)
		return
	var counts: Array = []
	var observer := func(data: PackedByteArray) -> void:
		if data.size() >= 4 and data[0] == NetChannel.Opcode.EVENT \
				and data[1] == MatchNetwork.EV_PARTICLES:
			var b := StreamPeerBuffer.new()
			b.data_array = data.slice(2)
			counts.append(b.get_u16())
	guest_link.binary_received.connect(observer)
	var spot: Variant = host_arena.level_map.find_free_spot(64, 64)
	var pos: Vector2 = Vector2(320, 200) if spot == null else (spot as Vector2)
	for i in range(6):
		host_pool.emit_death_burst(pos + Vector2(float(i), 0.0), Vector2.ZERO, 1 + i % 2)
	var records: Array = host_pool._captured.duplicate(true)
	_check(records.size() == 600, "host captured 600 bird records in one frame (%d)" %
			records.size())
	await _wait_until(func() -> bool:
		return guest_pool.bird_count() >= 600, 12)
	await _pump(1)
	guest_link.binary_received.disconnect(observer)
	_check(counts == [512, 88],
			"600 records are split into 2 EV_PARTICLES packets of 512 + 88 (%s)" % str(counts))
	_check(guest_pool.bird_count() == 600 and guest_pool.exhaust_count() == 0
			and guest_pool.bubble_count() == 0,
			"guest received all 600 records (%d)" % guest_pool.bird_count())
	var mismatch := _replica_mismatch(guest_pool, records)
	_check(mismatch == "", "all 600 chunked records match the host field-by-field: %s" %
			("ok" if mismatch == "" else mismatch))
	host_pool.clear()
	guest_pool.clear()
	host_pool.set_physics_process(true)
	guest_pool.set_physics_process(true)
	_unquiet_host_ships(frozen)
	await _physics_frames(1)

func _silhouette_empty_cell(map: LevelMapService, ship: ShipController) -> Vector2i:
	if ship.view == null:
		return Vector2i(-1, -1)
	var origin := Vector2i(floori(ship.position.x), floori(ship.position.y))
	for offset in ship.view.get_collision_offsets():
		var cell := origin + Vector2i(offset)
		if map.code_at(cell.x, cell.y) == LevelMapService.CODE_EMPTY:
			return cell
	return Vector2i(-1, -1)

func _test_events_and_shapes(host_arena: ArenaController, guest_arena: ArenaController) -> void:
	print("EVENT bridge: death burst shapes, sounds, ship destroyed, respawn")
	var host_net := host_arena.match_network
	var guest_net := guest_arena.match_network
	var victim: ShipController = host_arena.ships[1]
	var killer: ShipController = host_arena.ships[0]
	var spot: Variant = host_arena.level_map.find_free_spot(48, 48)
	var at: Vector2 = Vector2(320, 200) if spot == null else (spot as Vector2)
	victim.state.is_docked = false
	victim.state.is_alive = true
	victim.position = at
	victim.state.position = at
	victim.state.velocity = Vector2.ZERO
	victim.state.angle_degrees = 90.0
	victim.state.lives = 4
	victim.state.score = 0
	victim.state.shield = 65535
	victim._elimination_sent = false
	killer.state.score = 10
	killer.state.is_docked = true
	await _physics_frames(2)
	# Wait until the guest replica is alive and placed at the same spot.
	var placed_check := func() -> bool:
		return guest_arena.ships[1].state.is_alive \
				and guest_arena.ships[1].position.distance_to(at) < 6.0
	await _wait_until(placed_check, 20)
	guest_arena.particle_pool.clear()
	host_arena.particle_pool.clear()
	await _physics_frames(1)
	_sfx.clear()
	_explosions.clear()
	_destroyed.clear()
	_spawned.clear()
	var guest_shapes_before := _count_type(guest_arena.particle_pool, ParticlePool.BIRD_SHAPE)
	var host_shapes_before := _count_type(host_arena.particle_pool, ParticlePool.BIRD_SHAPE)
	var destroyed_at := victim.position
	victim._destroy_ship(1)
	_check(_count_type(host_arena.particle_pool, ParticlePool.BIRD_SHAPE) - host_shapes_before
			== ParticlePool.DEATH_BURST_COUNT,
			"host death burst spawns 100 shapes in its pool")
	# Wait for the next host flush + guest poll to deliver EV_PARTICLES/EV_SFX.
	var relayed := false
	for _i in range(8):
		await _physics_frames(1)
		if _count_type(guest_arena.particle_pool, ParticlePool.BIRD_SHAPE) - guest_shapes_before >= 80:
			relayed = true
			break
	_check(relayed, "guest pool received the host shapes via EV_PARTICLES (%d new)" %
			(_count_type(guest_arena.particle_pool, ParticlePool.BIRD_SHAPE) - guest_shapes_before))
	if relayed:
		var near := 0
		var owners_ok := true
		for i in range(guest_arena.particle_pool.bird_size()):
			if guest_arena.particle_pool.bird_types()[i] != ParticlePool.BIRD_SHAPE:
				continue
			if guest_arena.particle_pool.bird_positions()[i].distance_to(at) < 48.0:
				near += 1
			if guest_arena.particle_pool.bird_owners()[i] != 2:
				owners_ok = false
		_check(near >= 80, "replicated shapes start at the host death position (%d near)" % near)
		_check(owners_ok, "replicated shapes carry the host owner (P2)")
	# EV_SFX: "shipExp" emitted locally by the host ship and replayed once by
	# the guest MatchNetwork from the EVENT packet.
	_check(_count_hits(_sfx, "shipExp") == 2,
			"shipExp emitted on the host and replayed once by the guest (%d)" %
			_count_hits(_sfx, "shipExp"))
	_check(_count_hits(_destroyed, 2) == 2 or _destroyed.count([2, 1]) == 2,
			"ship_destroyed(2,1) emitted and replayed (%s)" % str(_destroyed))
	var explosions_at := 0
	for entry in _explosions:
		if (entry[0] as Vector2).distance_to(destroyed_at) < 0.5:
			explosions_at += 1
	_check(explosions_at == 2 and _explosions.size() == 2,
			"explosion_occurred emitted and replayed at the death position (%s)" %
			str(_explosions))
	# Dead replica is hidden; lives replicated.
	var hidden_check := func() -> bool:
		var g: ShipController = guest_arena.ships[1]
		return not g.state.is_alive and not g.view.visible and g.state.lives == 3
	var hidden := await _wait_until(hidden_check, 20)
	_check(hidden, "guest replica hidden while dead, lives replicated (3)")
	# Respawn: speed up the timer; the replica snaps to the host respawn point.
	victim.state.respawn_timer = 0.05
	var respawned_check := func() -> bool:
		var g: ShipController = guest_arena.ships[1]
		return victim.state.is_alive and g.state.is_alive and g.view.visible \
				and g.position.distance_to(victim.position) < 4.0
	var respawned := await _wait_until(respawned_check, 60)
	_check(respawned, "guest replica snaps to the respawn position and is visible again")
	_check(victim.state.lives == 3 and guest_arena.ships[1].state.lives == 3,
			"lives stay replicated after respawn (3)")
	var spawned_p2 := _spawned.filter(func(e): return int(e[0]) == 2)
	var spawned_match := 0
	if spawned_p2.size() >= 1:
		var host_pos: Vector2 = spawned_p2[0][1]
		if host_pos.distance_to(victim.position) < 8.0:
			spawned_match = 1
			for entry in spawned_p2:
				if (entry[1] as Vector2).distance_to(host_pos) < 0.01:
					spawned_match += 1
			spawned_match -= 1
	_check(spawned_p2.size() == 2 and spawned_match == 2,
			"ship_spawned(2, position) emitted by the host and replayed once by the guest (%s)" %
			str(spawned_p2))
	_check(victim.state.is_docked == guest_arena.ships[1].state.is_docked,
			"respawned docked state replicated (%s)" % str(victim.state.is_docked))
	# Host flushed the capture: nothing left pending in the pool log.
	host_net._flush_events()
	var pending := host_arena.particle_pool.drain_captured()
	_check(pending.is_empty(), "host pool capture fully flushed (%d left)" % pending.size())

func _test_match_end(host_main: MainGameController, guest_main: MainGameController) -> void:
	print("Match end: elimination finishes both machines, return to online menu")
	var host_arena := host_main.active_arena_node as ArenaController
	_match_finished.clear()
	var victim: ShipController = host_arena.ships[1]
	var killer: ShipController = host_arena.ships[0]
	victim.state.lives = 1
	victim.state.is_alive = true
	victim.state.is_docked = false
	victim._elimination_sent = false
	killer.state.score = 500
	victim.state.score = 0
	# In one process both mains share the EventBus: mask the guest main while
	# the host arena finishes, so the guest reaches the result only through
	# MATCH_RESULT (as in the real two-machine game). The elimination fires on
	# a later physics tick (respawn_timer), so keep the handler off until the
	# MATCH_RESULT has been processed, then deliver the parsed result by hand.
	var guest_finish_cb := Callable(guest_main, "_on_match_finished")
	EventBus.match_finished.disconnect(guest_finish_cb)
	victim._destroy_ship(1)
	victim.state.respawn_timer = 0.02
	var host_end_check := func() -> bool:
		return host_main.current_state == MainGameController.GameState.GAME_OVER
	var host_ended := await _wait_until(host_end_check, 30)
	_check(host_ended and _match_finished.size() >= 1
			and _match_finished[0]["reason"] == "elimination"
			and int(_match_finished[0]["winner_id"]) == 1
			and int(_match_finished[0]["score_p1"]) == 750
			and int(_match_finished[0]["score_p2"]) == 0,
			"host elimination emits match_finished(winner 1, 750-0, elimination): %s" %
			str(_match_finished))
	_check(guest_main.current_state == MainGameController.GameState.MATCH_PLAYING,
			"guest waiting for MATCH_RESULT (guarded from the host's local emission)")
	var guest_net_ended := func() -> bool:
		var g_arena := guest_main.active_arena_node as ArenaController
		return g_arena != null and g_arena.match_network != null \
				and g_arena.match_network._finished
	var finished_seen := await _wait_until(guest_net_ended, 60)
	_check(finished_seen, "guest MatchNetwork received MATCH_RESULT")
	await _pump(2)
	_check(_match_finished.size() == 2,
			"guest re-emitted match_finished once from MATCH_RESULT (%d)" % _match_finished.size())
	if _match_finished.size() == 2:
		var parsed: Dictionary = _match_finished[1]
		_check(parsed["reason"] == "elimination"
				and int(parsed["winner_id"]) == 1
				and int(parsed["score_p1"]) == 750
				and int(parsed["score_p2"]) == 0,
				"guest re-emission carries the parsed result: %s" % str(parsed))
		# Reconnect and deliver the parsed result the way the signal would.
		EventBus.match_finished.connect(guest_finish_cb)
		guest_main._on_match_finished(parsed)
	else:
		EventBus.match_finished.connect(guest_finish_cb)
	_check(guest_main.current_state == MainGameController.GameState.GAME_OVER,
			"guest shows GAME_OVER from MATCH_RESULT")
	_check(host_main.last_result.get("reason", "") == "elimination"
			and guest_main.last_result.get("winner_id", -1) == 1
			and int(guest_main.last_result.get("score_p1", 0)) == 750
			and str(guest_main.last_result.get("reason", "")) == "elimination",
			"both mains stored the result")
	_check(host_main._online_game_over and guest_main._online_game_over,
			"online game over flag set on both (no high score entry)")
	await _pump(4)
	_check(host_main.active_arena_node == null and guest_main.active_arena_node == null,
			"both arenas freed on the game over screen")
	_check(_match_network_connections() == 0,
			"MatchNetwork disconnected all EventBus signals on exit (%d left)" %
			_match_network_connections())
	# Stray EventBus emissions after teardown are harmless.
	EventBus.play_sfx_requested.emit("tick", Vector2.ZERO)
	EventBus.match_finished.emit({"winner_id": 0, "reason": "stray"})
	_check(host_main.current_state == MainGameController.GameState.GAME_OVER,
			"game over screen stays after stray events")
	# Host continues first: the room closes; the guest stays on its game over
	# screen without a disconnection message (guard for _online_game_over).
	host_main._continue_from_game_over()
	await _pump(4)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"host continue goes to ONLINE_MENU, not HIGH_SCORES")
	_check(host_main._online_message == "", "host menu has no error message")
	_check(guest_main.current_state == MainGameController.GameState.GAME_OVER
			and guest_main._online_message == "",
			"guest still on GAME_OVER without AVVERSARIO DISCONNESSO after host leaves")
	guest_main._continue_from_game_over()
	await _pump(4)
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"guest continue goes to ONLINE_MENU")
	_check(hub.room_count() == 0, "room closed after both left the game over screen")

func _test_match_result_path() -> void:
	print("MATCH_RESULT through the guest MatchNetwork")
	LoopbackHub.reset_all()
	ConfigService.config.online_server = TEST_URL
	ConfigService.apply()
	hub = LoopbackHub.for_url(TEST_URL)
	hub.relay_binary = true
	var host_main := _spawn_main("HostB")
	var guest_main := _spawn_main("GuestB")
	host_main.change_state(MainGameController.GameState.MAIN_MENU)
	guest_main.change_state(MainGameController.GameState.MAIN_MENU)
	await _pump(3)
	var opened := await _open_match(host_main, guest_main)
	_check(opened, "second match started")
	if opened:
		_match_finished.clear()
		var conns_playing := _match_network_connections()
		var result := {"winner_id": 2, "reason": "elimination", "score_p1": 5, "score_p2": 250}
		# Only the guest MatchNetwork emits match_finished from MATCH_RESULT.
		host_main.net.send_match_result(result)
		var got_check := func() -> bool:
			return guest_main.current_state == MainGameController.GameState.GAME_OVER
		var got := await _wait_until(got_check, 30)
		_check(got, "guest MatchNetwork turns MATCH_RESULT into EventBus.match_finished")
		await _pump(2)
		_check(_match_finished.size() == 1, "match_finished emitted exactly once (%d)" %
				_match_finished.size())
		if _match_finished.size() >= 1:
			_check(int(_match_finished[0]["winner_id"]) == 2
					and int(_match_finished[0]["score_p2"]) == 250
					and _match_finished[0]["reason"] == "elimination",
					"parsed result content: %s" % str(_match_finished[0]))
		_check(guest_main.last_winner_id == 2 and guest_main._online_game_over,
				"guest stored winner 2 and flags the online game over")
		# Both arenas are torn down on GAME_OVER: the host MatchNetwork had
		# connected its EventBus capture handlers during play (6 signals: sfx,
		# explosion, destroyed, spawned, projectile, match_finished), the guest
		# only listens on the channel; after the screen change no MatchNetwork
		# stays connected to EventBus.
		var conns_after := _match_network_connections()
		_check(conns_playing == 6 and conns_after == 0,
				"host MatchNetwork connected 6 EventBus handlers in play, none left after GAME_OVER (%d -> %d)" %
				[conns_playing, conns_after])
	_free_main(host_main)
	_free_main(guest_main)
	await _pump(3)
	LoopbackHub.reset_all()

func _test_disconnect_mid_match() -> void:
	print("Connection loss during a match")
	LoopbackHub.reset_all()
	ConfigService.config.online_server = TEST_URL
	ConfigService.apply()
	hub = LoopbackHub.for_url(TEST_URL)
	hub.relay_binary = true
	var host_main := _spawn_main("DropHostMain")
	var guest_main := _spawn_main("DropGuestMain")
	host_main.change_state(MainGameController.GameState.MAIN_MENU)
	guest_main.change_state(MainGameController.GameState.MAIN_MENU)
	await _pump(3)
	var opened := await _open_match(host_main, guest_main)
	_check(opened, "match started before the cut")
	if not opened:
		_free_main(host_main)
		_free_main(guest_main)
		return
	await _physics_frames(2)
	var guest_link := guest_main.net._link as LoopbackLink
	var guest_id := hub.id_of(guest_link)
	_check(guest_id != 0, "guest link registered on the hub")
	hub.drop(guest_id, "unreachable")
	await _pump(6)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"host returns to the online menu")
	_check(host_main._online_message == "AVVERSARIO DISCONNESSO",
			"host message AVVERSARIO DISCONNESSO: '%s'" % host_main._online_message)
	_check(host_main._online_menu_node != null
			and host_main._online_menu_node._message_label.visible
			and host_main._online_menu_node._message_label.text == "AVVERSARIO DISCONNESSO",
			"host menu shows AVVERSARIO DISCONNESSO")
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"guest returns to the online menu")
	_check(guest_main._online_message == "CONNESSIONE PERSA",
			"guest message CONNESSIONE PERSA: '%s'" % guest_main._online_message)
	_check(guest_main._online_menu_node != null
			and guest_main._online_menu_node._message_label.text == "CONNESSIONE PERSA",
			"guest menu shows CONNESSIONE PERSA")
	_check(host_main.active_arena_node == null and guest_main.active_arena_node == null,
			"both arenas torn down on disconnect")
	_check(hub.room_count() == 0, "room is gone on the server")
	await _pump(3)
	_check(_match_network_connections() == 0, "no MatchNetwork left on EventBus after disconnect")
	_free_main(host_main)
	_free_main(guest_main)
	await _pump(3)
	LoopbackHub.reset_all()

func _test_escape_leaves_room() -> void:
	print("Escape in an online match leaves the room (no pause)")
	LoopbackHub.reset_all()
	ConfigService.config.online_server = TEST_URL
	ConfigService.apply()
	hub = LoopbackHub.for_url(TEST_URL)
	hub.relay_binary = true
	var host_main := _spawn_main("EscHostMain")
	var guest_main := _spawn_main("EscGuestMain")
	host_main.change_state(MainGameController.GameState.MAIN_MENU)
	guest_main.change_state(MainGameController.GameState.MAIN_MENU)
	await _pump(3)
	var opened := await _open_match(host_main, guest_main)
	_check(opened, "match started before Escape")
	if not opened:
		_free_main(host_main)
		_free_main(guest_main)
		return
	await _physics_frames(2)
	host_main._unhandled_input(_key(KEY_ESCAPE))
	await _pump(6)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU
			and host_main._online_message == "", "host Escape returns to ONLINE_MENU silently")
	_check(not get_tree().paused and not host_main._paused, "Escape never pauses an online match")
	_check(not host_main.net.is_online(), "host left the room")
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_MENU
			and guest_main._online_message == "AVVERSARIO DISCONNESSO",
			"guest sees AVVERSARIO DISCONNESSO")
	_check(hub.room_count() == 0, "room closed")
	_free_main(host_main)
	_free_main(guest_main)
	await _pump(3)
