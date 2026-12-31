class_name MainGameController
extends Node

## Main Game Entry Point & State Machine (coincides with original 0x401000 loop)

enum GameState {
	SPLASH = 1,
	MAIN_MENU = 2,
	LEVEL_SELECT = 3,
	MATCH_PLAYING = 4,
	GAME_OVER = 5,
	OPTIONS = 6,
	HIGH_SCORES = 7,
	ONLINE_MENU = 8,
	ONLINE_CODE = 9,
	ONLINE_LOBBY = 10
}

var current_state: GameState = GameState.SPLASH
var active_arena_node: Node2D = null
var selected_level_id: int = 0

var player_count: int = 2
var match_mode: int = MatchRulesService.Mode.WAR
## Main menu MODE choice MULTIPLAYER (online WAR 1v1). While true the level
## select picks the room level and then opens the online lobby.
var online_mode: bool = false
## PLAYER choice saved when entering the online flow.
var _online_saved_player_count: int = 2
var last_result: Dictionary = {}
var last_winner_id: int = 0

## True while an online match is running (host or guest).
var _online_match: bool = false
## Message shown on the online menu (error or status from the last step).
var _online_message: String = ""
## Guest: the room code being joined (for the code screen).
var _join_code: String = ""
## True between the end of an online match and leaving its game over screen.
var _online_game_over: bool = false
## Test hook: the host lobby fire only counts the start request instead of
## launching the arena (the online UI tests stop before the match layer).
var _online_test_no_match: bool = false
var _online_start_count: int = 0

var _paused: bool = false
var _pause_overlay: Control = null

## Main-menu cursor, shared with the original's DAT_0042a0b8. The menu opens
## on START; leaving the level select (Escape or MAIN MENU) also lands on
## START, because state 3 writes DAT_0042a0b8 = 3 before switching back.
var _menu_index: int = MainMenuController.Item.START

var _name_entry_active: bool = false
var _name_buffer: String = ""
var _name_value_label: Label = null
var _high_score_mode: int = MatchRulesService.Mode.GET
var _high_score_score: int = 0
var _last_submitted_rank: int = 0

## Level 09 custom seed generation runs on a worker thread (under a second).
var _generation_thread: Thread = null
var _generation_started_ms: int = 0
var _generation_label: Label = null
var _pending_generator: FractalLevelGenerator = null
var _generation_failed: bool = false

## Room service (the NetService autoload; tests inject a private instance so
## two players can run in one process).
var net: Node = null

@onready var ui_container: Control = $UiLayer/UiContainer
@onready var world_container: Node2D = $WorldContainer
var _online_menu_node: OnlineMenuController = null
var _online_code_node: OnlineCodeController = null
var _online_lobby_node: OnlineLobbyController = null

func _ready() -> void:
	print("[Open-HeadOn] Initializing systems...")
	# The root handles pause/menu input while the tree is paused; only the
	# gameplay subtree actually stops.
	process_mode = Node.PROCESS_MODE_ALWAYS
	if net == null:
		net = get_node("/root/NetService")
	world_container.process_mode = Node.PROCESS_MODE_PAUSABLE
	ui_container.process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigService.config
	if cfg != null:
		player_count = cfg.player_count
		match_mode = MatchRulesService.Mode.WAR if cfg.war_mode else MatchRulesService.Mode.GET
		if cfg.multiplayer:
			online_mode = true
			_online_saved_player_count = 2 if cfg.player_count == 2 else 1
	_setup_event_listeners()
	_setup_net_listeners()
	change_state(GameState.SPLASH)

func _setup_event_listeners() -> void:
	EventBus.game_started.connect(_on_game_started)
	EventBus.match_finished.connect(_on_match_finished)

func _setup_net_listeners() -> void:
	net.room_created.connect(_on_room_created)
	net.room_joined.connect(_on_room_joined)
	net.peer_joined.connect(_on_peer_joined)
	net.peer_left.connect(_on_peer_left)
	net.server_error.connect(_on_net_server_error)
	net.disconnected.connect(_on_net_disconnected)
	net.lobby_info_received.connect(_on_lobby_info_received)
	net.start_match_received.connect(_on_start_match_received)
	# MATCH_RESULT is handled by the guest's MatchNetwork, which re-emits it
	# as EventBus.match_finished (single end-of-match path, no double).

