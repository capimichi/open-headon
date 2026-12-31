class_name OnlineMenuController
extends OnlineScreenController

## Online multiplayer entry screen: HOST opens a room (after choosing the
## level in the existing level select), JOIN lets the guest type the room code,
## BACK returns to the main menu. Also shows the last error message (e.g.
## SERVER NON RAGGIUNGIBILE, HOST DISCONNESSO).
##
## Navigation matches the original menus: up/down move the marker, fire or
## Enter activate, Escape goes back; input is ignored for ~0.4 s after an
## action (shared 30-unit lockout of MainMenuController).

signal host_requested
signal join_requested
signal back_requested

enum Item { HOST, JOIN, BACK }
const ITEM_LABELS: Array[String] = ["HOST", "JOIN", "BACK"]
const ITEM_Y: Array[int] = [232, 276, 320]
const TITLE_TEXT := "MULTIPLAYER"
const HEADING_Y := 152
const MESSAGE_Y := 382

var selected_index: int = Item.HOST
## Error/status line shown under the items (empty = hidden).
var message: String = ""

var _input_delay: float = 0.0
var _message_label: BitmapText = null

func _build() -> void:
	add_centered_text(TITLE_TEXT, HEADING_Y, ITEM_SCALE)
	for i in range(ITEM_LABELS.size()):
		add_centered_text(ITEM_LABELS[i], ITEM_Y[i], ITEM_SCALE)
	_message_label = add_centered_text(message, MESSAGE_Y, ITEM_SCALE)
	_message_label.visible = not message.is_empty()
	_update_cursor()

func _process(delta: float) -> void:
	super._process(delta)
	var frames := delta * 60.0
	_input_delay = minf(_input_delay + MainMenuController.INPUT_STEP * frames,
			MainMenuController.INPUT_MAX)
	if _input_delay < MainMenuController.INPUT_MIN:
		return
	if _down_pressed():
		move_selection(1)
	elif _up_pressed():
		move_selection(-1)
	elif _fire_pressed():
		activate_selection()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if (event as InputEventKey).keycode == KEY_ESCAPE:
		back_requested.emit()
		get_viewport().set_input_as_handled()

## Shows or clears the status line under the items.
func set_message(text: String) -> void:
	message = text
	if _message_label == null:
		return
	if text != "" and not shown_texts.has(text):
		shown_texts.append(text)
	_message_label.text = text
	_message_label.position = Vector2(center_x_for_width(
			BitmapText.measure_text_width(text, ITEM_SCALE, 1)), MESSAGE_Y)
	_message_label.visible = text != ""

func move_selection(direction: int) -> void:
	selected_index = wrapi(selected_index + direction, 0, ITEM_LABELS.size())
	reset_input()

func activate_selection() -> void:
	reset_input()
	match selected_index:
		Item.HOST:
			host_requested.emit()
		Item.JOIN:
			join_requested.emit()
		Item.BACK:
			back_requested.emit()

func reset_input() -> void:
	_blink = MainMenuController.BLINK_START
	_input_delay = 0.0
	_update_cursor()

func _update_cursor() -> void:
	show_marker(ITEM_LABELS[selected_index], ITEM_Y[selected_index], ITEM_SCALE)

func _down_pressed() -> bool:
	return ControlsService.is_action_down("p1_special") or ControlsService.is_action_down("p2_special") \
			or Input.is_action_pressed("ui_down")

func _up_pressed() -> bool:
	return ControlsService.is_action_down("p1_thrust") or ControlsService.is_action_down("p2_thrust") \
			or Input.is_action_pressed("ui_up")

func _fire_pressed() -> bool:
	return ControlsService.is_action_down("p1_gun") or ControlsService.is_action_down("p2_gun") \
			or Input.is_action_pressed("ui_accept")
