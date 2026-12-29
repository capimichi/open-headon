class_name OptionsScreenController
extends Control

## Options screen, original state 6 (FUN_0040f390).
##
## The screen is the `optionsMenu.bear` art (title, PLAYER1/PLAYER2 tables,
## MUSIC:, SPLIT:, DUALHEAD:, RETURN and the pre-drawn black rules); on top:
##   - the two 24x24 arrowhead stamps the original writes over the art on
##     entry (FUN_0040f390 entry branch): sprite sheet frame at (0, 96),
##     file indices 1 (hull) and 2 (markings). The LEFT stamp at (253, 177)
##     gets the raw indices unchanged (palette 0xC1 = #00c0a0 teal, 0xC2 =
##     #006050 dark teal); the RIGHT stamp at (528, 177) gets them remapped
##     to 0xCB = #ff0000 red and 0xFD = #802200 brown (DAT_0043bfcc /
##     DAT_0043bfd0). The art file does not contain them;
##   - three value strips from the `mainMenu2` sheet:
##       MUSIC at (339, 320)    band OFF (1, 168, 131, 16) — ON is never shown
##                              while music is not implemented;
##       SPLIT at (290, 339)    band VERTICAL (0, 97, 132, 16) or
##                              HORIZONTAL (0, 82, 132, 15);
##       DUALHEAD at (326, 360) band NOT FOUND (8, 151, 124, 16) — ENABLED and
##                              DISABLED exist in the sheet but DualHead is
##                              not available yet;
##   - the ten key names (BitmapText scale 2, spacing 0, ink palette 0x7f,
##     shadow 0x65) at x = 64 + 0x82 = 194 (P1) and 64 + 0x195 = 469 (P2),
##     y = Y - 5 for the rows LEFT, RIGHT, THRUST, GUN, SPECIAL (cursor 6..10);
##   - the selection marker: sprite frame 16 (the main menu arrow), two copies
##     centred on the active item and mirrored around the item's centre
##     (185 on the P1 column, 460 on the P2 column, 320 on the other items),
##     blinking on the main menu ramp; fixed at palette 0x7f while capturing.
##
## Cursor DAT_0042a0b8 takes values 6..14:
##   6 LEFT, 7 RIGHT, 8 THRUST, 9 GUN, 10 SPECIAL,
##   11 MUSIC, 12 SPLIT, 13 DUALHEAD, 14 RETURN
## It starts at 6 and wraps. Left/right toggle the active column (P1 = 1 by
## default, DAT_004220a4) only on rows 6..10. Down/up move with wrap. Fire:
## rows 6..10 open the key capture ("Press Key!"); MUSIC and DUALHEAD are not
## available and play the deny sample gun1Sound1; SPLIT toggles vertical and
## horizontal; RETURN saves and returns to the main menu. Escape cancels the
## capture, otherwise it saves and returns. Leaving sets the main menu cursor
## to OPTIONS (DAT_0042a0b8 = 2).
##
## Input keys in this screen follow the original's menu branch
## (DAT_00422090 != 4, DAT_00422048 = 1): left/right/up are the arrow keys
## only (FUN_0040d2d0/d3e0/d4f0), down is Down Arrow OR the configured
## "special" key (FUN_0040d6f0 falls through to the key table), fire is
## Space/Enter/NumEnter only (FUN_00408640, not the configured gun key). The
## other configured bindings (left/right/thrust/gun) do not drive this
## screen, so a remap cannot lock the player out. Godot's ui_* defaults map
## to those keys.
## Lockout: same shared counter as the other menus (30 units, +1.2 per
## 60 Hz frame, reset by every action together with the blink). The capture
## waits for the lockout to expire, then the first key press (non-echo) becomes
## the only binding of the selected control. Events are consumed while
## capturing/waiting, and the screen waits for the keys to be released before
## polling again (the original's FUN_00408490 waitKeyUp): holding the captured
## key or Escape cannot re-trigger anything.
##
## The new bindings are saved to ConfigService and applied by
## ControlsService.apply() when the screen is left, not at capture time: the
## keys used to drive the screen stay valid until the user exits.

signal back_requested