func change_state(new_state: GameState) -> void:
	if _paused and new_state != GameState.MATCH_PLAYING:
		_resume_game()
	current_state = new_state
	print("[Open-HeadOn] Transitioning to state: ", GameState.keys()[current_state - 1])
	match current_state:
		GameState.SPLASH:
			_show_splash()
		GameState.MAIN_MENU:
			_show_main_menu()
		GameState.LEVEL_SELECT:
			_show_level_select()
		GameState.MATCH_PLAYING:
			_start_match(selected_level_id)
		GameState.GAME_OVER:
			_show_game_over()
		GameState.HIGH_SCORES:
			_show_high_scores()
		GameState.OPTIONS:
			_show_options()
		GameState.ONLINE_MENU:
			_show_online_menu()
		GameState.ONLINE_CODE:
			_show_online_code()
		GameState.ONLINE_LOBBY:
			_show_online_lobby()

func _show_splash() -> void:
	_cleanup_world()
	_cleanup_ui()

	var splash_tex = load("res://assets/standard/ui/splash.png")
	if splash_tex:
		var tex_rect = TextureRect.new()
		tex_rect.texture = splash_tex
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		ui_container.add_child(tex_rect)

		# Transition to main menu after delay
		var timer = get_tree().create_timer(1.8)
		timer.timeout.connect(func():
			if current_state == GameState.SPLASH:
				change_state(GameState.MAIN_MENU)
		)

func _show_main_menu() -> void:
	_cleanup_world()
	_cleanup_ui()

	var menu_scene = load("res://src/ui/views/main_menu.tscn")
	if menu_scene == null:
		return
	var menu := menu_scene.instantiate() as MainMenuController
	menu.selected_index = _menu_index
	menu.configure(player_count, match_mode, online_mode, _online_saved_player_count)
	menu.start_requested.connect(func():
		_menu_index = menu.selected_index
		player_count = menu.player_count
		match_mode = menu.effective_mode()
		online_mode = menu.online_mode
		_online_saved_player_count = menu.saved_player_count()
		_sync_menu_choices_to_config()
		if online_mode:
			# Online: the level select picks the room level first.
			_online_message = ""
			change_state(GameState.ONLINE_MENU)
		else:
			change_state(GameState.LEVEL_SELECT)
	)
	menu.high_scores_requested.connect(func():
		_menu_index = menu.selected_index
		_name_entry_active = false
		_last_submitted_rank = 0
		change_state(GameState.HIGH_SCORES)
	)
	menu.exit_requested.connect(func():
		get_tree().quit()
	)
	menu.options_requested.connect(func():
		# Original state 2 case 2: DAT_0042a0b8 stays 2, state = 6, enter flag.
		_menu_index = MainMenuController.Item.OPTIONS
		change_state(GameState.OPTIONS)
	)
	ui_container.add_child(menu)

func _sync_menu_choices_to_config() -> void:
	var cfg := ConfigService.config
	if cfg == null:
		return
	# In online mode the PLAYER value is always 2 and WAR; only the saved
	# local choice (one or two players) is kept.
	cfg.player_count = _online_saved_player_count if online_mode else player_count
	cfg.war_mode = true if online_mode else match_mode == MatchRulesService.Mode.WAR
	cfg.multiplayer = online_mode

## Options screen, original state 6 (FUN_0040f390). Leaving it (RETURN/Esc)
## saves the config, re-applies the controls and returns to the main menu with
## the cursor on OPTIONS.
func _show_options() -> void:
	_cleanup_world()
	_cleanup_ui()

	var options_scene = load("res://src/ui/views/options.tscn")
	if options_scene == null:
		return
	var options := options_scene.instantiate() as OptionsScreenController
	if options == null:
		return
	options.back_requested.connect(func():
		_menu_index = MainMenuController.Item.OPTIONS
		change_state(GameState.MAIN_MENU)
	)
	ui_container.add_child(options)

