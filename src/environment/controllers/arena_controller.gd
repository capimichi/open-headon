class_name ArenaController
extends Node2D

## Match arena: builds the original single / vertical / horizontal bezel views,
## loads the logical level map, and hosts the ships, foreground and HUD.

const LAYOUTS := {
	"single": {
		"frame": "frames640",
		"views": [Rect2i(8, 8, 624, 439)]
	},
	"vertical": {
		"frame": "framev640",
		"views": [Rect2i(8, 8, 308, 418), Rect2i(324, 8, 308, 418)]
	},
	"horizontal": {
		"frame": "frameh640",
		"views": [Rect2i(8, 4, 624, 215), Rect2i(8, 242, 624, 215)]
	}
}

## FUN_004081e0 (0x408227-0x408368): the logical view rectangles of the
## original (DAT_00429960 + 0x24*i, 9 dwords per player) in world coordinates.
## They are the hit-test rectangles of the bullet terrain branch
## (FUN_00405ab0, 0x405d2f-0x405e51) and the draw clip of the original, not
## the bezel rects used by LAYOUTS above. Every frame the x/y of each live
## ship's rectangle is recomputed from its position (see _update_view_rects).
const VIEW_RECTS := {
	"single": [Rect2i(20, 20, 624, 440)],
	"vertical": [Rect2i(20, 20, 308, 419), Rect2i(20, 20, 308, 419)],
	"horizontal": [Rect2i(0, 0, 624, 216), Rect2i(0, 0, 624, 216)]
}

# FUN_0040b660: per-player sprite colours 0xC1/0xC2 and 0xCB/0xFD.
const P1_PRIMARY := Color8(0x00, 0xc0, 0xa0)
const P1_SECONDARY := Color8(0x00, 0x60, 0x50)
const P2_PRIMARY := Color8(0xff, 0x00, 0x00)
const P2_SECONDARY := Color8(0x80, 0x22, 0x00)

@export var current_level_id: int = 0
@export var player_count: int = 2
@export var layout: String = "vertical"
@export var game_mode: int = MatchRulesService.Mode.GET
## Set by MainGameController when level 09 is started with an F11 seed: the
## arena then uses the freshly generated collision/visual maps instead of the
## baked default-seed assets.
var generator_override: FractalLevelGenerator = null
## Online match (WAR 1v1): one single-view viewport with the camera on the
## local ship (host = player 1, guest = player 2); both ships are spawned.
## On the guest both ships are replicas driven by MatchNetwork snapshots.
var online: bool = false
var local_player_id: int = 1
## Room service passed by MainGameController (null offline); MatchNetwork uses
## it for the binary channel and the client-side room signals.
var net: Node = null
## Host only: true while waiting for the guest READY (and after the match is
## over). Frozen ships emit nothing and consume no fuel/timer.
var simulation_paused: bool = false
## Host only: input queue of the guest's ship (player 2).
var remote_input: RemoteInputSource = null
var match_network: MatchNetwork = null
## Group of this arena's ships: physics lookups (contact, respawn, projectile
## hits, particle pushes) stay inside one arena even if several run in the same
## process (two-player online tests).
var ship_group: String = "ships"

var ship_scene = preload("res://src/ship/views/ship.tscn")
var hud_scene = preload("res://src/ui/views/original_bezel_hud.tscn")
var star_sheet = preload("res://assets/standard/combat/sprites.png")

var level_map: LevelMapService = null
var platforms: Array = []
var ships: Array[ShipController] = []
var viewports: Array[SubViewport] = []
var cameras: Array[Camera2D] = []
var world_root: Node2D = null
## Shared 1500-entry thrust/bubble pool, as in the original's two arrays.
var particle_pool: ParticlePool = null
var hud: OriginalBezelHudController = null
var map_size: Vector2i = Vector2i.ZERO
## Current logical view rectangle per ship (one entry per ship index), as the
## original's DAT_00429960 table. Frozen at the last value while a ship is
## dead/in respawn, exactly like the original (recomputed only when the
## respawn timer be3c is 0).
var view_rects: Array[Rect2i] = []

var match_rules: MatchRulesService = null
var star_sprite: Sprite2D = null
var star_label: BitmapText = null
## FUN_00403e10: the star pseudo-ship shares DAT_0043becc with the ships.
## It starts at 0x1f400 once per match (no reset when the star respawns) and
## loses ftol(dt * 250) per frame; GET ME! shows while bit 0x2000 is set.
var star_label_timer: int = 0x1f400
var _match_finished_sent: bool = false

