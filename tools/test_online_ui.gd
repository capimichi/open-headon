extends Node

## Phase 4 online UI test: the three online screens (menu, room code, lobby)
## driven through the real MainGameController by two "machines" in one process
## (two MainGameController instances, each with its own NetService talking to
## the LoopbackHub), plus the glyph assertion: every string shown by the
## online screens (and every error text) only uses characters with a real
## glyph in BitmapText.GLYPHS.
## Run with `godot --headless --path . res://tools/test_online_ui.tscn`.

const TEST_URL := "loopback://online-ui"

var failures := 0
var hub: LoopbackHub = null
var host_main: MainGameController = null
var guest_main: MainGameController = null
var host_net: Node = null
var guest_net: Node = null
var filler_net: Node = null

func _ready() -> void:
	await get_tree().process_frame
	await _run()
	if filler_net != null and is_instance_valid(filler_net):
		filler_net.queue_free()
	if host_net != null and is_instance_valid(host_net):
		host_net.leave_room()
		host_net.queue_free()
	if guest_net != null and is_instance_valid(guest_net):
		guest_net.leave_room()
		guest_net.queue_free()
	LoopbackHub.reset_all()
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	await get_tree().process_frame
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

func _key(code: int, unicode: int = 0) -> InputEventKey:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	event.unicode = unicode
	return event

func _new_net(owner_node: Node) -> Node:
	var script: Script = load("res://src/net/services/net_service.gd")
	var node: Node = script.new()
	node.name = "Net_%s" % owner_node.name
	add_child(node)
	return node

func _spawn_main(owner_name: String) -> MainGameController:
	var main := load("res://src/main.tscn").instantiate() as MainGameController
	main.name = owner_name
	var net := _new_net(main)
	main.net = net
	if owner_name == "HostMain":
		host_net = net
	else:
		guest_net = net
	get_tree().root.add_child(main)
	return main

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
	# GET! -> WAR! -> MULTIPLAYER.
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

func _run() -> void:
	ConfigService.config = GameConfig.defaults()
	ConfigService.config.online_server = TEST_URL
	ConfigService.apply()
	LoopbackHub.reset_all()
	hub = LoopbackHub.for_url(TEST_URL)
	hub.relay_binary = true

	host_main = _spawn_main("HostMain")
	guest_main = _spawn_main("GuestMain")
	await _pump(2)
	host_main._online_test_no_match = true
	guest_main._online_test_no_match = true
	host_main.change_state(MainGameController.GameState.MAIN_MENU)
	guest_main.change_state(MainGameController.GameState.MAIN_MENU)
	await _pump(2)

	_test_screens_constant_texts()
	await _test_host_menu_and_room()
	await _test_guest_code_screen_and_join()
	await _test_start_request()
	await _test_guest_leaves_lobby()
	await _test_host_leaves_lobby()
	await _test_full_room_and_retry()
	await _test_unreachable_and_busy()
	await _test_back_to_menu_restores_players()
	_test_all_shown_texts_have_glyphs()

# --- Screens ----------------------------------------------------------------