## DAT_0042a0b8 values.
enum Cursor {
	LEFT = 6, RIGHT = 7, THRUST = 8, GUN = 9, SPECIAL = 10,
	MUSIC = 11, SPLIT = 12, DUALHEAD = 13, RETURN = 14,
}
const CURSOR_MIN: int = Cursor.LEFT
const CURSOR_MAX: int = Cursor.RETURN
const CURSOR_START: int = Cursor.LEFT

## Option rows 6..10 map, in order, to PlayerControls.CONTROLS (left, right,
## thrust, gun, special).
const KEY_ROW_X: int = 64 # 0x40, original X[6..10]
const KEY_ROW_Y: Array[int] = [209, 231, 253, 275, 297] # Y[6..10]
## Flag rows 11..14: MUSIC, SPLIT, DUALHEAD, RETURN.
const FLAG_X: Array[int] = [241, 201, 182, 241]
const FLAG_Y: Array[int] = [325, 346, 367, 410]

## Key name text offset from the row X (P1 column); the P2 column names sit at
## X + 0x195 instead (both fixed, independent of the active column).
const KEY_NAME_DX: int = 0x82
const P2_COLUMN_OFFSET: int = 0x113 # 275, the P2 key column shift
const P2_NAME_DX: int = 0x195
const KEY_NAME_DY: int = -5

const P1_MARKER_CENTER: int = 185 # 0xb9
const P2_MARKER_CENTER: int = 460 # 0x1cc
const CENTER_MARKER_CENTER: int = 320 # 0x140
const MARKER_HALF: int = 12

## Value strips: destination origin and mainMenu2 sheet bands.
const MUSIC_VALUE_POS := Vector2(339, 320)
const MUSIC_OFF_BAND := Rect2i(1, 168, 131, 16)
const MUSIC_ON_BAND := Rect2i(1, 184, 131, 16)
const SPLIT_VALUE_POS := Vector2(290, 339)
const SPLIT_VERTICAL_BAND := Rect2i(0, 97, 132, 16)
const SPLIT_HORIZONTAL_BAND := Rect2i(0, 82, 132, 15)
const DUALHEAD_VALUE_POS := Vector2(326, 360)
const DUALHEAD_NOT_FOUND_BAND := Rect2i(8, 151, 124, 16)
const DUALHEAD_ENABLED_BAND := Rect2i(8, 116, 124, 16)
const DUALHEAD_DISABLED_BAND := Rect2i(8, 134, 124, 15)

const VALUE_SHEET: Texture2D = preload("res://assets/standard/ui/mainMenu2.png")
## Arrowhead frame stamped on entry: source rect in the sprite sheet and its
## two destination origins. In the sheet the hull pixels are file index 1
## (white in the PNG) and the markings index 2 (grey in the PNG); the
## transparent colour is index 11. The original's stamp loop writes the raw
## index on the left (0xC1 / 0xC2 in the 256-entry palette RAM, i.e. frame
## offset 0xC0 + 1/2) and the remapped one on the right (0xCB / 0xFD). With
## the loader's default entries (FUN_004079b0, param_4 == 0: 0xC1 = #00c0a0,
## 0xC2 = #006050, 0xCB = #ff0000, 0xFD = #802200) the left stamp is teal
## and the right one red/brown.
const STAMP_REGION := Rect2i(0, 96, 24, 24)
const STAMP_ORIGINS: Array[Vector2] = [Vector2(253, 177), Vector2(528, 177)]
const STAMP_SHEET: Texture2D = preload("res://assets/standard/combat/sprites.png")
## Left stamp: raw file indices (palette 0xC1 / 0xC2).
const STAMP_LEFT_PRIMARY := Color8(0, 192, 160)
const STAMP_LEFT_SECONDARY := Color8(0, 96, 80)
## Right stamp: remapped indices 0xCB / 0xFD (#ff0000 / #802200).
const STAMP_PRIMARY := Color8(255, 0, 0)
const STAMP_SECONDARY := Color8(128, 34, 0)

## Bitmap font settings of FUN_0040a540 calls in FUN_0040f390.
const TEXT_SCALE: int = 2
const TEXT_SPACING: int = 0
const TEXT_PRIMARY := Color8(1, 1, 1) # palette 0x7f
const TEXT_SECONDARY := Color8(226, 226, 226) # palette 0x65
const WHITE := Color8(255, 255, 255) # palette 1
## Marker colour while capturing: palette 0x7f.
const CAPTURE_MARKER_COLOR := Color8(1, 1, 1)
const CAPTURE_TEXT: String = "Press Key!"
const DENY_SOUND: String = "gun1Sound1"