func _show_level_select() -> void:
	_cleanup_world()
	_cleanup_ui()
	_generation_failed = false

	var lvl_scene = load("res://src/ui/views/level_select.tscn")
	if lvl_scene:
		var lvl_ctrl = lvl_scene.instantiate() as LevelSelectController
		lvl_ctrl.selected_index = selected_level_id
		lvl_ctrl.level_selected.connect(func(lvl_id: int):
			selected_level_id = lvl_id
			if online_mode:
				# Host flow: the chosen level becomes the room level.
				_online_message = ""
				change_state(GameState.ONLINE_LOBBY)
			else:
				change_state(GameState.MATCH_PLAYING)
		)
		lvl_ctrl.back_requested.connect(func():
			# State 3 writes DAT_0042a0b8 = 3 (START) before returning to the
			# main menu, both for Escape and for the bottom MAIN MENU entry.
			_menu_index = MainMenuController.Item.START
			if online_mode:
				change_state(GameState.ONLINE_MENU)
			else:
				change_state(GameState.MAIN_MENU)
		)
		ui_container.add_child(lvl_ctrl)

func _start_match(level_id: int) -> void:
	if _pending_generator != null:
		var generator := _pending_generator
		_pending_generator = null
		_launch_match(level_id, generator)
		return

	# F11 seed override only applies to level 09. The default seed is already
	# baked into the committed assets, so it takes the fast path.
	if level_id == 9 and FractalSeedService.entry_active and not _generation_failed \
			and FractalSeedService.effective_seed() != PrngService.DEFAULT_SEED:
		_begin_fractal_generation()
		return

	_launch_match(level_id, null)

func _launch_match(level_id: int, generator: FractalLevelGenerator) -> void:
	_cleanup_ui()
	_cleanup_world()
	last_result.clear()
	last_winner_id = 0

	var arena_scene = load("res://src/environment/views/game_arena.tscn")
	if arena_scene:
		active_arena_node = arena_scene.instantiate() as ArenaController
		active_arena_node.current_level_id = level_id
		active_arena_node.player_count = player_count
		active_arena_node.game_mode = match_mode
		active_arena_node.layout = _match_layout()
		active_arena_node.generator_override = generator
		if _online_match:
			active_arena_node.online = true
			active_arena_node.local_player_id = net.local_player_id()
			active_arena_node.net = net
		world_container.add_child(active_arena_node)
		if _online_match and active_arena_node.match_network != null \
				and active_arena_node.match_network.is_host:
			active_arena_node.match_network.ready_timeout.connect(
					_on_online_ready_timeout)
		EventBus.game_started.emit(match_mode)

## Layout of the match: single with one player (or DualHead, not available
## yet); otherwise the SPLIT option of the Options screen (vertical by
## default, like the original head-on.cfg byte 0xC8).
func _match_layout() -> String:
	if _online_match:
		# Online each machine shows the full single view with the local ship.
		return "single"
	var cfg := ConfigService.config
	if player_count <= 1 or (cfg != null and cfg.dual_head):
		return "single"
	if cfg != null and cfg.split == GameConfig.SPLIT_HORIZONTAL:
		return "horizontal"
	return "vertical"

## Runs the procedural generator off the main thread and shows a status screen.
func _begin_fractal_generation() -> void:
	_cleanup_ui()
	_cleanup_world()
	last_result.clear()
	last_winner_id = 0
	_generation_started_ms = Time.get_ticks_msec()
	_show_generation_overlay(FractalSeedService.effective_seed())
	_generation_thread = Thread.new()
	var err := _generation_thread.start(
			_generate_fractal_worker.bind(FractalSeedService.effective_seed()))
	if err != OK:
		push_error("Level 09 generation thread failed to start")
		_generation_thread = null
		_generation_failed = true
		change_state(GameState.MATCH_PLAYING)

func _generate_fractal_worker(seed_value: int) -> FractalLevelGenerator:
	return FractalLevelGenerator.generate_from_seed(seed_value)

