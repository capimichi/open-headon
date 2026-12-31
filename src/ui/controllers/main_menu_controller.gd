class_name MainMenuController
extends Control

## Main menu, original state 2 (0x40fd90).
##
## `mainMenu.png` carries the static labels. The engine re-blits it every frame
## and then draws, on top:
##   - the PLAYER value strip from the `mainMenu2` sheet at (225, 141),
##     band "1-PLAYER" (rows 0..20) or "2-PLAYER" (rows 20..40);
##   - the MODE value strip at (226, 176), band "MODE: GET!" (rows 61..81) or
##     "MODE: WAR!" (rows 40..61); WAR is only shown with two players;
##   - the selection marker: sprite-sheet frame 16 (a 24x24 arrow) drawn at
##     the item's centre and mirrored at 640 - x, with the pixels that the
##     original maps to palette indices 0xC1/0xC2 recoloured from a grey ramp
##     (palette entries 127 down to 88, then back to 127).
##
## Item centres are the original constants DAT_00460780 / DAT_00460870
## (indices 0..5). The cursor starts on START (index 3). Down/up move it and
## the fire button activates the item; the original ignores input until its
## frame counter reaches 30 (dt = 1.2 per 60 Hz frame) and resets it on every
## action, which also gives the 30-unit key repeat when a key is held. Escape
## closes the game.

signal start_requested
signal options_requested
signal high_scores_requested
signal exit_requested

enum Item { PLAYER, MODE, OPTIONS, START, HIGHSCORE, EXIT }
const ITEM_COUNT: int = 6

## Selection marker centres, in the original order.
const MARKER_X: Array[int] = [227, 203, 234, 253, 208, 266]
const MARKER_Y: Array[int] = [151, 186, 221, 255, 327, 361]
const MARKER_HALF: int = 12
const MIRROR_AXIS: int = 320

## Value blits: destination origin and mainMenu2 sheet bands (191 px wide).
const PLAYER_VALUE_POS := Vector2(225, 141)
const MODE_VALUE_POS := Vector2(226, 176)
const PLAYER_BAND_ONE := Rect2i(0, 0, 191, 20)
const PLAYER_BAND_TWO := Rect2i(0, 20, 191, 20)
const MODE_BAND_WAR := Rect2i(0, 40, 191, 21)
const MODE_BAND_GET := Rect2i(0, 61, 191, 20)

## MODE choice (online multiplayer is a port addition: the original had only
## GET and WAR). The value strip holds "MODE: GET!" / "MODE: WAR!" and covers
## the baked "MODE:" label of mainMenu.png; MULTIPLAYER does not fit in the
## strip, so the strip is hidden and the whole value "MODE: MULTIPLAYER" is
## drawn with the bitmap font (scale 2, 16 px tall) centred on the row, over a
## white backdrop that covers the baked "MODE:" and the strip area.
enum PlayMode { GET, WAR, MULTIPLAYER }
const MODE_LABELS: Array[String] = ["GET!", "WAR!", "MULTIPLAYER"]
const MULTIPLAYER_TEXT := "MODE: MULTIPLAYER"
## Strip area of the MODE row (same rect as the strip bands at (226, 176));
## the bitmap text is centred in it: (191 - 176) / 2 -> x = 233, (21 - 16) / 2 -> y = 178.
const MULTIPLAYER_TEXT_POS := Vector2(226 + 7, 176 + 2)
const MULTIPLAYER_BACKDROP := Rect2(226, 176, 191, 21)
const MODE_INK := Color8(0, 0, 0)
const MODE_SHADOW := Color8(159, 159, 159)

const VALUE_SHEET: Texture2D = preload("res://assets/standard/ui/mainMenu2.png")
const SPRITE_SHEET: Texture2D = preload("res://assets/standard/combat/sprites.png")
## Sprite-sheet frame 16 (row 2, column 0): the two-tone arrow the original
## recolours wholesale, so the port draws it as a tintable silhouette.
const MARKER_REGION := Rect2i(0, 48, 24, 24)
const MARKER_SOLID: Array[Color] = [Color8(255, 255, 255), Color8(170, 180, 190)]

## mainMenu palette entries 88..127: the marker's grey fade.
const BLINK_RAMP: Array[int] = [
	254, 252, 251, 249, 247, 244, 242, 240, 239, 237, 234, 231, 228, 226,
	223, 220, 216, 211, 207, 202, 198, 191, 187, 184, 181, 171, 167, 159,
	157, 154, 139, 131, 105, 92, 83, 69, 33, 19, 11, 1,
]
const BLINK_START: float = 127.0
const BLINK_MIN: float = 88.0
## 0.7 * dt, dt = 1.2 at 60 Hz.
const BLINK_STEP: float = 0.7 * 1.2

## Input lockout counter (original _DAT_00422038): + dt per frame, actions reset
## it to 0, input is ignored below 30.
const INPUT_STEP: float = 1.2
const INPUT_MIN: float = 30.0
const INPUT_MAX: float = 110.0