var cursor: int = CURSOR_START
## 1 = P1 column, 2 = P2 column (DAT_004220a4).
var active_player: int = 1
## True while waiting for the key to capture (DAT_00468704).
var typing: bool = false

var _blink: float = MainMenuController.BLINK_START
var _input_delay: float = 0.0
## After a capture / cancel / exit: ignore polling and consume key events until
## the keys are released (original FUN_00408490 waitKeyUp).
var _wait_release: bool = false
var _wait_keys: Dictionary = {}
var _exiting: bool = false
var _exit_emitted: bool = false
var _value_atlases: Dictionary = {}
var _name_labels: Array = []

@onready var stamp_left: TextureRect = $StampLeft
@onready var stamp_right: TextureRect = $StampRight
@onready var music_value: TextureRect = $MusicValue
@onready var split_value: TextureRect = $SplitValue
@onready var dualhead_value: TextureRect = $DualheadValue
@onready var cursor_left: TextureRect = $CursorLeft
@onready var cursor_right: TextureRect = $CursorRight
@onready var capture_back: ColorRect = $CaptureBack
@onready var capture_text: BitmapText = $CaptureText

func _ready() -> void:
	stamp_left.texture = stamp_texture(false)
	stamp_left.position = STAMP_ORIGINS[0]
	stamp_right.texture = stamp_texture(true)
	stamp_right.position = STAMP_ORIGINS[1]

	var marker := MainMenuController.marker_texture()
	cursor_left.texture = marker
	cursor_right.texture = marker
	cursor_right.flip_h = true

	# Label grid: [player-1][row] in PlayerControls.CONTROLS order.
	_name_labels = [
		[$P1Left, $P1Right, $P1Thrust, $P1Gun, $P1Special],
		[$P2Left, $P2Right, $P2Thrust, $P2Gun, $P2Special],
	]
	for group in _name_labels:
		for label in group:
			var text := label as BitmapText
			text.primary_color = TEXT_PRIMARY
			text.secondary_color = TEXT_SECONDARY
			text.pixel_scale = TEXT_SCALE
			text.spacing = TEXT_SPACING

	capture_back.color = WHITE
	capture_back.visible = false
	capture_text.visible = false
	capture_text.text = CAPTURE_TEXT
	capture_text.secondary_color = WHITE
	capture_text.pixel_scale = TEXT_SCALE
	capture_text.spacing = TEXT_SPACING
	capture_text.primary_color = TEXT_PRIMARY

	_update_values()
	_update_labels()
	_update_capture()
	_update_cursor()
	_update_marker_color()

func _process(delta: float) -> void:
	var frames := delta * 60.0
	_blink -= MainMenuController.BLINK_STEP * frames
	if _blink < MainMenuController.BLINK_MIN:
		_blink = MainMenuController.BLINK_START
	_update_marker_color()

	if _exiting:
		if not _exit_emitted and not _any_polled_down() and not Input.is_key_pressed(KEY_ESCAPE):
			_exit_emitted = true
			back_requested.emit()
		return

	_input_delay = minf(_input_delay + MainMenuController.INPUT_STEP * frames,
			MainMenuController.INPUT_MAX)
	if _wait_release:
		if _wait_keys.is_empty() and not _any_polled_down():
			_wait_release = false
		return
	if _input_delay < MainMenuController.INPUT_MIN:
		return
	if typing:
		return

	# Same order as FUN_0040f390: column toggle first (rows 6..10 only), then
	# down, up, fire. The first action resets the lockout, so nothing else
	# happens until it refills.
	if cursor <= Cursor.SPECIAL:
		if _left_pressed() or _right_pressed():
			toggle_column()
			return
	if _down_pressed():
		move_cursor(1)
	elif _up_pressed():
		move_cursor(-1)
	elif _fire_pressed():
		activate()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if key == null:
		return
	# Depending on the tree order the node may receive the event before
	# MainGameController._input; keep the side-modifier state up to date for
	# every key this screen consumes.
	if KeyboardStateService.is_side_keycode(key.keycode):
		KeyboardStateService.handle_event(key)

	if _exiting or _wait_release:
		if not key.pressed and not key.echo:
			_wait_keys.erase(key.keycode)
		get_viewport().set_input_as_handled()
		return

	if typing:
		get_viewport().set_input_as_handled()
		if key.pressed and not key.echo:
			if key.keycode == KEY_ESCAPE:
				cancel_capture()
			elif _input_delay >= MainMenuController.INPUT_MIN:
				capture_key(key)
		return

	if key.keycode == KEY_ESCAPE and key.pressed and not key.echo:
		get_viewport().set_input_as_handled()
		if _input_delay >= MainMenuController.INPUT_MIN:
			_request_exit()

