class_name OnlineScreenController
extends Control

## Shared base of the three online screens (menu, room code, lobby): the blank
## onlineFrame.png with dynamically built BitmapText labels (no baked text in
## the image) and the same arrow markers as the original menus.
##
## Only characters with a real glyph in BitmapText.GLYPHS may be shown
## (A-Z, a-z, 0-9 and the punctuation that is not BLOCK_GLYPH); the online UI
## test asserts every string of these screens against the glyph table.

## Ink colours of the original menu labels: black text with a grey shadow.
const INK := Color8(0, 0, 0)
const SHADOW := Color8(159, 159, 159)
const SCREEN_WIDTH := 640
const TITLE_Y := 140
const TITLE_SCALE := 2
const ITEM_SCALE := 2
## Arrow marker (sprite sheet frame 16, same as the main menu).
const MARKER_SIZE := 24

var _blink: float = MainMenuController.BLINK_START
## Accumulated text shown by this screen, for the glyph test.
var shown_texts: Array[String] = []

@onready var cursor_left: TextureRect = $CursorLeft
@onready var cursor_right: TextureRect = $CursorRight

func _ready() -> void:
	var marker := MainMenuController.marker_texture()
	cursor_left.texture = marker
	cursor_right.texture = marker
	cursor_right.flip_h = true
	_build()

## Subclasses build their labels here.
func _build() -> void:
	pass

func _process(delta: float) -> void:
	_blink -= MainMenuController.BLINK_STEP * delta * 60.0
	if _blink < MainMenuController.BLINK_MIN:
		_blink = MainMenuController.BLINK_START
	_update_marker_color()

func _update_marker_color() -> void:
	var color := MainMenuController.marker_color_at(_blink)
	cursor_left.modulate = color
	cursor_right.modulate = color

## Places the two mirrored arrows around a text centred at `center_x`.
func show_marker(text: String, y: float, scale: int = ITEM_SCALE) -> void:
	var width := BitmapText.measure_text_width(text, scale, 1)
	var gap := 10
	var left_x := center_x_for_width(width) - MARKER_SIZE - gap
	var right_x := center_x_for_width(width) + width + gap
	# Keep both arrows inside the content frame.
	left_x = maxi(left_x, 26)
	right_x = mini(right_x, SCREEN_WIDTH - 26 - MARKER_SIZE)
	cursor_left.position = Vector2(left_x, y - (MARKER_SIZE - BitmapText.measure_text_height(text, scale)) * 0.5)
	cursor_right.position = Vector2(right_x, cursor_left.position.y)
	cursor_left.visible = true
	cursor_right.visible = true

func hide_marker() -> void:
	cursor_left.visible = false
	cursor_right.visible = false

## Creates a BitmapText label and adds it to the screen.
func add_text(text: String, position: Vector2, scale: int = ITEM_SCALE,
		primary: Color = INK, secondary: Color = SHADOW) -> BitmapText:
	var label := BitmapText.new()
	label.text = text
	label.position = position
	label.pixel_scale = scale
	label.spacing = 1
	label.primary_color = primary
	label.secondary_color = secondary
	add_child(label)
	shown_texts.append(text)
	return label

## Creates a centred BitmapText label (horizontally centred on the 640 frame).
func add_centered_text(text: String, y: float, scale: int = ITEM_SCALE,
		primary: Color = INK, secondary: Color = SHADOW) -> BitmapText:
	var width := BitmapText.measure_text_width(text, scale, 1)
	return add_text(text, Vector2(center_x_for_width(width), y), scale, primary, secondary)

static func center_x_for_width(width: int) -> int:
	return int(round((SCREEN_WIDTH - width) * 0.5))

## True when `value` only uses characters with a real glyph (not the blank
## block the table gives to unsupported characters).
static func text_has_only_known_glyphs(value: String) -> bool:
	for i in range(value.length()):
		var code := value.unicode_at(i)
		if code < BitmapText.FIRST_CODE or code > BitmapText.LAST_CODE:
			return false
		if BitmapText.GLYPHS[code - BitmapText.FIRST_CODE] == BitmapText.BLOCK_GLYPH:
			return false
	return true

## User-facing text (ASCII only, glyphs verified by the online UI test) for a
## server/transport error code.
static func error_text(code: String) -> String:
	match code:
		"not_found":
			return "STANZA NON TROVATA"
		"full":
			return "STANZA PIENA"
		"invalid_code":
			return "CODICE NON VALIDO"
		"busy":
			return "SERVER OCCUPATO"
		"UNREACHABLE":
			return "SERVER NON RAGGIUNGIBILE"
		_:
			return "ERRORE DI RETE"

static func code_from_key_event(event: InputEventKey) -> String:
	var code := event.unicode
	if code >= 32 and code < 127:
		return String.chr(code)
	if event.keycode >= KEY_A and event.keycode <= KEY_Z:
		return String.chr(65 + event.keycode - KEY_A)
	if event.keycode >= KEY_0 and event.keycode <= KEY_9:
		return String.chr(48 + event.keycode - KEY_0)
	return ""