@onready var world_layer: CanvasLayer = $WorldLayer
@onready var frame_layer: CanvasLayer = $FrameLayer
@onready var hud_layer: CanvasLayer = $HudLayer

func _ready() -> void:
	add_to_group("arena")
	ship_group = "ships_%d" % get_instance_id()
	if online:
		# Online is WAR 1v1 only: full single view, camera on the local ship.
		game_mode = MatchRulesService.Mode.WAR
		player_count = 2
		layout = "single"
	if game_mode != MatchRulesService.Mode.WAR:
		game_mode = MatchRulesService.Mode.GET
	if player_count <= 1:
		player_count = 1
		game_mode = MatchRulesService.Mode.GET
		layout = "single"
	elif game_mode == MatchRulesService.Mode.WAR:
		player_count = 2
	elif not LAYOUTS.has(layout) or layout == "single":
		layout = "vertical"
	match_rules = MatchRulesService.new(game_mode, player_count)
	EventBus.explosion_occurred.connect(_on_explosion_occurred)
	EventBus.shrapnel_requested.connect(_on_shrapnel_requested)
	EventBus.frag_burst_requested.connect(_on_frag_burst_requested)
	EventBus.hit_puffs_requested.connect(_on_hit_puffs_requested)
	EventBus.dust_puffs_requested.connect(_on_dust_puffs_requested)
	EventBus.shape_burst_requested.connect(_on_shape_burst_requested)
	EventBus.splash_requested.connect(_on_splash_requested)
	EventBus.boost_requested.connect(_on_boost_requested)
	EventBus.player_eliminated.connect(_on_player_eliminated)
	_build_views()
	load_level(current_level_id)
	if online:
		match_network = MatchNetwork.new()
		match_network.name = "MatchNetwork"
		match_network.arena = self
		match_network.net = net
		add_child(match_network)
		if match_network.is_host:
			# Freeze the host until the guest's arena is built (READY).
			set_simulation_paused(true)

func _physics_process(delta: float) -> void:
	if online:
		_follow_local_camera()
	else:
		for i in range(mini(ships.size(), cameras.size())):
			var ship := ships[i]
			if is_instance_valid(ship) and is_instance_valid(cameras[i]):
				cameras[i].position = ship.position

	if simulation_paused or match_rules == null or match_rules.match_over:
		return
	_update_view_rects()
	star_label_timer = maxi(0, star_label_timer
			- int(floorf(delta * 72.0 * 250.0)))
	if match_rules.is_get():
		_update_get(delta)
	else:
		EventBus.timer_updated.emit(0, false)

## FUN_00405ab0/0x402bb2-0x402d12: every frame, for each ship whose respawn
## timer is 0 (alive in the port), x = ftol(ship.x) - w/2 (integer half) and
## y = ftol(ship.y) - h/2, clamped to [0, map - size - 1] on both axes. Dead
## ships keep their last rectangle.
func _update_view_rects() -> void:
	var base: Array = VIEW_RECTS.get(layout, VIEW_RECTS["single"])
	view_rects.resize(ships.size())
	for i in range(ships.size()):
		var def: Rect2i = base[mini(i, base.size() - 1)]
		var ship := ships[i]
		if ship == null or not is_instance_valid(ship) or not ship.state.is_alive:
			if i >= view_rects.size() or view_rects[i].size == Vector2i.ZERO:
				view_rects[i] = def
			continue
		var half_w := def.size.x >> 1
		var half_h := def.size.y >> 1
		var x := floori(ship.global_position.x) - half_w
		var y := floori(ship.global_position.y) - half_h
		if x < 0:
			x = 0
		if x >= map_size.x - def.size.x:
			x = maxi(0, map_size.x - def.size.x - 1)
		if y < 0:
			y = 0
		if y >= map_size.y - def.size.y:
			y = maxi(0, map_size.y - def.size.y - 1)
		view_rects[i] = Rect2i(x, y, def.size.x, def.size.y)

## FUN_00405ab0 terrain branch: true when the integer point (ftol(x), ftol(y))
## falls strictly inside the logical view rectangle of any player:
## 0 < px - rect.x < w - 1 and 0 < py - rect.y < h - 1 (0x405d77-0x405d99).
func view_rect_hit(point: Vector2) -> bool:
	var px := floori(point.x)
	var py := floori(point.y)
	for rect in view_rects:
		var dx := px - rect.position.x
		var dy := py - rect.position.y
		if dx > 0 and dy > 0 and dx < rect.size.x - 1 and dy < rect.size.y - 1:
			return true
	return false