func _test_host_menu_and_room() -> void:
	print("Host: main menu -> online menu -> level select -> lobby")
	await _enter_online_from_menu(host_main)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"START with MODE MULTIPLAYER opens the online menu")
	var omenu := host_main._online_menu_node
	_check(omenu != null, "online menu scene is present")
	if omenu == null:
		return
	_check(omenu.selected_index == OnlineMenuController.Item.HOST, "cursor starts on HOST")
	_check(omenu._message_label != null and not omenu._message_label.visible,
			"no message on a fresh online menu")
	_check(omenu.shown_texts.has(OnlineMenuController.TITLE_TEXT), "title MULTIPLAYER shown")
	_check(omenu.cursor_left.visible and omenu.cursor_right.visible, "markers visible")
	var width := BitmapText.measure_text_width(OnlineMenuController.ITEM_LABELS[0], 2, 1)
	_check(omenu.cursor_left.position.x < omenu.center_x_for_width(width)
			and omenu.cursor_right.position.x > omenu.center_x_for_width(width),
			"markers flank the selected item")

	omenu.selected_index = OnlineMenuController.Item.HOST
	omenu.activate_selection()
	await _pump(2)
	_check(host_main.current_state == MainGameController.GameState.LEVEL_SELECT,
			"HOST opens the level select first")

	var lsel := _find_level_select(host_main)
	_check(lsel != null, "level select scene is present")
	if lsel == null:
		return
	lsel.back_requested.emit()
	await _pump(2)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"back from the host level select returns to the online menu")
	omenu = host_main._online_menu_node
	omenu.activate_selection()
	await _pump(2)
	lsel = _find_level_select(host_main)
	lsel.selected_index = 5
	lsel.activate()
	await _pump(2)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"choosing the level opens the host lobby")
	var lobby := host_main._online_lobby_node
	_check(lobby != null and lobby.is_host, "host lobby present")
	if lobby == null:
		return
	_check(host_main.selected_level_id == 5, "chosen level becomes the room level")
	await _pump(6)
	_check(not lobby.connecting and lobby.room_code.length() == 5,
			"room code arrives from the server: '%s'" % lobby.room_code)
	_check(lobby._code_label.visible and lobby._code_label.text == lobby.room_code,
			"code label shows the room code")
	_check(lobby._code_label.text == host_net.room_code, "lobby code matches NetService")
	_check(lobby._title_label.visible and lobby._title_label.text == OnlineLobbyController.TITLE_HOST,
			"CODICE: heading visible")
	_check(lobby._status_label.text == OnlineLobbyController.STATUS_WAITING,
			"status IN ATTESA DEL GIOCATORE 2")
	_check(not lobby._sub_label.visible, "no second line while waiting")
	_check(not lobby.can_start, "cannot start without a guest")
	_check(lobby._thumbnail.visible and lobby._thumbnail.texture != null,
			"host lobby shows the chosen level thumbnail")
	lobby._unhandled_input(_key(KEY_ENTER))
	await _pump(2)
	_check(host_main._online_start_count == 0 and host_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"Enter in the lobby does nothing without a guest")

func _test_guest_code_screen_and_join() -> void:
	print("Guest: online menu -> code screen -> wrong code -> join")
	await _enter_online_from_menu(guest_main)
	var omenu := guest_main._online_menu_node
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"guest opens the online menu")
	omenu.selected_index = OnlineMenuController.Item.JOIN
	omenu.activate_selection()
	await _pump(2)
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_CODE,
			"JOIN opens the room code screen")
	var ctrl := guest_main._online_code_node
	_check(ctrl != null, "code screen present")
	if ctrl == null:
		return
	_check(ctrl.code == "" and not ctrl._message_label.visible, "code screen starts empty")
	_check(ctrl.shown_texts.has(OnlineCodeController.TITLE_TEXT), "title CODICE STANZA shown")

	# Invalid characters are dropped, lowercase is uppercased.
	for ch in ["0", "1", "i", "o", "-", "!", " "]:
		ctrl._unhandled_input(_key(0, ch.unicode_at(0)))
	_check(ctrl.code == "", "characters outside A-Z without I/O and 2-9 are ignored: '%s'" % ctrl.code)
	ctrl._unhandled_input(_key(0, "a".unicode_at(0)))
	_check(ctrl.code == "A", "lowercase is converted to uppercase")
	_check(ctrl._char_labels[0].text == "A" and ctrl._char_labels[1].text == "",
			"first box shows the glyph, the others stay empty")
	ctrl._unhandled_input(_key(KEY_BACKSPACE))
	_check(ctrl.code == "" and ctrl._char_labels[0].text == "", "Backspace clears the last box")

	# Wrong code: the 5th character submits automatically and the message
	# appears under the boxes; the screen stays active.
	_type_code(ctrl, "zzzzz")
	_check(ctrl.code == "ZZZZZ" and ctrl.pending, "fifth character submits the code")
	await _pump(6)
	_check(not ctrl.pending, "pending cleared after the server answer")
	_check(ctrl.message == "STANZA NON TROVATA", "wrong code -> STANZA NON TROVATA: '%s'" % ctrl.message)
	_check(ctrl._message_label.visible and ctrl._message_label.text == ctrl.message,
			"error message label visible")
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_CODE,
			"code screen stays open after an error")
	_check(not guest_net.is_online(), "guest is still offline")

	# Backspace edits the code in place and retyping the fifth character
	# submits again, without reopening the screen.
	for _i in range(5):
		ctrl._unhandled_input(_key(KEY_BACKSPACE))
	_check(ctrl.code == "" and ctrl.message == "" and not ctrl._message_label.visible,
			"Backspace clears the code and the message")
	var host_lobby := host_main._online_lobby_node
	var code: String = host_lobby.room_code
	_type_code(ctrl, code)
	await _pump(6)
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"correct code opens the guest lobby")
	var gl := guest_main._online_lobby_node
	_check(gl != null and not gl.is_host, "guest lobby present")
	if gl == null:
		return
	_check(gl.room_code == code, "guest lobby knows the room code")
	_check(gl.level_id == 5, "guest lobby got the host's level (LOBBY_INFO)")
	_check(gl._thumbnail.visible and gl._thumbnail.texture != null,
			"guest lobby shows the level thumbnail")
	_check(gl._status_label.text == OnlineLobbyController.STATUS_GUEST_WAIT,
			"guest lobby says ATTENDI L'HOST: '%s'" % gl._status_label.text)
	_check(gl._title_label.visible and gl._title_label.text == OnlineLobbyController.TITLE_GUEST,
			"SALA D'ATTESA heading visible")
	_check(not gl._code_label.visible, "guest lobby hides the code")
	_check(not gl._sub_label.visible, "guest lobby has no second line")

	# Host side reacted to peer_joined: connected + fire to start.
	_check(host_lobby.peer_present and host_lobby.can_start, "host lobby can start now")
	_check(host_lobby._status_label.text == OnlineLobbyController.STATUS_CONNECTED,
			"host sees GIOCATORE 2 CONNESSO")
	_check(host_lobby._sub_label.visible
			and host_lobby._sub_label.text == OnlineLobbyController.STATUS_START,
			"host sees FUOCO PER INIZIARE")