func _show_generation_overlay(seed_value: int) -> void:
	var overlay := Control.new()
	overlay.name = "GenerationOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_container.add_child(overlay)

	var background := ColorRect.new()
	background.color = Color(0, 0, 0, 1)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(background)

	var title := Label.new()
	title.text = "GENERATING FRACTAL SEED = %d" % seed_value
	title.position = Vector2(0, 210)
	title.size = Vector2(640, 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.9, 0.55, 0.1))
	overlay.add_child(title)

	_generation_label = Label.new()
	_generation_label.text = "working ..."
	_generation_label.position = Vector2(0, 248)
	_generation_label.size = Vector2(640, 24)
	_generation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_generation_label.add_theme_font_size_override("font_size", 14)
	_generation_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	overlay.add_child(_generation_label)

	var hint := Label.new()
	hint.text = "the growth pass draws ~2.6M PRNG values (well under a second here)"
	hint.position = Vector2(0, 282)
	hint.size = Vector2(640, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.45, 0.45, 0.45))
	overlay.add_child(hint)

func _process(_delta: float) -> void:
	if _generation_thread == null:
		return
	if _generation_thread.is_alive():
		var seconds := int((Time.get_ticks_msec() - _generation_started_ms) / 1000)
		if _generation_label != null:
			_generation_label.text = "working ... %ds" % seconds
		return

	var generator: FractalLevelGenerator = _generation_thread.wait_to_finish()
	_generation_thread = null
	_generation_label = null
	_pending_generator = generator
	_generation_failed = generator == null
	if _generation_failed:
		push_error("Level 09 generation failed; using the baked default map")
	change_state(GameState.MATCH_PLAYING)

func _exit_tree() -> void:
	if _generation_thread != null:
		_generation_thread.wait_to_finish()
		_generation_thread = null

# --- Online multiplayer flow ------------------------------------------------

func _show_online_menu() -> void:
	_online_match = false
	_online_game_over = false
	_cleanup_world()
	_cleanup_ui()
	var scene := load("res://src/ui/views/online_menu.tscn")
	if scene == null:
		return
	_online_menu_node = scene.instantiate() as OnlineMenuController
	_online_menu_node.message = _online_message
	_online_menu_node.host_requested.connect(func():
		# Host flow: choose the level first, then open the room.
		change_state(GameState.LEVEL_SELECT)
	)
	_online_menu_node.join_requested.connect(func():
		_online_message = ""
		change_state(GameState.ONLINE_CODE)
	)
	_online_menu_node.back_requested.connect(func():
		net.leave_room()
		_menu_index = MainMenuController.Item.START
		change_state(GameState.MAIN_MENU)
	)
	ui_container.add_child(_online_menu_node)

func _show_online_code() -> void:
	_cleanup_world()
	_cleanup_ui()
	var scene := load("res://src/ui/views/online_code.tscn")
	if scene == null:
		return
	_online_code_node = scene.instantiate() as OnlineCodeController
	_online_code_node.code_submitted.connect(func(code: String):
		_join_code = code
		net.join_room(code)
	)
	_online_code_node.back_requested.connect(func():
		net.leave_room()
		change_state(GameState.ONLINE_MENU)
	)
	ui_container.add_child(_online_code_node)

func _show_online_lobby() -> void:
	_cleanup_world()
	_cleanup_ui()
	var scene := load("res://src/ui/views/online_lobby.tscn")
	if scene == null:
		return
	# Host flow arrives from the level select while the room is still being
	# created (role NONE: the server has not answered yet); the guest only
	# reaches the lobby after joining (role GUEST).
	var host: bool = net.is_host() or not net.is_online()
	_online_lobby_node = scene.instantiate() as OnlineLobbyController
	# All fields are read by _build() when the node enters the tree.
	_online_lobby_node.is_host = host
	_online_lobby_node.room_code = net.room_code
	_online_lobby_node.peer_present = net.peer_present
	_online_lobby_node.connecting = host and net.room_code == ""
	_online_lobby_node.level_id = selected_level_id
	_online_lobby_node.start_requested.connect(func():
		if net.is_host() and net.peer_present:
			net.start_match(selected_level_id)
			if _online_test_no_match:
				# Online UI tests stop at the lobby: the arena/match layer is
				# exercised by test_net_match.
				_online_start_count += 1
				return
			_begin_online_match()
	)
	_online_lobby_node.leave_requested.connect(func():
		net.leave_room()
		_online_message = ""
		change_state(GameState.ONLINE_MENU)
	)
	ui_container.add_child(_online_lobby_node)
	_online_lobby_node.show_level(selected_level_id)
	if host:
		if net.room_code == "":
			# Ask the server for a room code; room_created fills it in and the
			# lobby keeps showing CONNESSIONE AL SERVER until then.
			_online_lobby_node.set_peer_present(net.peer_present)
			net.host_room()
		else:
			_online_lobby_node.set_room_code(net.room_code)
			_online_lobby_node.set_peer_present(net.peer_present)