## Online: the single camera follows the local player's ship.
func _follow_local_camera() -> void:
	if cameras.is_empty() or ships.is_empty():
		return
	var index := clampi(local_player_id - 1, 0, ships.size() - 1)
	var ship := ships[index]
	if is_instance_valid(ship) and is_instance_valid(cameras[0]):
		cameras[0].position = ship.position

## Host pre-READY freeze: ships, particle pool and projectiles stop processing
## (no side effects: nothing is reset, the state is simply not advanced).
func set_simulation_paused(paused: bool) -> void:
	simulation_paused = paused
	for ship in ships:
		if is_instance_valid(ship):
			ship.set_physics_process(not paused)
	if particle_pool != null:
		particle_pool.set_physics_process(not paused)
	if world_root != null:
		for child in world_root.get_children():
			if child is ProjectileController:
				child.set_physics_process(not paused)

func set_layout(new_layout: String) -> void:
	if online:
		return

	if not LAYOUTS.has(new_layout):
		return
	if new_layout == "single":
		player_count = 1
		game_mode = MatchRulesService.Mode.GET
	else:
		if game_mode == MatchRulesService.Mode.WAR:
			player_count = 2
		elif player_count < 2:
			player_count = 2
	layout = new_layout
	if match_rules:
		match_rules.player_count = player_count
		if player_count == 1:
			match_rules.mode = MatchRulesService.Mode.GET
	_build_views()
	_ensure_ship_count()
	_update_view_rects()

func _ensure_ship_count() -> void:
	if level_map == null:
		return
	while ships.size() > player_count:
		var extra: ShipController = ships.pop_back()
		extra.queue_free()
	var data := LevelLoaderService.get_level_data(current_level_id)
	if data.is_empty():
		return
	var spawns: Array = data["spawns"]
	while ships.size() < player_count:
		var index := ships.size()
		var p_id := index + 1
		_spawn_ship(p_id, _spawn_position_for(index, spawns))

func _build_views() -> void:
	if world_root == null:
		world_root = Node2D.new()
		world_root.name = "WorldRoot"
	elif world_root.get_parent() != null:
		world_root.reparent(self)

	_clear_children(world_layer)
	_clear_children(frame_layer)
	_clear_children(hud_layer)
	viewports.clear()
	cameras.clear()

	var layout_def: Dictionary = LAYOUTS[layout]
	var views: Array = layout_def["views"]
	var count := mini(player_count, views.size())
	for i in range(count):
		var rect: Rect2i = views[i]
		var container := SubViewportContainer.new()
		container.name = "ViewportContainerP%d" % (i + 1)
		container.position = Vector2(rect.position)
		container.size = Vector2(rect.size)
		container.stretch = true
		container.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var viewport := SubViewport.new()
		viewport.name = "ViewportP%d" % (i + 1)
		viewport.size = rect.size
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		viewport.handle_input_locally = false
		container.add_child(viewport)
		world_layer.add_child(container)

		if i == 0:
			if world_root.get_parent() != null:
				world_root.reparent(viewport)
			else:
				viewport.add_child(world_root)
		else:
			viewport.world_2d = viewports[0].world_2d

		var camera := Camera2D.new()
		camera.name = "CameraP%d" % (i + 1)
		camera.position_smoothing_enabled = false
		viewport.add_child(camera)
		camera.make_current()

		viewports.append(viewport)
		cameras.append(camera)

	_build_frame(str(layout_def["frame"]))
	_build_hud()
	_update_camera_limits()
	_focus_cameras()

func _build_frame(frame_name: String) -> void:
	var texture := load("res://assets/standard/ui/%s.png" % frame_name) as Texture2D
	var frame_rect := TextureRect.new()
	frame_rect.name = "BezelFrame"
	frame_rect.texture = texture
	frame_rect.position = Vector2.ZERO
	frame_rect.size = Vector2(640, 480)
	frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_rect.stretch_mode = TextureRect.STRETCH_SCALE
	frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame_layer.add_child(frame_rect)

func _build_hud() -> void:
	var instance = hud_scene.instantiate()
	hud_layer.add_child(instance)
	hud = instance as OriginalBezelHudController
	if hud:
		hud.configure(layout, player_count, game_mode,
				local_player_id if online else 0)

func _update_camera_limits() -> void:
	if map_size == Vector2i.ZERO:
		return
	for camera in cameras:
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = map_size.x
		camera.limit_bottom = map_size.y
		camera.limit_smoothed = false