## Toggles the active column (P1/P2); only the key rows respond.
func toggle_column() -> void:
	if cursor > Cursor.SPECIAL:
		return
	active_player = 2 if active_player == 1 else 1
	_reset_action()

func move_cursor(direction: int) -> void:
	cursor = wrapi(cursor + direction, CURSOR_MIN, CURSOR_MAX + 1)
	_reset_action()

## Fire on the current item. Every action restarts the fade and the lockout.
func activate() -> void:
	_blink = MainMenuController.BLINK_START
	_input_delay = 0.0
	_update_marker_color()
	match cursor:
		Cursor.LEFT, Cursor.RIGHT, Cursor.THRUST, Cursor.GUN, Cursor.SPECIAL:
			_start_capture()
		Cursor.MUSIC, Cursor.DUALHEAD:
			# Music and DualHead are not available yet: the value stays OFF /
			# NOT FOUND and the original's deny sample plays.
			EventBus.play_sfx_requested.emit(DENY_SOUND, Vector2.ZERO)
		Cursor.SPLIT:
			var cfg := ConfigService.config
			cfg.split = GameConfig.SPLIT_HORIZONTAL if cfg.is_vertical_split() \
					else GameConfig.SPLIT_VERTICAL
			_update_values()
		Cursor.RETURN:
			_request_exit()

func _reset_action() -> void:
	_blink = MainMenuController.BLINK_START
	_input_delay = 0.0
	_update_cursor()
	_update_marker_color()

func _start_capture() -> void:
	typing = true
	_wait_keys.clear()
	_update_labels()
	_update_capture()
	_update_marker_color()

## Applies the captured key to the active player's control for the row of the
## cursor. Modifiers keep their physical side; every other key is location 0.
func capture_key(key: InputEventKey) -> void:
	if not typing:
		return
	var code := key.keycode
	if code == 0:
		code = key.physical_keycode
	if code == 0:
		return
	var location := KeySpec.LOCATION_ANY
	if KeySpec.is_side_key(code):
		location = KeySpec.LOCATION_LEFT \
				if KeyboardStateService.side_from_location(key.location) == KeyboardStateService.LEFT \
				else KeySpec.LOCATION_RIGHT
	var player: PlayerControls = ConfigService.config.players[active_player - 1]
	var control: String = PlayerControls.CONTROLS[cursor - Cursor.LEFT]
	player.set(control, ControlBinding.make([KeySpec.make(code, location)]))
	typing = false
	_blink = MainMenuController.BLINK_START
	_input_delay = 0.0
	_wait_release = true
	_wait_keys = {code: true}
	_update_labels()
	_update_capture()
	_update_marker_color()

## Escape during the capture: unchanged bindings, back to normal polling once
## the key is released.
func cancel_capture() -> void:
	typing = false
	_blink = MainMenuController.BLINK_START
	_input_delay = 0.0
	_wait_release = true
	_wait_keys = {KEY_ESCAPE: true}
	_update_labels()
	_update_capture()
	_update_marker_color()

## RETURN / Escape: writes the JSON config, re-applies the bindings and returns
## to the main menu once the keys are up.
func _request_exit() -> void:
	if _exiting:
		return
	_exiting = true
	typing = false
	ConfigService.save_config()
	ControlsService.apply(ConfigService.config)
	_update_labels()
	_update_capture()
	_update_marker_color()

## Text of the binding shown for a player/row (first key of the binding).
func binding_text(player: int, row: int) -> String:
	var player_ctrl: PlayerControls = ConfigService.config.players[player - 1]
	return ControlsService.key_spec_display_name(
			ControlsService.primary_key(player_ctrl.binding(PlayerControls.CONTROLS[row])))