func _on_room_created(code: String) -> void:
	if current_state == GameState.ONLINE_LOBBY and _online_lobby_node != null and net.is_host():
		_online_lobby_node.set_room_code(code)

func _on_room_joined(_code: String) -> void:
	if current_state == GameState.ONLINE_CODE:
		# The lobby opens right away; the host's level arrives with LOBBY_INFO
		# (until then the guest lobby shows IN ATTESA DEL LIVELLO, no thumbnail).
		_join_code = ""
		selected_level_id = -1
		change_state(GameState.ONLINE_LOBBY)

func _on_peer_joined() -> void:
	if net.is_host():
		# Tell the guest which level the room plays (again for a new guest).
		net.send_lobby_info(selected_level_id)
	if current_state == GameState.ONLINE_LOBBY and _online_lobby_node != null:
		_online_lobby_node.set_peer_present(true)

func _on_peer_left() -> void:
	if _online_match and not _online_game_over:
		# Opponent gone during the match: stop it and say so on the menu.
		# After the match (game over screen) the result was already shown and
		# the opponent simply leaving the room is not a disconnection error.
		_online_match = false
		_online_game_over = false
		net.leave_room()
		_online_message = "AVVERSARIO DISCONNESSO"
		change_state(GameState.ONLINE_MENU)
		return
	if current_state == GameState.ONLINE_LOBBY and _online_lobby_node != null:
		if _online_lobby_node.is_host:
			# Guest left in lobby: the room stays open and waits again.
			_online_lobby_node.set_peer_present(false)
		else:
			# Host left: the guest goes back with the message.
			_online_message = "HOST DISCONNESSO"
			change_state(GameState.ONLINE_MENU)

func _on_net_server_error(code: String) -> void:
	var text := OnlineScreenController.error_text(code)
	if current_state == GameState.ONLINE_CODE and _online_code_node != null:
		_online_code_node.on_server_error(text)
		return
	_online_message = text
	if current_state == GameState.ONLINE_LOBBY:
		# Room could not be opened (server down, server full): back to the
		# online menu with the message; the chosen level is kept.
		net.leave_room()
		change_state(GameState.ONLINE_MENU)
	elif current_state == GameState.ONLINE_MENU and _online_menu_node != null:
		_online_menu_node.set_message(text)

## Host: the guest never sent READY within the safety timeout. Cancel the
## match and go back to the online menu with a message.
func _on_online_ready_timeout() -> void:
	if not _online_match:
		return
	_online_match = false
	_online_game_over = false
	net.leave_room()
	_online_message = "AVVERSARIO NON PRONTO"
	change_state(GameState.ONLINE_MENU)

func _on_net_disconnected() -> void:
	if _online_match and not _online_game_over:
		_online_match = false
		_online_game_over = false
		_online_message = "CONNESSIONE PERSA"
		change_state(GameState.ONLINE_MENU)
	elif current_state == GameState.ONLINE_LOBBY or current_state == GameState.ONLINE_CODE:
		_online_message = "CONNESSIONE PERSA"
		change_state(GameState.ONLINE_MENU)

func _on_lobby_info_received(level_id: int) -> void:
	# Guest: the host's level arrives before anything else.
	selected_level_id = level_id
	if current_state == GameState.ONLINE_LOBBY and _online_lobby_node != null:
		_online_lobby_node.show_level(level_id)