func _focus_cameras() -> void:
	if online:
		_follow_local_camera()
		for camera in cameras:
			if is_instance_valid(camera):
				camera.reset_smoothing()
		return
	for i in range(mini(ships.size(), cameras.size())):
		if is_instance_valid(ships[i]) and is_instance_valid(cameras[i]):
			cameras[i].position = ships[i].position
			cameras[i].reset_smoothing()

func load_level(level_id: int) -> void:
	current_level_id = level_id
	var data := LevelLoaderService.get_level_data(level_id)
	var background_texture: Texture2D = null
	var spawns: Array = []

	if generator_override != null:
		# Custom F11 seed: build both maps in memory (no baked asset).
		level_map = generator_override.build_level_map(level_id)
		if level_map == null:
			push_error("ArenaController: cannot build generated map")
			return
		map_size = Vector2i(generator_override.width, generator_override.height)
		background_texture = ImageTexture.create_from_image(
				generator_override.build_visual_image())
		platforms = level_map.find_platforms()
		spawns = _generated_spawns()
	else:
		if data.is_empty():
			push_error("ArenaController: no metadata for level " + str(level_id))
			return

		level_map = LevelLoaderService.get_level_map(level_id)
		if level_map == null:
			push_error("ArenaController: no logical map for level " + str(level_id))
			return
		map_size = Vector2i(int(data["width"]), int(data["height"]))
		platforms = level_map.find_platforms()
		background_texture = load(str(data["map_texture"])) as Texture2D
		spawns = data["spawns"]

	_clear_children(world_root)
	ships.clear()

	var background := Sprite2D.new()
	background.name = "Background"
	background.texture = background_texture
	background.centered = false
	background.z_index = -10
	world_root.add_child(background)

	# Generated fractal maps have no foreground (0x40) cells.
	if generator_override == null:
		var foreground_texture := level_map.create_foreground_texture(str(data["map_texture"]))
		if foreground_texture != null:
			var foreground := Sprite2D.new()
			foreground.name = "Foreground"
			foreground.texture = foreground_texture
			foreground.centered = false
			foreground.z_index = 10
			world_root.add_child(foreground)

	particle_pool = ParticlePool.new()
	particle_pool.name = "ParticlePool"
	particle_pool.level_map = level_map
	particle_pool.ships_group = ship_group
	# The original updates/draws both pools after the whole viewport composite
	# (FUN_004060a0/FUN_00406400 run after FUN_004037a0), so particles are the
	# last world pass: above the foreground (10) and above the port's explosion
	# stand-in (20), otherwise shrapnel would be hidden by the flash.
	particle_pool.z_index = 21
	# FUN_00406400 runs after the ships moved in the original frame, so the
	# exhaust push lands on the velocity used by the next frame: process the
	# pool after the ship nodes (priority 0).
	particle_pool.process_priority = 10
	if online:
		if local_player_id == 1:
			# Host: replicate the shapes/dust spawned inside the pool.
			particle_pool.net_capture = true
		else:
			# Guest: draw only, no gameplay effects (host snapshots/events).
			particle_pool.visual_only = true
	world_root.add_child(particle_pool)

	# Online always spawns both ships even though the single view has one view.
	var spawn_count := player_count if online \
			else mini(player_count, LAYOUTS[layout]["views"].size())
	for i in range(spawn_count):
		_spawn_ship(i + 1, _spawn_position_for(i, spawns))

	_update_view_rects()
	_update_camera_limits()
	_focus_cameras()
	if match_rules:
		match_rules.timer = MatchRulesService.TIMER_START
		match_rules.star_active = false
		match_rules.star_anim_time = 0.0
		match_rules.match_over = false
	_match_finished_sent = false
	star_sprite = null
	star_label = null
	_create_star_node()
	EventBus.timer_updated.emit(match_rules.displayed_seconds() if match_rules else 0, false)
	EventBus.level_loaded.emit(level_id)

## Same convention as level_metadata.json: 32 px inside the run, 8 px above the
## top row (FUN_00411640 stores row - 8), in find_platforms() (scan) order.
func _generated_spawns() -> Array:
	var out: Array = []
	for plat in platforms:
		out.append({
			"x": int(plat["x_start"]) + 32,
			"y": int(plat["y"]) - 8,
		})
	return out