func _test_start_request() -> void:
	print("Host fire starts the match (request only in this test)")
	var host_lobby := host_main._online_lobby_node
	var guest_lobby := guest_main._online_lobby_node
	host_lobby._unhandled_input(_key(KEY_ENTER))
	await _pump(6)
	_check(host_main._online_start_count == 1, "Enter on the host lobby emits the start request")
	_check(guest_main._online_start_count == 1, "guest receives START_MATCH")
	_check(guest_main.selected_level_id == 5, "START_MATCH carries the level id")
	_check(host_main.current_state == MainGameController.GameState.ONLINE_LOBBY
			and guest_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"test hook keeps both in the lobby")
	# Guest lobby ignores fire.
	guest_lobby._unhandled_input(_key(KEY_ENTER))
	await _pump(2)
	_check(guest_main._online_start_count == 1, "guest cannot start the match")

func _test_guest_leaves_lobby() -> void:
	print("Guest leaves the lobby: host room stays open and waits again")
	var host_lobby := host_main._online_lobby_node
	var guest_lobby := guest_main._online_lobby_node
	guest_lobby._unhandled_input(_key(KEY_ESCAPE))
	await _pump(6)
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"Esc on the guest lobby returns to the online menu")
	_check(not guest_net.is_online(), "guest left the room")
	_check(host_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"host stays in the lobby")
	_check(host_lobby.peer_present == false and not host_lobby.can_start,
			"host is waiting for a new guest")
	_check(host_lobby._status_label.text == OnlineLobbyController.STATUS_WAITING,
			"host back to IN ATTESA DEL GIOCATORE 2")
	_check(not host_lobby._sub_label.visible, "FUOCO PER INIZIARE hidden again")
	_check(host_net.is_host() and hub.room_count() == 1, "room still open on the server")
	_check(host_lobby._code_label.visible and host_lobby._code_label.text == host_lobby.room_code,
			"code still visible")

	# A new guest (the same machine, JOIN again) joins the same room.
	await _pump(2)
	var omenu := guest_main._online_menu_node
	omenu.selected_index = OnlineMenuController.Item.JOIN
	omenu.activate_selection()
	await _pump(2)
	_type_code(guest_main._online_code_node, host_lobby.room_code)
	await _pump(6)
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"second join on the same code works")
	guest_lobby = guest_main._online_lobby_node
	_check(host_lobby.peer_present and host_lobby.can_start, "host connected again")
	_check(guest_lobby.level_id == 5 and guest_lobby._thumbnail.visible,
			"new guest gets LOBBY_INFO again with the thumbnail")

func _test_host_leaves_lobby() -> void:
	print("Host leaves the lobby: guest back to the online menu with HOST DISCONNESSO")
	var guest_lobby := guest_main._online_lobby_node
	host_main._online_lobby_node._unhandled_input(_key(KEY_ESCAPE))
	await _pump(6)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"Esc on the host lobby returns to the online menu")
	_check(not host_net.is_online() and hub.room_count() == 0, "host leave closes the room")
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"guest is sent back to the online menu")
	_check(not guest_net.is_online(), "guest is offline after the host left")
	_check(guest_main._online_message == "HOST DISCONNESSO", "message HOST DISCONNESSO stored")
	var gmenu := guest_main._online_menu_node
	_check(gmenu != null and gmenu._message_label.visible
			and gmenu._message_label.text == "HOST DISCONNESSO",
			"online menu shows HOST DISCONNESSO")
	_check(not is_instance_valid(guest_lobby), "guest lobby freed")
	_check(host_main._online_message == "", "host menu has no message after leaving")