func _on_start_match_received(level_id: int) -> void:
	# Guest: the host started the match.
	selected_level_id = level_id
	if _online_test_no_match:
		_online_start_count += 1
		return
	_begin_online_match()

## Shared entry for both online sides: host after fire in the lobby, guest on
## START_MATCH. Sends the match start to the guest when host.
func _begin_online_match() -> void:
	_online_match = true
	_online_game_over = false
	player_count = 2
	match_mode = MatchRulesService.Mode.WAR
	change_state(GameState.MATCH_PLAYING)

func _show_game_over() -> void:
	_cleanup_world()
	_cleanup_ui()

	var over_tex = load("res://assets/standard/ui/gameOver.png")
	if over_tex:
		var tex_rect = TextureRect.new()
		tex_rect.texture = over_tex
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		ui_container.add_child(tex_rect)

	var p1_score := int(last_result.get("score_p1", 0))
	var p2_score := int(last_result.get("score_p2", 0))
	var p_count := int(last_result.get("player_count", player_count))
	if p_count <= 1:
		var solo := Label.new()
		solo.text = "YOU GOT %d POINTS" % p1_score
		solo.position = Vector2(0, 250)
		solo.size = Vector2(640, 28)
		solo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		solo.add_theme_font_size_override("font_size", 20)
		solo.add_theme_color_override("font_color", Color(0.15, 0.15, 0.15))
		ui_container.add_child(solo)
	else:
		var entries: Array = [
			{"id": 1, "score": p1_score},
			{"id": 2, "score": p2_score}
		]
		entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a["score"]) > int(b["score"])
		)
		for i in range(entries.size()):
			var line := Label.new()
			line.text = "%d. PLAYER %d     %d" % [i + 1, int(entries[i]["id"]), int(entries[i]["score"])]
			line.position = Vector2(0, 248 + i * 26)
			line.size = Vector2(640, 28)
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			line.add_theme_font_size_override("font_size", 18)
			line.add_theme_color_override("font_color", Color(0.15, 0.15, 0.15))
			ui_container.add_child(line)

	var hint := Label.new()
	hint.text = "[ Press SPACE or ENTER to continue ]"
	hint.position = Vector2(0, 424)
	hint.size = Vector2(640, 18)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	ui_container.add_child(hint)

func _show_high_scores() -> void:
	_cleanup_world()
	_cleanup_ui()

	var bg_tex = load("res://assets/standard/ui/highScoreMenu.png")
	if bg_tex:
		var tex_rect = TextureRect.new()
		tex_rect.texture = bg_tex
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		ui_container.add_child(tex_rect)

	_add_high_score_column(HighScoreService.get_table, 118)
	_add_high_score_column(HighScoreService.war_table, 368)

	if _name_entry_active:
		var title := Label.new()
		title.text = "NEW HIGH SCORE - %d POINTS" % _high_score_score
		title.position = Vector2(0, 320)
		title.size = Vector2(640, 24)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 16)
		title.add_theme_color_override("font_color", Color(0.1, 0.35, 0.1))
		ui_container.add_child(title)

		_name_value_label = Label.new()
		_name_value_label.position = Vector2(0, 348)
		_name_value_label.size = Vector2(640, 24)
		_name_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_name_value_label.add_theme_font_size_override("font_size", 16)
		_name_value_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
		ui_container.add_child(_name_value_label)
		_update_name_label()

	var hint := Label.new()
	if _name_entry_active:
		hint.text = "TYPE YOUR NAME   [ENTER] ACCEPT   [ESC] USE PLAYER"
	else:
		hint.text = "[ ENTER / SPACE / ESC ] RETURN TO MENU"
	hint.position = Vector2(0, 424)
	hint.size = Vector2(640, 18)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))
	ui_container.add_child(hint)

