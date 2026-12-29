class_name LevelSelectController
extends Control

## Level select, original state 3 (FUN_0040e180).
##
## The screen is the `levelsMenu.bear` art (title, "CHOOSE LEVEL" and the
## bottom "MAIN MENU" entry), with on top:
##   - the preview of `level%02dt.bear` at (224, 180), natural size; the level
##     name is baked into the thumbnail, the original prints no other label;
##   - one pair of markers (sprite frame 16, the same arrow the main menu
##     blinks) on the active line: y = 198 on the level list, y = 410 on the
##     bottom MAIN MENU entry. The original draws the arrow at x = 435, or
##     206 for the lower line, plus a mirrored copy at 640 - x - i, so both
##     pairs land at x = 194 and 423;
##   - the "Fractal Seed = %u" line, only with the F11 override active and
##     level 09 selected, at y = 186 + thumbnail height.
##
## Cursor DAT_0042a0b8 starts at 15 on entry and only takes the values 15
## (level list) and 16 (MAIN MENU). A/D browse the levels while the cursor is
## on the list: the original clamps at level 0 with a sample and finds the
## upper bound when level%02dt.bear fails to open, so both ends play
## gun1Sound1. S/W move the cursor, fire starts the match or returns to the
## menu, Escape always returns. Every action restarts the marker fade and the
## shared 30-unit input lockout (see MainMenuController).

signal level_selected(level_id: int)
signal back_requested()

## DAT_0042a0b8 values used by this screen.
enum Cursor { LEVEL = 15, MAIN_MENU = 16 }

const MAX_LEVELS: int = 10

## Drawing constants from FUN_0040e180.
const THUMBNAIL_ORIGIN := Vector2(224, 180)
const MARKER_LEFT_X: int = 194
const MARKER_RIGHT_X: int = 423
const MARKER_Y_LEVEL: int = 186
const MARKER_Y_MAIN_MENU: int = 398
## The seed line sits 0xBA below the top of the preview, i.e. under it.
const SEED_BAR_OFFSET: int = 186
## wsprintfA returns a character count and the original places the line at
## ftol(323 - 2.5 * len), an approximation of a 5 px average glyph width; the
## text is therefore slightly left of the centre, as in the original.
const SEED_X_BASE: float = 323.0
const SEED_X_PER_CHAR: float = 2.5
## levelsMenu palette entries used by the text blitter: 0 = black ink,
## 12 = #cdcedd shadow.
const SEED_PRIMARY := Color8(0, 0, 0)
const SEED_SECONDARY := Color8(205, 206, 221)

## Level index (DAT_004686d4), kept between visits like the original.
var selected_index: int = 0
var cursor: int = Cursor.LEVEL

var _blink: float = MainMenuController.BLINK_START
## The original keeps the shared counter at 0 from the main menu's fire, so the
## first ~0.4 s here ignore input (and a held fire key cannot launch at once).
var _input_delay: float = 0.0
var _thumbnail_height: int = 0

@onready var thumbnail_rect: TextureRect = $ThumbnailRect
@onready var cursor_left: TextureRect = $CursorLeft
@onready var cursor_right: TextureRect = $CursorRight
@onready var seed_text: BitmapText = $SeedText

func _ready() -> void:
	var marker := MainMenuController.marker_texture()
	cursor_left.texture = marker
	cursor_right.texture = marker
	cursor_right.flip_h = true
	seed_text.primary_color = SEED_PRIMARY
	seed_text.secondary_color = SEED_SECONDARY
	show_thumbnail()
	update_cursor()
	update_marker_color()

func _process(delta: float) -> void:
	var frames := delta * 60.0
	_blink -= MainMenuController.BLINK_STEP * frames
	if _blink < MainMenuController.BLINK_MIN:
		_blink = MainMenuController.BLINK_START
	update_marker_color()

	_input_delay = minf(_input_delay + MainMenuController.INPUT_STEP * frames,
			MainMenuController.INPUT_MAX)
	if _input_delay < MainMenuController.INPUT_MIN:
		return
	# The original checks A/D, then S/W, then fire against the same counter:
	# the first action resets it, so nothing else happens until it refills.
	if cursor == Cursor.LEVEL:
		if _right_pressed():
			change_level(1)
			return
		if _left_pressed():
			change_level(-1)
			return
	if _down_pressed():
		move_cursor(1)
	elif _up_pressed():
		move_cursor(-1)
	elif _fire_pressed():
		activate()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key := event as InputEventKey
	if key.keycode == KEY_ESCAPE:
		back_requested.emit()
		get_viewport().set_input_as_handled()
		return
	handle_seed_input(key)

