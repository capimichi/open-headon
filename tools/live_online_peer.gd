extends Node

## Live two-process online check through the real WebSocket link and the real
## Go relay server. Run one process per role (env vars):
##   OPEN_HEADON_LIVE_ROLE=host   (opens the room, picks the level, presses
##                                 fire in the lobby, flies P1, waits for the
##                                 guest to drop and checks the menu message)
##   OPEN_HEADON_LIVE_ROLE=guest  (joins with the code written by the host,
##                                 flies P2, checks the replicated world)
##   OPEN_HEADON_LIVE_WS=ws://127.0.0.1:8787/ws
##   OPEN_HEADON_LIVE_CODE_FILE=/tmp/code.txt  (host writes, guest reads)
##   OPEN_HEADON_LIVE_SECONDS=3  (guest play time)
## Headless: `godot --headless --path . res://tools/live_online_peer.tscn`.
## Example orchestration is in docs/novita-multiplayer.md.

const DEFAULT_WS := "ws://127.0.0.1:8787/ws"

var role := ""
var ws_url := ""
var code_file := ""
var seconds := 3.0
var level_id := 0
var failures := 0
var main: MainGameController = null

func _ready() -> void:
	role = OS.get_environment("OPEN_HEADON_LIVE_ROLE")
	ws_url = OS.get_environment("OPEN_HEADON_LIVE_WS")
	if ws_url.is_empty():
		ws_url = DEFAULT_WS
	code_file = OS.get_environment("OPEN_HEADON_LIVE_CODE_FILE")
	var secs := OS.get_environment("OPEN_HEADON_LIVE_SECONDS")
	if not secs.is_empty():
		seconds = maxf(0.5, float(secs))
	var lvl := OS.get_environment("OPEN_HEADON_LIVE_LEVEL")
	if not lvl.is_empty():
		level_id = int(lvl)
	ConfigService.config = GameConfig.defaults()
	ConfigService.config.online_server = ws_url
	ConfigService.apply()
	await get_tree().process_frame
	if role == "host":
		await _run_host()
	elif role == "guest":
		await _run_guest()
	else:
		printerr("live_online_peer: set OPEN_HEADON_LIVE_ROLE=host or guest")
		failures += 1
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	print("LIVE %s RESULT: %s (%d failures)" % [role, "OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _pump(frames: int = 2) -> void:
	for _i in range(frames):
		await get_tree().process_frame

func _physics_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().physics_frame

func _wait_until(cond: Callable, max_physics: int = 1200) -> bool:
	for _i in range(max_physics):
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

func _spawn_main() -> void:
	main = load("res://src/main.tscn").instantiate() as MainGameController
	main.name = "Live%s" % role.capitalize()
	get_tree().root.add_child(main)
	main.change_state(MainGameController.GameState.MAIN_MENU)
	await _pump(3)

func _menu() -> MainMenuController:
	for child in main.ui_container.get_children():
		if child is MainMenuController:
			return child
	return null

func _enter_online_menu() -> void:
	var menu := _menu()
	menu.selected_index = MainMenuController.Item.MODE
	while not menu.online_mode:
		menu.activate_selection()
	menu.selected_index = MainMenuController.Item.START
	menu.activate_selection()
	await _pump(3)

func _type_code(ctrl: OnlineCodeController, text: String) -> void:
	for i in range(text.length()):
		var ch := text.substr(i, 1)
		ctrl._unhandled_input(_key(0, ch.to_lower().unicode_at(0)))

func _any_replica_shot(arena: ArenaController) -> bool:
	# A fast bullet may already be gone from the snapshot list: check the
	# world for any projectile replica instead.
	for child in arena.world_root.get_children():
		var proj := child as ProjectileController
		if proj != null and proj.replica:
			return true
	return false

func _read_code_file(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text().strip_edges()

# --- Host --------------------------------------------------------------------

func _run_host() -> void:
	print("LIVE host: %s" % ws_url)
	await _spawn_main()
	await _enter_online_menu()
	var hmenu := main._online_menu_node
	hmenu.selected_index = OnlineMenuController.Item.HOST
	hmenu.activate_selection()
	await _pump(3)
	var lsel: LevelSelectController = null
	for child in main.ui_container.get_children():
		if child is LevelSelectController:
			lsel = child
	if lsel == null:
		_check(false, "level select opened by HOST")
		return
	lsel.selected_index = level_id
	lsel.activate()
	var code_ready := func() -> bool:
		return main._online_lobby_node != null \
				and main._online_lobby_node.room_code.length() == 5
	var got_code := await _wait_until(code_ready, 600)
	_check(got_code, "server created the room")
	if not got_code:
		return
	var lobby := main._online_lobby_node
	var code: String = lobby.room_code
	print("LIVE host: room code %s" % code)
	if not code_file.is_empty():
		var f := FileAccess.open(code_file, FileAccess.WRITE)
		if f != null:
			f.store_string(code)
			f.close()
	var joined := await _wait_until(func() -> bool: return lobby.peer_present, 1800)
	_check(joined, "guest joined the lobby")
	if not joined:
		return
	await _pump(2)
	lobby._unhandled_input(_key(KEY_ENTER))
	var started := await _wait_until(func() -> bool:
		var a := main.active_arena_node as ArenaController
		return main.current_state == MainGameController.GameState.MATCH_PLAYING \
				and a != null and a.match_network != null \
				and a.match_network._started and not a.simulation_paused \
				and a.match_network._tick > 0, 600)
	_check(started, "host received READY and the match is running")
	if not started:
		return
	# Fly P1 for a while (the guest drives P2 through INPUT packets).
	var arena := main.active_arena_node as ArenaController
	var p1: ShipController = arena.ships[0]
	var p2: ShipController = arena.ships[1]
	var p2_fuel_before := p2.state.fuel
	var p2_ammo_before := p2.state.ammo_gun
	Input.action_press("p1_thrust")
	await _physics_frames(30)
	Input.action_release("p1_thrust")
	await _physics_frames(30)
	var guest_drove := await _wait_until(func() -> bool:
		return p2.state.fuel < p2_fuel_before or not p2.state.is_docked, 300)
	_check(guest_drove, "guest INPUT reached host P2 (fuel %d -> %d, docked=%s)" %
			[p2_fuel_before, p2.state.fuel, str(p2.state.is_docked)])
	if p2.state.ammo_gun < p2_ammo_before:
		print("  info: host P2 fired on the guest's order (ammo %d -> %d)" %
				[p2_ammo_before, p2.state.ammo_gun])
	_check(not p1.state.is_docked, "host P1 left the dock with local input")
	print("  info: host P2 at guest leave: shield %d lives %d alive %s" %
			[p2.state.shield, p2.state.lives, str(p2.state.is_alive)])
	# The guest plays for a few seconds then disconnects mid-match.
	var dropped := await _wait_until(func() -> bool:
		return main.current_state == MainGameController.GameState.ONLINE_MENU, 3600)
	_check(dropped, "host returned to ONLINE_MENU when the guest left")
	_check(main._online_message == "AVVERSARIO DISCONNESSO",
			"host message AVVERSARIO DISCONNESSO: '%s'" % main._online_message)
	_check(main.active_arena_node == null, "host arena torn down")
	_check(main._online_menu_node != null
			and main._online_menu_node._message_label.visible
			and main._online_menu_node._message_label.text == "AVVERSARIO DISCONNESSO",
			"host menu shows the message")

# --- Guest -------------------------------------------------------------------

func _run_guest() -> void:
	print("LIVE guest: %s" % ws_url)
	var code := ""
	if not code_file.is_empty():
		var read_code := func() -> bool: return _read_code_file(code_file).length() == 5
		await _wait_until(read_code, 1200)
		code = _read_code_file(code_file)
	_check(code.length() == 5, "guest read the room code from the host (%s)" % code)
	if code.length() != 5:
		return
	await _spawn_main()
	await _enter_online_menu()
	var gmenu := main._online_menu_node
	gmenu.selected_index = OnlineMenuController.Item.JOIN
	gmenu.activate_selection()
	await _pump(3)
	_type_code(main._online_code_node, code)
	var in_lobby := await _wait_until(func() -> bool:
		return main.current_state == MainGameController.GameState.ONLINE_LOBBY, 600)
	_check(in_lobby, "guest reached ONLINE_LOBBY")
	if not in_lobby:
		return
	var level_shown := await _wait_until(func() -> bool:
		return main.selected_level_id == level_id, 600)
	_check(level_shown, "guest received LOBBY_INFO level %d" % level_id)
	var started := await _wait_until(func() -> bool:
		var a := main.active_arena_node as ArenaController
		return main.current_state == MainGameController.GameState.MATCH_PLAYING \
				and a != null and a.match_network != null \
				and a.match_network.snapshot_count() >= 1, 600)
	_check(started, "guest received START_MATCH and the first snapshot")
	if not started:
		return
	var arena := main.active_arena_node as ArenaController
	var net := arena.match_network
	var me: ShipController = arena.ships[1]
	var other: ShipController = arena.ships[0]
	var start_pos := me.position
	# Drive the local ship (P2) upward and fire one shot.
	Input.action_press("p1_thrust")
	await _physics_frames(2)
	Input.action_press("p1_gun")
	await _physics_frames(2)
	Input.action_release("p1_gun")
	var wait_frames := int(seconds * 60.0)
	var saw_projectile := false
	var saw_local_shield_drop := me.state.shield < 65535
	for _i in range(wait_frames):
		await get_tree().physics_frame
		if net._projectiles.size() > 0 or _any_replica_shot(arena):
			saw_projectile = true
	Input.action_release("p1_thrust")
	_check(net.snapshot_count() >= 1, "snapshots flowing (%d buffered)" % net.snapshot_count())
	_check(me.position.distance_to(start_pos) > 1.0,
			"guest replica P2 moved on the host's simulation (%.1f px)" %
			me.position.distance_to(start_pos))
	_check(other.replica and me.replica, "both guest ships are replicas")
	_check(saw_projectile, "guest saw a projectile replica during play")
	print("  info: guest replica P2 shield %d lives %d alive %s (host-driven)" %
			[me.state.shield, me.state.lives, str(me.state.is_alive)])
	_check(net.snapshot_count() <= MatchNetwork.MAX_BUFFER,
			"snapshot buffer bounded (%d <= %d)" % [net.snapshot_count(), MatchNetwork.MAX_BUFFER])
	_check(arena.hud != null and arena.hud._slot_for_player == {2: 1},
			"guest HUD shows the local player in slot 1")
	print("LIVE guest: leaving the room after %.1f s of play" % seconds)