func _spawn_position_for(index: int, spawns: Array) -> Vector2:
	if index < spawns.size():
		return Vector2(float(spawns[index]["x"]), float(spawns[index]["y"]))
	# Fallback: middle of the first free platform.
	if not platforms.is_empty():
		var plat: Dictionary = platforms[index % platforms.size()]
		var x := (float(plat["x_start"]) + float(plat["x_end"])) * 0.5
		return Vector2(x, float(plat["y"]) - 8.0)
	return map_size * 0.5

func _spawn_ship(p_id: int, spawn_position: Vector2) -> void:
	var ship := ship_scene.instantiate() as ShipController
	ship.name = "ShipP%d" % p_id
	ship.player_id = p_id
	ship.player_primary = P1_PRIMARY if p_id == 1 else P2_PRIMARY
	ship.player_secondary = P1_SECONDARY if p_id == 1 else P2_SECONDARY
	ship.position = spawn_position
	ship.match_rules = match_rules
	ship.particle_pool = particle_pool
	ship.ships_group = ship_group
	if online:
		if local_player_id == 1:
			# Host: the guest's ship reads the RemoteInputSource pushed by
			# MatchNetwork; the host's own ship keeps its LocalInputSource.
			if p_id != 1:
				remote_input = RemoteInputSource.new()
				ship.input_source = remote_input
		else:
			# Guest: both ships are replicas driven by snapshots.
			ship.replica = true
	ship.setup_level(level_map, platforms, spawn_position)
	world_root.add_child(ship)
	ships.append(ship)

func _create_star_node() -> void:
	if world_root == null:
		return
	# FUN_00403e10 draws 24x24 cells from row 0xea (234) of the sheet, with
	# the cell top-left at (int(x) - 12, int(y) - 12).
	star_sprite = Sprite2D.new()
	star_sprite.name = "GetMeStar"
	star_sprite.texture = star_sheet
	star_sprite.region_enabled = true
	star_sprite.region_rect = Rect2(0, 234, 24, 24)
	star_sprite.centered = false
	star_sprite.z_index = 5
	star_sprite.visible = false
	world_root.add_child(star_sprite)

	# The GET ME! label is FUN_0040a540(x - 6, y - 10, 1, 1, 200, 0xc0, ...)
	# where (x, y) is the sprite top-left; colours 200/192 are the sprite
	# palette entries #eeb300 and #00382f (frames640.bear, loaded at 0xc0).
	star_label = BitmapText.new()
	star_label.name = "GetMeLabel"
	star_label.text = "GET ME!"
	star_label.position = Vector2(-6, -10)
	star_label.pixel_scale = 1
	star_label.spacing = 1
	star_label.primary_color = Color8(0xee, 0xb3, 0x00)
	star_label.secondary_color = Color8(0x00, 0x38, 0x2f)
	star_sprite.add_child(star_label)

func _update_get(delta: float) -> void:
	if match_rules == null or level_map == null:
		return

	if not match_rules.star_active:
		var spot: Variant = level_map.find_free_spot(MatchRulesService.STAR_BOX, MatchRulesService.STAR_BOX)
		if spot != null:
			match_rules.star_active = true
			match_rules.star_position = (spot as Vector2) + Vector2.ONE
			match_rules.star_anim_time = 0.0
			EventBus.star_spawned.emit(match_rules.star_position)

	var had_star := match_rules.star_active
	var star_x := floori(match_rules.star_position.x)
	var star_y := floori(match_rules.star_position.y)

	for ship in ships:
		if not is_instance_valid(ship) or not ship.state.is_alive:
			continue
		if ship.position.distance_to(match_rules.star_position) <= MatchRulesService.STAR_PICKUP_RADIUS:
			_collect_star(ship)
			break

	# 0x402e77-0x402f2e: while the star is active (spawn included, collection
	# frame included) the original emits one FUN_00408f10 type-0x10 puff from
	# the integer-truncated star position with owner 0, after the pickup test.
	if had_star:
		EventBus.hit_puffs_requested.emit(
			Vector2(float(star_x), float(star_y)), 1, 0
		)

	match_rules.advance_star_animation(delta)
	_update_star_view()

	var expired := match_rules.tick(delta)
	if match_rules.consume_tick_sound():
		EventBus.play_sfx_requested.emit("tick", match_rules.star_position)
	EventBus.timer_updated.emit(match_rules.displayed_seconds(), match_rules.star_active)
	if expired:
		_finish_match("timer")