func _add_high_score_column(table: Array, x: float) -> void:
	for i in range(table.size()):
		var entry: Dictionary = table[i]
		var row := Label.new()
		row.text = "%2d  %-6s %d" % [i + 1, str(entry.get("name", "?")), int(entry.get("score", 0))]
		row.position = Vector2(x, 187 + i * 14)
		row.size = Vector2(190, 14)
		row.add_theme_font_size_override("font_size", 9)
		row.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
		ui_container.add_child(row)

	var submitted := Label.new()
	submitted.text = ""
	if _last_submitted_rank > 0 and table == HighScoreService.table_for(_high_score_mode):
		submitted.text = "NEW ENTRY: RANK %d" % _last_submitted_rank
	submitted.position = Vector2(x, 336)
	submitted.size = Vector2(190, 14)
	submitted.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	submitted.add_theme_font_size_override("font_size", 9)
	submitted.add_theme_color_override("font_color", Color(0.55, 0.1, 0.1))
	ui_container.add_child(submitted)

func _update_name_label() -> void:
	if _name_value_label == null:
		return
	var shown := _name_buffer if not _name_buffer.is_empty() else "PLAYER"
	_name_value_label.text = "NAME: %s_" % shown

func _submit_high_score() -> void:
	var name := _name_buffer
	if name.strip_edges().is_empty():
		name = "PLAYER"
	_last_submitted_rank = HighScoreService.submit(_high_score_mode, _high_score_score, name)
	_name_entry_active = false
	_show_high_scores()

func _cleanup_ui() -> void:
	_name_value_label = null
	_generation_label = null
	for child in ui_container.get_children():
		child.queue_free()

func _cleanup_world() -> void:
	for child in world_container.get_children():
		child.queue_free()
	active_arena_node = null

func _on_game_started(_mode: int) -> void:
	pass

func _on_match_finished(result: Dictionary) -> void:
	if current_state != GameState.MATCH_PLAYING or _online_game_over:
		# Only a running match can finish; late or stray emissions (e.g. after
		# the arena was torn down) are ignored. On the online game-over screen
		# _online_game_over also blocks a second result from replacing the one
		# already shown.
		return
	last_result = result.duplicate(true)
	last_winner_id = int(result.get("winner_id", 0))
	if _online_match:
		_online_game_over = true
	change_state(GameState.GAME_OVER)

func _continue_from_game_over() -> void:
	if _online_game_over or (_online_match and net.is_online()):
		# Online: no high scores; close the room and go back to the menu.
		_online_match = false
		_online_game_over = false
		net.leave_room()
		_online_message = ""
		change_state(GameState.ONLINE_MENU)
		return
	var p_count := int(last_result.get("player_count", player_count))
	var best := int(last_result.get("score_p1", 0))
	if p_count > 1:
		best = maxi(best, int(last_result.get("score_p2", 0)))
	_high_score_mode = int(last_result.get("mode", MatchRulesService.Mode.GET))
	_high_score_score = best
	_last_submitted_rank = 0
	if best > 0 and HighScoreService.qualifies(_high_score_mode, best):
		_name_entry_active = true
		_name_buffer = ""
	else:
		_name_entry_active = false
	change_state(GameState.HIGH_SCORES)

func _pause_game() -> void:
	if _paused:
		return
	_paused = true
	get_tree().paused = true
	EventBus.game_paused.emit(true)

	_pause_overlay = Control.new()
	_pause_overlay.name = "PauseOverlay"
	_pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_container.add_child(_pause_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.add_child(dim)

	var tex := load("res://assets/standard/ui/exitLevel.png") as Texture2D
	if tex:
		var image := TextureRect.new()
		image.texture = tex
		image.position = Vector2(320 - 142, 220)
		image.size = Vector2(284, 48)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_pause_overlay.add_child(image)

	var hint := Label.new()
	hint.text = "Y / GUN: exit level      N / any key: resume"
	hint.position = Vector2(0, 280)
	hint.size = Vector2(640, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))
	_pause_overlay.add_child(hint)

func _resume_game() -> void:
	if not _paused:
		return
	_paused = false
	get_tree().paused = false
	if _pause_overlay != null and is_instance_valid(_pause_overlay):
		_pause_overlay.queue_free()
	_pause_overlay = null
	EventBus.game_paused.emit(false)