func _test_full_room_and_retry() -> void:
	print("Full room on the code screen, then retry after it frees up")
	# Host opens a new room from the online menu.
	var hmenu := host_main._online_menu_node
	hmenu.selected_index = OnlineMenuController.Item.HOST
	hmenu.activate_selection()
	await _pump(2)
	var lsel := _find_level_select(host_main)
	lsel.selected_index = 2
	lsel.activate()
	await _pump(8)
	var host_lobby := host_main._online_lobby_node
	var code: String = host_lobby.room_code
	_check(code.length() == 5 and host_lobby._code_label.visible, "new room code shown")
	_check(host_lobby._thumbnail.visible, "host thumbnail visible")

	var script: Script = load("res://src/net/services/net_service.gd")
	filler_net = script.new()
	filler_net.name = "FillerNet"
	add_child(filler_net)
	filler_net.join_room(code)
	await _pump(6)
	_check(host_lobby.peer_present and host_lobby.can_start, "filler guest joins")

	var gmenu := guest_main._online_menu_node
	gmenu.selected_index = OnlineMenuController.Item.JOIN
	gmenu.activate_selection()
	await _pump(2)
	var ctrl := guest_main._online_code_node
	_type_code(ctrl, code)
	await _pump(6)
	_check(ctrl.message == "STANZA PIENA", "third player gets STANZA PIENA: '%s'" % ctrl.message)
	_check(ctrl._message_label.visible and not ctrl.pending, "error shown, field active")
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_CODE,
			"still on the code screen")

	# Filler leaves: host waits again, the same screen retries and joins.
	filler_net.leave_room()
	await _pump(6)
	_check(not host_lobby.peer_present and not host_lobby.can_start,
			"host waits again after the filler left")
	for _i in range(5):
		ctrl._unhandled_input(_key(KEY_BACKSPACE))
	_type_code(ctrl, code)
	await _pump(6)
	_check(guest_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"retry from the same code screen joins the room")
	_check(host_lobby.peer_present and host_lobby.can_start, "host sees the real guest")
	var gl := guest_main._online_lobby_node
	_check(gl.level_id == 2 and gl._thumbnail.visible, "guest thumbnail for level 2")

	# Both leave to the online menu for the next checks.
	gl._unhandled_input(_key(KEY_ESCAPE))
	await _pump(4)
	host_lobby._unhandled_input(_key(KEY_ESCAPE))
	await _pump(4)
	_check(hub.room_count() == 0, "room closed after both left")
	filler_net.queue_free()
	filler_net = null