var selected_index: int = Item.START
var player_count: int = 2
var mode: int = MatchRulesService.Mode.WAR
## Online multiplayer choice (third MODE value). When true the match is online
## WAR 1v1: player_count is forced to 2 while shown.
var online_mode: bool = false
## PLAYER choice to restore when leaving the online flow (null = none saved).
var _saved_player_count = null

var _mode_text: BitmapText = null
var _mode_backdrop: ColorRect = null

var _blink: float = BLINK_START
var _input_delay: float = INPUT_MAX

var _value_atlases: Dictionary = {}

@onready var player_value: TextureRect = $PlayerValue
@onready var mode_value: TextureRect = $ModeValue
@onready var cursor_left: TextureRect = $CursorLeft
@onready var cursor_right: TextureRect = $CursorRight

static var _marker_texture: Texture2D = null

func _ready() -> void:
	var marker := marker_texture()
	cursor_left.texture = marker
	cursor_right.texture = marker
	cursor_right.flip_h = true
	_mode_backdrop = ColorRect.new()
	_mode_backdrop.name = "MultiplayerBackdrop"
	_mode_backdrop.color = Color(1, 1, 1, 1)
	_mode_backdrop.position = MULTIPLAYER_BACKDROP.position
	_mode_backdrop.size = MULTIPLAYER_BACKDROP.size
	_mode_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_backdrop.visible = false
	add_child(_mode_backdrop)
	_mode_text = BitmapText.new()
	_mode_text.name = "MultiplayerValue"
	_mode_text.text = MULTIPLAYER_TEXT
	_mode_text.position = MULTIPLAYER_TEXT_POS
	_mode_text.pixel_scale = 2
	_mode_text.spacing = 1
	_mode_text.primary_color = MODE_INK
	_mode_text.secondary_color = MODE_SHADOW
	_mode_text.visible = false
	add_child(_mode_text)
	_update_values()
	_update_cursor()
	_update_marker_color()

func _process(delta: float) -> void:
	var frames := delta * 60.0
	_blink -= BLINK_STEP * frames
	if _blink < BLINK_MIN:
		_blink = BLINK_START
	_update_marker_color()

	_input_delay = minf(_input_delay + INPUT_STEP * frames, INPUT_MAX)
	if _input_delay < INPUT_MIN:
		return
	if _down_pressed():
		move_selection(1)
	elif _up_pressed():
		move_selection(-1)
	elif _fire_pressed():
		activate_selection()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			exit_requested.emit()
			get_viewport().set_input_as_handled()

## Game mode actually used by the match: WAR needs a second player; the
## MULTIPLAYER choice plays WAR online.
func effective_mode() -> int:
	if online_mode:
		return MatchRulesService.Mode.WAR
	if player_count < 2:
		return MatchRulesService.Mode.GET
	return mode

## Index of the MODE value shown: 0 GET!, 1 WAR!, 2 MULTIPLAYER.
func play_mode() -> int:
	if online_mode:
		return PlayMode.MULTIPLAYER
	if player_count > 1 and mode == MatchRulesService.Mode.WAR:
		return PlayMode.WAR
	return PlayMode.GET

## Sets the menu from the saved configuration: MODE MULTIPLAYER restores the
## player_count chosen before entering the online flow.
func configure(player_count_value: int, mode_value: int, multiplayer_value: bool,
		saved_player_count = null) -> void:
	online_mode = multiplayer_value
	mode = mode_value
	_saved_player_count = saved_player_count
	if online_mode:
		if _saved_player_count == null:
			_saved_player_count = 2
		player_count = 2
	else:
		player_count = player_count_value
	# configure() runs before the node enters the tree: _ready() calls
	# _update_values() once the scene nodes exist.
	if is_node_ready():
		_update_values()

## PLAYER choice to restore when MODE leaves MULTIPLAYER.
func saved_player_count() -> int:
	if _saved_player_count == null:
		return player_count
	return int(_saved_player_count)

## Move the cursor and restart the marker fade, as the original does.
func move_selection(direction: int) -> void:
	selected_index = wrapi(selected_index + direction, 0, ITEM_COUNT)
	_blink = BLINK_START
	_input_delay = 0.0
	_update_cursor()
	_update_marker_color()

func activate_selection() -> void:
	_blink = BLINK_START
	_input_delay = 0.0
	match selected_index:
		Item.PLAYER:
			if online_mode:
				# Online is always two players: flip the saved choice instead.
				_saved_player_count = 3 - saved_player_count()
			else:
				player_count = 3 - player_count
			_update_values()
		Item.MODE:
			cycle_mode()
			_update_values()
		Item.OPTIONS:
			options_requested.emit()
		Item.START:
			start_requested.emit()
		Item.HIGHSCORE:
			high_scores_requested.emit()
		Item.EXIT:
			exit_requested.emit()