## Browses the level list. Out-of-range moves keep the index and play the
## sample, as the original does both at level 0 and when the next
## level%02dt.bear does not exist.
func change_level(direction: int) -> void:
	var target := selected_index + direction
	if target < 0 or target >= MAX_LEVELS:
		EventBus.play_sfx_requested.emit("gun1Sound1", Vector2.ZERO)
	else:
		selected_index = target
		show_thumbnail()
	reset_input()

func move_cursor(direction: int) -> void:
	cursor = clampi(cursor + direction, Cursor.LEVEL, Cursor.MAIN_MENU)
	reset_input()

func activate() -> void:
	reset_input()
	if cursor == Cursor.LEVEL:
		level_selected.emit(selected_index)
	else:
		back_requested.emit()

func reset_input() -> void:
	_blink = MainMenuController.BLINK_START
	_input_delay = 0.0
	update_cursor()
	update_marker_color()

## Loads the preview; the name is part of the thumbnail art.
func show_thumbnail() -> void:
	var texture: Texture2D = null
	var data := LevelLoaderService.get_level_data(selected_index)
	if not data.is_empty():
		texture = load(str(data["thumbnail"]))
	thumbnail_rect.texture = texture
	thumbnail_rect.position = THUMBNAIL_ORIGIN
	_thumbnail_height = 0
	if texture != null:
		thumbnail_rect.size = texture.get_size()
		_thumbnail_height = texture.get_height()
	update_seed_text()

## Original status line (0x40e949): drawn only while the F11 override is
## active and level 09 is loaded.
func update_seed_text() -> void:
	var text := "Fractal Seed = %d" % FractalSeedService.typed_seed
	seed_text.visible = FractalSeedService.entry_active and selected_index == 9
	seed_text.text = text
	seed_text.position = Vector2(seed_text_x(text),
			SEED_BAR_OFFSET + _thumbnail_height)

func seed_text_x(text: String) -> int:
	return int(SEED_X_BASE - SEED_X_PER_CHAR * text.length())

## F11 toggle plus the digit / Backspace editor of the original, only while
## the override is on and level 09 is loaded (`DAT_00468714`, `0x46870c`).
func handle_seed_input(event: InputEventKey) -> void:
	if event.keycode == KEY_F11:
		FractalSeedService.toggle_entry()
		update_seed_text()
		return
	if not (FractalSeedService.entry_active and selected_index == 9):
		return
	var keycode := event.keycode
	if keycode >= KEY_0 and keycode <= KEY_9:
		FractalSeedService.input_digit(keycode - KEY_0)
		update_seed_text()
	elif keycode == KEY_BACKSPACE or keycode == KEY_DELETE:
		FractalSeedService.backspace()
		update_seed_text()

func marker_positions() -> Array[Vector2]:
	var y := MARKER_Y_LEVEL if cursor == Cursor.LEVEL else MARKER_Y_MAIN_MENU
	return [Vector2(MARKER_LEFT_X, y), Vector2(MARKER_RIGHT_X, y)]

func update_cursor() -> void:
	var positions := marker_positions()
	cursor_left.position = positions[0]
	cursor_right.position = positions[1]

func update_marker_color() -> void:
	var color := MainMenuController.marker_color_at(_blink)
	cursor_left.modulate = color
	cursor_right.modulate = color

func _left_pressed() -> bool:
	return ControlsService.is_action_down("p1_left") or ControlsService.is_action_down("p2_left") \
			or Input.is_action_pressed("ui_left")

func _right_pressed() -> bool:
	return ControlsService.is_action_down("p1_right") or ControlsService.is_action_down("p2_right") \
			or Input.is_action_pressed("ui_right")

func _down_pressed() -> bool:
	return ControlsService.is_action_down("p1_special") or ControlsService.is_action_down("p2_special") \
			or Input.is_action_pressed("ui_down")

func _up_pressed() -> bool:
	return ControlsService.is_action_down("p1_thrust") or ControlsService.is_action_down("p2_thrust") \
			or Input.is_action_pressed("ui_up")

func _fire_pressed() -> bool:
	return ControlsService.is_action_down("p1_gun") or ControlsService.is_action_down("p2_gun") \
			or Input.is_action_pressed("ui_accept")