func _update_star_view() -> void:
	if star_sprite == null or match_rules == null:
		return
	star_sprite.visible = match_rules.star_active
	if star_label != null:
		star_label.visible = (star_label_timer & 0x2000) != 0
	if not match_rules.star_active:
		return
	# The original truncates the star position to integer pixels and draws the
	# 24x24 cell centred on it.
	star_sprite.position = Vector2(
		floorf(match_rules.star_position.x) - 12.0,
		floorf(match_rules.star_position.y) - 12.0
	)
	var frame := match_rules.star_frame()
	star_sprite.region_rect = Rect2(frame * 24, 234, 24, 24)

func _collect_star(ship: ShipController) -> void:
	if match_rules == null or not match_rules.star_active:
		return
	match_rules.star_active = false
	if star_sprite:
		star_sprite.visible = false
	ship.state.score += MatchRulesService.GET_STAR_POINTS
	EventBus.score_updated.emit(ship.player_id, ship.state.score)
	EventBus.star_collected.emit(ship.player_id, MatchRulesService.GET_STAR_POINTS)
	EventBus.play_sfx_requested.emit("getit", ship.position)

func _on_player_eliminated(_player_id: int) -> void:
	if online and local_player_id != 1:
		# Guest: the end of the match arrives only as MATCH_RESULT from the
		# host (never from a local EventBus emission).
		return
	if match_rules == null or match_rules.match_over or _match_finished_sent:
		return
	_finish_match("elimination")

func _finish_match(reason: String) -> void:
	if match_rules == null or _match_finished_sent:
		return
	_match_finished_sent = true
	match_rules.match_over = true

	var scores: Dictionary = {}
	for ship in ships:
		if is_instance_valid(ship):
			scores[ship.player_id] = ship.state.score
	var p1_score := int(scores.get(1, 0))
	var p2_score := int(scores.get(2, 0))
	var winner := 0
	if player_count >= 2:
		if p1_score > p2_score:
			winner = 1
		elif p2_score > p1_score:
			winner = 2
	elif p1_score > 0:
		winner = 1

	var result := {
		"mode": game_mode,
		"player_count": player_count,
		"winner_id": winner,
		"reason": reason,
		"score_p1": p1_score,
		"score_p2": p2_score
	}
	EventBus.match_finished.emit(result)


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func _on_shrapnel_requested(
		pos: Vector2, count: int, base_velocity: Vector2
	) -> void:
	if particle_pool != null:
		particle_pool.emit_shrapnel(pos, count, base_velocity)

func _on_frag_burst_requested(pos: Vector2, base_velocity: Vector2) -> void:
	if particle_pool != null:
		particle_pool.emit_frag_burst(pos, base_velocity)

func _on_hit_puffs_requested(pos: Vector2, count: int, owner_id: int) -> void:
	if particle_pool != null:
		particle_pool.emit_hit_puffs(pos, count, owner_id)

func _on_dust_puffs_requested(pos: Vector2, count: int) -> void:
	if particle_pool != null:
		particle_pool.emit_dust_puffs(pos, count)

func _on_shape_burst_requested(pos: Vector2, vel: Vector2, owner_id: int) -> void:
	if particle_pool != null:
		particle_pool.emit_death_burst(pos, vel, owner_id)

func _on_splash_requested(pos: Vector2, count: int) -> void:
	if particle_pool != null:
		particle_pool.emit_splash(pos, count)

func _on_boost_requested(pos: Vector2, ship_velocity: Vector2,
		angle_degrees: float, _owner_id: int) -> void:
	if particle_pool != null:
		particle_pool.emit_boost(pos, ship_velocity, angle_degrees)

func _on_explosion_occurred(pos: Vector2, radius: float) -> void:
	if world_root == null:
		return
	var effect := Node2D.new()
	effect.name = "Explosion"
	effect.position = pos
	effect.z_index = 20

	var polygon := Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(16):
		var angle := TAU * float(i) / 16.0
		points.append(Vector2(cos(angle), sin(angle)) * maxf(8.0, radius * 0.5))
	polygon.polygon = points
	polygon.color = Color(1.0, 0.65, 0.15, 0.9)
	effect.add_child(polygon)
	world_root.add_child(effect)

	var tween := effect.create_tween()
	tween.tween_property(effect, "scale", Vector2(2.0, 2.0), 0.35)
	tween.parallel().tween_property(effect, "modulate:a", 0.0, 0.35)
	tween.tween_callback(effect.queue_free)

func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_F1:
			set_layout("single")
		KEY_F2:
			set_layout("vertical")
		KEY_F3:
			set_layout("horizontal")
