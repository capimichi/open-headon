class_name OnlineCodeController
extends OnlineScreenController

## Room code entry for the guest: five boxes drawn by the controller, each
## filled with a BitmapText glyph. Input is filtered on the 32-character room
## alphabet (A-Z without I/O, digits 2-9), converted to uppercase on the fly;
## anything else is ignored. Backspace deletes the last character; typing the
## fifth character submits the code automatically. When the server refuses the
## code the message appears under the boxes (STANZA NON TROVATA, STANZA PIENA,
## SERVER OCCUPATO, SERVER NON RAGGIUNGIBILE, ...) and the field stays active:
## Backspace edits it, a new fifth character submits again. Escape goes back.

signal code_submitted(code: String)
signal back_requested

const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const CODE_LENGTH := 5
const TITLE_TEXT := "CODICE STANZA"
const HEADING_Y := 150
const BOX_SIZE := Vector2(48, 56)
const BOX_GAP := 12
const BOXES_Y := 222
const CHAR_SCALE := 3
const MESSAGE_Y := 312
const HINT_TEXT := "A-Z 2-9   [ESC] INDIETRO"
const HINT_Y := 398
const BOX_INK := Color8(0, 0, 0)
const BOX_PAPER := Color8(255, 255, 255)

var code: String = ""
## Message shown under the boxes (empty = hidden).
var message: String = ""
## True while the server has not answered the submitted code yet.
var pending: bool = false

var _char_labels: Array[BitmapText] = []
var _message_label: BitmapText = null

func _build() -> void:
	add_centered_text(TITLE_TEXT, HEADING_Y, ITEM_SCALE)
	for i in range(CODE_LENGTH):
		var label := add_text("", Vector2.ZERO, CHAR_SCALE)
		_char_labels.append(label)
	_message_label = add_centered_text(message, MESSAGE_Y, ITEM_SCALE)
	_message_label.visible = not message.is_empty()
	add_centered_text(HINT_TEXT, HINT_Y, 1)
	_refresh()

func _draw() -> void:
	var total := CODE_LENGTH * int(BOX_SIZE.x) + (CODE_LENGTH - 1) * BOX_GAP
	var x0 := (SCREEN_WIDTH - total) / 2
	for i in range(CODE_LENGTH):
		var rect := Rect2(x0 + i * (int(BOX_SIZE.x) + BOX_GAP), BOXES_Y, BOX_SIZE.x, BOX_SIZE.y)
		draw_rect(rect, Color(1, 1, 1, 1), true)
		draw_rect(rect, INK, false, 2.0)

func box_x(index: int) -> int:
	var total := CODE_LENGTH * int(BOX_SIZE.x) + (CODE_LENGTH - 1) * BOX_GAP
	var x0 := (SCREEN_WIDTH - total) / 2
	return x0 + index * (int(BOX_SIZE.x) + BOX_GAP)

func type_char(ch: String) -> bool:
	if pending or ch.length() != 1:
		return false
	var up := ch.to_upper()
	if ALPHABET.find(up) < 0:
		return false
	if code.length() >= CODE_LENGTH:
		return false
	code += up
	message = ""
	_refresh()
	if code.length() == CODE_LENGTH:
		_submit()
	return true

func backspace() -> void:
	if pending or code.is_empty():
		return
	code = code.substr(0, code.length() - 1)
	message = ""
	_refresh()

## Called by the main controller when join_room failed with a server error.
func on_server_error(text: String) -> void:
	pending = false
	message = text
	_refresh()

func _submit() -> void:
	if pending or code.length() != CODE_LENGTH:
		return
	pending = true
	code_submitted.emit(code)

func _refresh() -> void:
	# The message may be a new string each time: record it for the glyph test.
	if message != "" and (shown_texts.is_empty() or shown_texts[shown_texts.size() - 1] != message):
		shown_texts.append(message)
	_message_label.text = message
	_message_label.visible = not message.is_empty()
	for i in range(_char_labels.size()):
		var label := _char_labels[i]
		var glyph := ""
		if i < code.length():
			glyph = code.substr(i, 1)
		label.text = glyph
		label.position = _char_position(i, glyph)

func _char_position(index: int, glyph: String) -> Vector2:
	if glyph.is_empty():
		return Vector2.ZERO
	var rect := BitmapText.GLYPHS[glyph.unicode_at(0) - BitmapText.FIRST_CODE]
	var width := rect.size.x * CHAR_SCALE
	var height := rect.size.y * CHAR_SCALE
	return Vector2(box_x(index) + (int(BOX_SIZE.x) - width) / 2,
			BOXES_Y + (int(BOX_SIZE.y) - height) / 2)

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
	if pending:
		return
	if key.keycode == KEY_BACKSPACE or key.keycode == KEY_DELETE:
		backspace()
		get_viewport().set_input_as_handled()
		return
	if key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
		_submit()
		return
	var ch := code_from_key_event(key)
	if ch != "" and type_char(ch):
		get_viewport().set_input_as_handled()