func _handle_name_entry(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key_event := event as InputEventKey
	match key_event.keycode:
		KEY_ENTER, KEY_KP_ENTER:
			_submit_high_score()
		KEY_ESCAPE:
			_name_buffer = ""
			_submit_high_score()
		KEY_BACKSPACE:
			if not _name_buffer.is_empty():
				_name_buffer = _name_buffer.substr(0, _name_buffer.length() - 1)
				_update_name_label()
		_:
			var code := key_event.unicode
			if code >= 32 and code < 127 and _name_buffer.length() < 12:
				_name_buffer += String.chr(code)
				_update_name_label()

func _save_screenshot() -> void:
	var image := get_viewport().get_texture().get_image()
	if image == null:
		return
	var index := 1
	while FileAccess.file_exists("user://Head-On %02d.bmp" % index):
		index += 1
	var path := "user://Head-On %02d.bmp" % index
	if _write_bmp(image, path) == OK:
		print("[Open-HeadOn] screenshot: ", ProjectSettings.globalize_path(path))

## Godot 4 has no Image.save_bmp, so write the original 24-bit BMP format by
## hand (bottom-up BGR rows, 4-byte aligned).
func _write_bmp(image: Image, path: String) -> Error:
	image.convert(Image.FORMAT_RGB8)
	var width := image.get_width()
	var height := image.get_height()
	var pixels := image.get_data()
	var row_bytes := width * 3
	var row_stride := (row_bytes + 3) & ~3
	var image_size := row_stride * height
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

	var header := PackedByteArray()
	header.resize(54)
	header[0] = 0x42 # 'B'
	header[1] = 0x4D # 'M'
	header.encode_u32(2, 54 + image_size)
	header.encode_u32(10, 54)
	header.encode_u32(14, 40)
	header.encode_u32(18, width)
	header.encode_u32(22, height)
	header.encode_u16(26, 1)
	header.encode_u16(28, 24)
	header.encode_u32(34, image_size)
	header.encode_u32(38, 2835)
	header.encode_u32(42, 2835)
	file.store_buffer(header)

	var row := PackedByteArray()
	row.resize(row_stride) # padding bytes stay zero
	for y in range(height - 1, -1, -1):
		var source := y * row_bytes
		for x in range(width):
			var i := source + x * 3
			row[x * 3] = pixels[i + 2]
			row[x * 3 + 1] = pixels[i + 1]
			row[x * 3 + 2] = pixels[i]
		file.store_buffer(row)
	file.close()
	return OK

func _input(event: InputEvent) -> void:
	# Runs even while paused; tracks which physical Shift / Ctrl / Alt is held
	# for the side-bound gun mappings (see ControlsService).
	KeyboardStateService.handle_event(event)

func _notification(what: int) -> void:
	# Losing focus must not leave a modifier stuck "down" (Alt+Tab while
	# holding Shift would otherwise keep the gun firing).
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		KeyboardStateService.reset()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F12:
		_save_screenshot()
		return

	# Generation blocks level selection while it runs; F12 still works.
	if _generation_thread != null:
		return

	if _paused:
		if event is InputEventKey and event.pressed:
			var key_event := event as InputEventKey
			if key_event.keycode == KEY_Y or key_event.keycode == KEY_SHIFT \
					or ControlsService.event_matches_action(event, "p1_gun") \
					or ControlsService.event_matches_action(event, "p2_gun"):
				_resume_game()
				change_state(GameState.LEVEL_SELECT)
				return
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
			if event.is_pressed():
				_resume_game()
		return

	if current_state == GameState.SPLASH:
		if event.is_pressed():
			change_state(GameState.MAIN_MENU)
	elif current_state == GameState.MATCH_PLAYING:
		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.keycode == KEY_ESCAPE and event.is_pressed()):
			if _online_match:
				# Online matches cannot be paused: Escape leaves the room.
				_online_match = false
				_online_game_over = false
				net.leave_room()
				_online_message = ""
				change_state(GameState.ONLINE_MENU)
			else:
				_pause_game()
	elif current_state == GameState.GAME_OVER:
		if event.is_pressed():
			if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
				_continue_from_game_over()
	elif current_state == GameState.HIGH_SCORES:
		if _name_entry_active:
			_handle_name_entry(event)
		elif event.is_pressed():
			if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
				change_state(GameState.MAIN_MENU)