## Marker colour for the current fade value (the original truncates the
## palette index with ftol).
func marker_color() -> Color:
	return marker_color_at(_blink)

## Same fade, usable by the other menu screens that share the original globals
## (the level select draws its marker from the same ramp).
static func marker_color_at(blink: float) -> Color:
	var index := clampi(int(blink) - int(BLINK_MIN), 0, BLINK_RAMP.size() - 1)
	var value := BLINK_RAMP[index]
	return Color8(value, value, value)

func marker_positions() -> Array[Vector2]:
	var x := MARKER_X[selected_index]
	var y := MARKER_Y[selected_index]
	# The mirrored stamp starts at 640 - x - 11 (one pixel off the symmetric
	# placement) because the original writes it with its own pixel offsets.
	return [
		Vector2(x - MARKER_HALF, y - MARKER_HALF),
		Vector2(MIRROR_AXIS * 2 - x - MARKER_HALF + 1, y - MARKER_HALF),
	]

## GET! -> WAR! -> MULTIPLAYER -> GET! (the last step is the port's addition).
## With one player WAR is not available, so GET! goes straight to MULTIPLAYER.
func cycle_mode() -> void:
	match play_mode():
		PlayMode.GET:
			if player_count > 1:
				mode = MatchRulesService.Mode.WAR
			else:
				_enter_online()
		PlayMode.WAR:
			_enter_online()
		_:
			online_mode = false
			mode = MatchRulesService.Mode.GET
			# Leave the forced two players and restore the local choice.
			player_count = saved_player_count()
	_update_values()

func _enter_online() -> void:
	# Save the local PLAYER choice before _update_values() forces two players.
	_saved_player_count = player_count
	online_mode = true
	mode = MatchRulesService.Mode.WAR

func _update_values() -> void:
	if online_mode:
		player_count = 2
	var two_players := player_count > 1
	var player_band := PLAYER_BAND_TWO if two_players else PLAYER_BAND_ONE
	player_value.texture = _atlas(player_band)
	player_value.position = PLAYER_VALUE_POS
	player_value.size = Vector2(player_band.size)

	var shown := play_mode()
	if shown == PlayMode.MULTIPLAYER:
		# The strip is hidden in favour of the bitmap text label.
		mode_value.visible = false
		if _mode_backdrop != null:
			_mode_backdrop.visible = true
		if _mode_text != null:
			_mode_text.visible = true
		return
	mode_value.visible = true
	if _mode_backdrop != null:
		_mode_backdrop.visible = false
	if _mode_text != null:
		_mode_text.visible = false
	var mode_band := MODE_BAND_WAR if shown == PlayMode.WAR else MODE_BAND_GET
	mode_value.texture = _atlas(mode_band)
	mode_value.position = MODE_VALUE_POS
	mode_value.size = Vector2(mode_band.size)

func _update_cursor() -> void:
	var positions := marker_positions()
	cursor_left.position = positions[0]
	cursor_right.position = positions[1]

func _update_marker_color() -> void:
	var color := marker_color()
	cursor_left.modulate = color
	cursor_right.modulate = color

func _atlas(band: Rect2i) -> AtlasTexture:
	var key := "%d:%d:%d:%d" % [band.position.x, band.position.y, band.size.x, band.size.y]
	if _value_atlases.has(key):
		return _value_atlases[key]
	var atlas := AtlasTexture.new()
	atlas.atlas = VALUE_SHEET
	atlas.region = Rect2(band)
	_value_atlases[key] = atlas
	return atlas

func _down_pressed() -> bool:
	return ControlsService.is_action_down("p1_special") or ControlsService.is_action_down("p2_special") \
			or Input.is_action_pressed("ui_down")

func _up_pressed() -> bool:
	return ControlsService.is_action_down("p1_thrust") or ControlsService.is_action_down("p2_thrust") \
			or Input.is_action_pressed("ui_up")

func _fire_pressed() -> bool:
	return ControlsService.is_action_down("p1_gun") or ControlsService.is_action_down("p2_gun") \
			or Input.is_action_pressed("ui_accept")

## White silhouette of the arrow frame; `modulate` supplies the fade colour.
static func marker_texture() -> Texture2D:
	if _marker_texture != null:
		return _marker_texture
	var image := SPRITE_SHEET.get_image()
	if image == null:
		_marker_texture = SPRITE_SHEET
		return _marker_texture
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)

	var cell := MARKER_REGION.size
	var out := Image.create_empty(cell.x, cell.y, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for y in range(cell.y):
		for x in range(cell.x):
			var pixel := image.get_pixel(MARKER_REGION.position.x + x,
					MARKER_REGION.position.y + y)
			if pixel.a8 == 0:
				continue
			for solid in MARKER_SOLID:
				if pixel.r8 == solid.r8 and pixel.g8 == solid.g8 and pixel.b8 == solid.b8:
					out.set_pixel(x, y, Color(1, 1, 1, 1))
					break
	_marker_texture = ImageTexture.create_from_image(out)
	return _marker_texture