func _test_unreachable_and_busy() -> void:
	print("Connecting, unreachable server and busy server")
	# A slow handshake: the lobby shows CONNESSIONE AL SERVER until the code.
	hub.connect_delay_polls = 4
	var hmenu := host_main._online_menu_node
	hmenu.selected_index = OnlineMenuController.Item.HOST
	hmenu.activate_selection()
	await _pump(2)
	var lsel := _find_level_select(host_main)
	lsel.selected_index = 4
	lsel.activate()
	var lobby := host_main._online_lobby_node
	_check(host_main.current_state == MainGameController.GameState.ONLINE_LOBBY,
			"lobby opens while connecting")
	_check(lobby != null and lobby.connecting
			and lobby._status_label.text == OnlineLobbyController.STATUS_CONNECTING,
			"CONNESSIONE AL SERVER shown while the server does not answer yet")
	_check(lobby != null and not lobby._title_label.visible and not lobby._code_label.visible,
			"heading and code hidden while connecting")
	await _pump(12)
	_check(lobby.connecting == false and lobby.room_code.length() == 5,
			"code arrives once the handshake is done")
	_check(lobby._title_label.visible and lobby._code_label.visible
			and lobby._code_label.text == lobby.room_code, "code shown after connecting")
	_check(lobby._status_label.text == OnlineLobbyController.STATUS_WAITING,
			"then IN ATTESA DEL GIOCATORE 2")
	lobby._unhandled_input(_key(KEY_ESCAPE))
	await _pump(2)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"Esc leaves the lobby")
	hub.connect_delay_polls = 0
	hub.refusing = true

	# Unreachable server: the host lobby fails and returns to the online menu.
	hmenu = host_main._online_menu_node
	hmenu.selected_index = OnlineMenuController.Item.HOST
	hmenu.activate_selection()
	await _pump(2)
	lsel = _find_level_select(host_main)
	lsel.activate()
	var failed_lobby := host_main._online_lobby_node
	await _pump(2)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"unreachable server returns to the online menu")
	_check(host_main._online_message == "SERVER NON RAGGIUNGIBILE",
			"SERVER NON RAGGIUNGIBILE message: '%s'" % host_main._online_message)
	hmenu = host_main._online_menu_node
	_check(hmenu != null and hmenu._message_label.visible
			and hmenu._message_label.text == "SERVER NON RAGGIUNGIBILE",
			"online menu shows SERVER NON RAGGIUNGIBILE")
	_check(host_main.selected_level_id == 4, "chosen level is kept for a retry")
	_check(not is_instance_valid(failed_lobby), "failed lobby freed")

	# Busy: the room cap is reached by another room.
	hub.refusing = false
	hub.room_cap = 1
	var script: Script = load("res://src/net/services/net_service.gd")
	filler_net = script.new()
	filler_net.name = "CapFiller"
	add_child(filler_net)
	filler_net.host_room()
	await _pump(6)
	_check(filler_net.is_host(), "cap room created")
	host_net.host_room()
	await _pump(6)
	_check(host_main._online_message == "SERVER OCCUPATO",
			"busy -> SERVER OCCUPATO on the online menu: '%s'" % host_main._online_message)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"busy leaves the online menu open")
	hmenu = host_main._online_menu_node
	_check(hmenu._message_label.visible and hmenu._message_label.text == "SERVER OCCUPATO",
			"online menu shows SERVER OCCUPATO")
	_check(not host_net.is_online(), "host offline after busy")
	filler_net.leave_room()
	filler_net.queue_free()
	filler_net = null
	hub.room_cap = 0
	await _pump(4)

func host_lobby_freed(lobby: OnlineLobbyController) -> bool:
	return lobby != null and not is_instance_valid(lobby)

func _test_back_to_menu_restores_players() -> void:
	print("Back from the online menu: main menu restores the local player choice")
	# Host: Esc on the online menu -> main menu, still MODE MULTIPLAYER.
	host_main._online_menu_node._unhandled_input(_key(KEY_ESCAPE))
	await _pump(2)
	_check(host_main.current_state == MainGameController.GameState.MAIN_MENU,
			"Esc on the online menu returns to the main menu")
	var menu := _find_menu(host_main)
	_check(menu != null and menu.online_mode, "main menu still shows MULTIPLAYER")
	_check(not host_net.is_online(), "room left on the way back")
	# MULTIPLAYER -> GET!, then one player, then GET! -> MULTIPLAYER saves 1.
	menu.selected_index = MainMenuController.Item.MODE
	menu.activate_selection()
	_check(not menu.online_mode and menu.mode == MatchRulesService.Mode.GET and menu.player_count == 2,
			"MULTIPLAYER -> GET! with two players")
	menu.selected_index = MainMenuController.Item.PLAYER
	menu.activate_selection()
	_check(menu.player_count == 1, "PLAYER toggles to one player")
	menu.selected_index = MainMenuController.Item.MODE
	menu.activate_selection()
	_check(menu.online_mode and menu.player_count == 2 and menu.saved_player_count() == 1,
			"one player + GET! -> MULTIPLAYER saves the one-player choice")
	menu.selected_index = MainMenuController.Item.START
	menu.activate_selection()
	await _pump(2)
	_check(host_main.current_state == MainGameController.GameState.ONLINE_MENU,
			"online menu again")
	_check(host_main._online_saved_player_count == 1, "main keeps the saved one-player choice")
	_check(ConfigService.config.multiplayer and ConfigService.config.player_count == 1,
			"config stores multiplayer=true and the saved player_count")
	host_main._online_menu_node._unhandled_input(_key(KEY_ESCAPE))
	await _pump(2)
	menu = _find_menu(host_main)
	_check(menu != null and menu.online_mode and menu.saved_player_count() == 1
			and menu.player_count == 2, "returning keeps MULTIPLAYER with the saved choice")
	menu.selected_index = MainMenuController.Item.MODE
	menu.activate_selection()
	_check(not menu.online_mode and menu.mode == MatchRulesService.Mode.GET and menu.player_count == 1,
			"leaving MULTIPLAYER restores the one-player choice")
	# Guest: Esc on its online menu returns to the main menu too.
	guest_main._online_menu_node._unhandled_input(_key(KEY_ESCAPE))
	await _pump(2)
	_check(guest_main.current_state == MainGameController.GameState.MAIN_MENU
			and _find_menu(guest_main) != null, "guest back on the main menu")