## Top-left corner of the two 24x24 marker textures.
func marker_positions() -> Array[Vector2]:
	var geometry := _marker_geometry()
	var x: int = geometry["x"]
	var y: int = geometry["y"]
	var center: int = geometry["center"]
	return [
		Vector2(x - MARKER_HALF, y - MARKER_HALF),
		Vector2(2 * center - x - MARKER_HALF + 1, y - MARKER_HALF),
	]

## Marker colour for the current fade; frozen at palette 0x7f while capturing.
func marker_color() -> Color:
	if typing:
		return CAPTURE_MARKER_COLOR
	return MainMenuController.marker_color_at(_blink)

func split_band() -> Rect2i:
	return SPLIT_VERTICAL_BAND if ConfigService.config.is_vertical_split() \
			else SPLIT_HORIZONTAL_BAND

func music_band() -> Rect2i:
	return MUSIC_OFF_BAND

func dualhead_band() -> Rect2i:
	return DUALHEAD_NOT_FOUND_BAND

## Recoloured arrowhead stamp (frame at STAMP_REGION). The sheet's white hull
## pixels (file index 1) and grey marking pixels (file index 2) become: teal
## (#00c0a0 / #006050) for the left stamp (`remapped == false`, raw indices
## 0xC1/0xC2), red / brown (#ff0000 / #802200) for the right stamp (`remapped
## == true`, 0xCB/0xFD). Transparent pixels stay transparent.
static func stamp_texture(remapped: bool) -> Texture2D:
	var primary := STAMP_PRIMARY if remapped else STAMP_LEFT_PRIMARY
	var secondary := STAMP_SECONDARY if remapped else STAMP_LEFT_SECONDARY
	var image := STAMP_SHEET.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var out := Image.create_empty(STAMP_REGION.size.x, STAMP_REGION.size.y, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for y in range(STAMP_REGION.size.y):
		for x in range(STAMP_REGION.size.x):
			var pixel := image.get_pixel(STAMP_REGION.position.x + x, STAMP_REGION.position.y + y)
			if pixel.a8 == 0:
				continue
			if pixel.r8 == ShipView.PRIMARY_SOURCE.r8 and pixel.g8 == ShipView.PRIMARY_SOURCE.g8 \
					and pixel.b8 == ShipView.PRIMARY_SOURCE.b8:
				out.set_pixel(x, y, primary)
			elif pixel.r8 == ShipView.SECONDARY_SOURCE.r8 and pixel.g8 == ShipView.SECONDARY_SOURCE.g8 \
					and pixel.b8 == ShipView.SECONDARY_SOURCE.b8:
				out.set_pixel(x, y, secondary)
	return ImageTexture.create_from_image(out)

## Background rectangle FUN_0040a460 fills before drawing "Press Key!":
## columns from x - 2*scale to x + (sum(glyph width + spacing) + 1)*scale,
## rows from y - 2*scale to y + max(glyph height)*scale (both ends exclusive),
## i.e. width = (sum(width + spacing) + 3) * scale, height = (tallest + 2) *
## scale.
static func capture_background_rect(text: String, x: int, y: int,
		scale: int = TEXT_SCALE, spacing: int = TEXT_SPACING) -> Rect2:
	var total := 0
	var tallest := 0
	for i in range(text.length()):
		var code := text.unicode_at(i)
		var glyph: Rect2i = BitmapText.BLOCK_GLYPH
		if code >= BitmapText.FIRST_CODE and code <= BitmapText.LAST_CODE:
			glyph = BitmapText.GLYPHS[code - BitmapText.FIRST_CODE]
		total += glyph.size.x + spacing
		tallest = maxi(tallest, glyph.size.y)
	return Rect2(x - 2 * scale, y - 2 * scale, (total + 3) * scale, (tallest + 2) * scale)

func _marker_geometry() -> Dictionary:
	var offset := 0
	var x: int
	var y: int
	var center: int = CENTER_MARKER_CENTER
	if cursor <= Cursor.SPECIAL:
		x = KEY_ROW_X
		y = KEY_ROW_Y[cursor - Cursor.LEFT]
		if active_player == 1:
			center = P1_MARKER_CENTER
		else:
			center = P2_MARKER_CENTER
			offset = P2_COLUMN_OFFSET
	else:
		x = FLAG_X[cursor - Cursor.MUSIC]
		y = FLAG_Y[cursor - Cursor.MUSIC]
	return {"x": x + offset, "y": y, "center": center}

func _name_x(player: int) -> int:
	return KEY_ROW_X + (KEY_NAME_DX if player == 1 else P2_NAME_DX)

func _name_y(row_cursor: int) -> int:
	return KEY_ROW_Y[row_cursor - Cursor.LEFT] + KEY_NAME_DY

func _update_values() -> void:
	_set_strip(music_value, MUSIC_VALUE_POS, music_band())
	_set_strip(split_value, SPLIT_VALUE_POS, split_band())
	_set_strip(dualhead_value, DUALHEAD_VALUE_POS, dualhead_band())

func _set_strip(strip: TextureRect, position: Vector2, band: Rect2i) -> void:
	strip.texture = _atlas(band)
	strip.position = position
	strip.size = Vector2(band.size)

func _update_labels() -> void:
	for p in range(2):
		var player_ctrl: PlayerControls = ConfigService.config.players[p]
		for row in range(PlayerControls.CONTROLS.size()):
			var label: BitmapText = _name_labels[p][row]
			label.position = Vector2(_name_x(p + 1), _name_y(Cursor.LEFT + row))
			label.text = ControlsService.key_spec_display_name(
					ControlsService.primary_key(player_ctrl.binding(PlayerControls.CONTROLS[row])))

func _update_capture() -> void:
	capture_back.visible = typing
	capture_text.visible = typing
	if not typing:
		return
	var x := _name_x(active_player)
	var y := _name_y(cursor)
	var rect := capture_background_rect(CAPTURE_TEXT, x, y)
	capture_back.position = rect.position
	capture_back.size = rect.size
	capture_text.position = Vector2(x, y)
	capture_text.primary_color = MainMenuController.marker_color_at(_blink)

func _update_cursor() -> void:
	var positions := marker_positions()
	cursor_left.position = positions[0]
	cursor_right.position = positions[1]

func _update_marker_color() -> void:
	var fade := MainMenuController.marker_color_at(_blink)
	var color := CAPTURE_MARKER_COLOR if typing else fade
	cursor_left.modulate = color
	cursor_right.modulate = color
	if typing:
		capture_text.primary_color = fade

func _atlas(band: Rect2i) -> AtlasTexture:
	var key := "%d:%d:%d:%d" % [band.position.x, band.position.y, band.size.x, band.size.y]
	if _value_atlases.has(key):
		return _value_atlases[key]
	var atlas := AtlasTexture.new()
	atlas.atlas = VALUE_SHEET
	atlas.region = Rect2(band)
	_value_atlases[key] = atlas
	return atlas

## Navigation and fire follow the menu-state branch of the original helpers
## (DAT_00422090 != 4, with DAT_00422048 = 1 so both players are scanned):
##   - left/right/up (FUN_0040d2d0/d3e0/d4f0): only the arrow keys
##     (DIK 0xCB/0xCD/0xC8) or a joystick — no configured key binding;
##   - down (FUN_0040d6f0): Down Arrow (DIK 0xD0) or the configured
##     "special" key of P1/P2 (DAT_0043be5c) or a joystick;
##   - fire (FUN_00408640): only Space/Enter/NumEnter (DIK 0x39/0x1C/0x9C),
##     not the configured gun key.
## Godot's ui_left/ui_right/ui_up/ui_down/ui_accept defaults are those keys.
func _left_pressed() -> bool:
	return Input.is_action_pressed("ui_left")

func _right_pressed() -> bool:
	return Input.is_action_pressed("ui_right")

func _down_pressed() -> bool:
	return Input.is_action_pressed("ui_down") or ControlsService.is_action_down("p1_special") \
			or ControlsService.is_action_down("p2_special")

func _up_pressed() -> bool:
	return Input.is_action_pressed("ui_up")

func _fire_pressed() -> bool:
	return Input.is_action_pressed("ui_accept")

## Any polled input held: the wait-for-release condition of FUN_00408490.
func _any_polled_down() -> bool:
	return _fire_pressed() or _left_pressed() or _right_pressed() \
			or _up_pressed() or _down_pressed() or Input.is_key_pressed(KEY_ESCAPE)