# --- Glyphs -----------------------------------------------------------------

func _test_screens_constant_texts() -> void:
	print("Glyph table covers every online string constant and error text")
	var strings: Array[String] = []
	strings.append_array(OnlineMenuController.ITEM_LABELS)
	strings.append(OnlineMenuController.TITLE_TEXT)
	strings.append(OnlineCodeController.TITLE_TEXT)
	strings.append(OnlineCodeController.HINT_TEXT)
	strings.append(OnlineLobbyController.TITLE_HOST)
	strings.append(OnlineLobbyController.TITLE_GUEST)
	strings.append(OnlineLobbyController.STATUS_CONNECTING)
	strings.append(OnlineLobbyController.STATUS_WAITING)
	strings.append(OnlineLobbyController.STATUS_CONNECTED)
	strings.append(OnlineLobbyController.STATUS_START)
	strings.append(OnlineLobbyController.STATUS_GUEST_TITLE)
	strings.append(OnlineLobbyController.STATUS_GUEST_WAIT)
	strings.append(OnlineLobbyController.HINT_HOST)
	strings.append(OnlineLobbyController.HINT_GUEST)
	strings.append("AVVERSARIO DISCONNESSO")
	strings.append("HOST DISCONNESSO")
	strings.append("CONNESSIONE PERSA")
	for code in ["not_found", "full", "invalid_code", "busy", "UNREACHABLE", "whatever"]:
		strings.append(OnlineScreenController.error_text(code))
	for value in strings:
		_check(not value.is_empty() and OnlineScreenController.text_has_only_known_glyphs(value),
				"glyphs for '%s'" % value)
	_check(OnlineScreenController.error_text("not_found") == "STANZA NON TROVATA"
			and OnlineScreenController.error_text("full") == "STANZA PIENA"
			and OnlineScreenController.error_text("invalid_code") == "CODICE NON VALIDO"
			and OnlineScreenController.error_text("busy") == "SERVER OCCUPATO"
			and OnlineScreenController.error_text("UNREACHABLE") == "SERVER NON RAGGIUNGIBILE"
			and OnlineScreenController.error_text("x") == "ERRORE DI RETE",
			"error mapping")
	# The room alphabet itself (typed into the code boxes).
	for i in range(OnlineCodeController.ALPHABET.length()):
		var ch := OnlineCodeController.ALPHABET.substr(i, 1)
		_check(OnlineScreenController.text_has_only_known_glyphs(ch), "glyph for room char '%s'" % ch)

## Every string any online screen recorded in shown_texts during the run.
func _test_all_shown_texts_have_glyphs() -> void:
	print("Every text shown by the online screens has a real glyph")
	var collected: Dictionary = {}
	_collect_screen_texts(collected, host_main)
	_collect_screen_texts(collected, guest_main)
	var count := 0
	for value in collected.keys():
		var shown := String(value)
		if shown.is_empty():
			continue
		count += 1
		_check(OnlineScreenController.text_has_only_known_glyphs(shown),
				"shown text '%s'" % shown)
	_check(count >= 10, "collected shown texts of all screens (%d)" % count)
	_check(collected.has("STANZA NON TROVATA") and collected.has("STANZA PIENA")
			and collected.has("SERVER NON RAGGIUNGIBILE") and collected.has("SERVER OCCUPATO")
			and collected.has("HOST DISCONNESSO"),
			"error messages were actually displayed by a screen")

func _collect_screen_texts(into: Dictionary, main: MainGameController) -> void:
	# The screens were freed on the last transitions: the test keeps a log of
	# every shown text in _shown_log, filled by the hook below.
	for value in _shown_log:
		into[value] = true

var _shown_log: Dictionary = {}

func _process(_delta: float) -> void:
	# Harvest shown_texts from the live online screens of both mains every
	# frame: screens are freed on state changes, so sample while they exist.
	for main in [host_main, guest_main]:
		if main == null or not is_instance_valid(main):
			continue
		for node in [main._online_menu_node, main._online_code_node, main._online_lobby_node]:
			if node != null and is_instance_valid(node):
				for value in node.shown_texts:
					_shown_log[value] = true
