class_name OnlineLobbyController
extends OnlineScreenController

## Waiting room of an online match (WAR 1v1):
##   host:  CODICE: XXXXX, the level thumbnail picked in the level select and
##          IN ATTESA DEL GIOCATORE 2 / GIOCATORE 2 CONNESSO + FUOCO PER INIZIARE.
##          Fire starts the match; if the guest leaves the room stays open and
##          returns to the waiting lines.
##   guest: the level thumbnail sent by the host (LOBBY_INFO) with
##          ATTENDI L'HOST; the match starts when the host does.
## Escape leaves the room. When the host disconnects the guest is sent back
## (the main controller shows HOST DISCONNESSO on the online menu).

signal start_requested
signal leave_requested

const TITLE_HOST := "CODICE:"
const TITLE_GUEST := "SALA D'ATTESA"
const HEADING_Y := 150
const CODE_Y := 194
const CODE_SCALE := 3
## Status lines, hint and thumbnail live inside the card (border bottom edge
## at y = 427) above the baked bottom strip of the frame.
const THUMBNAIL_ORIGIN := Vector2(224, 228)
const THUMBNAIL_HEIGHT := 132.0
const STATUS_Y := 366
const STATUS_READY_Y := 388
const HINT_Y := 412
const STATUS_CONNECTING := "CONNESSIONE AL SERVER"
const STATUS_WAITING := "IN ATTESA DEL GIOCATORE 2"
const STATUS_CONNECTED := "GIOCATORE 2 CONNESSO"
const STATUS_START := "FUOCO PER INIZIARE"
const STATUS_GUEST_TITLE := "IN ATTESA DEL LIVELLO"
const STATUS_GUEST_WAIT := "ATTENDI L'HOST"
const HINT_HOST := "FUOCO: INIZIA   [ESC] ESCI"
const HINT_GUEST := "[ESC] ESCI"

var is_host: bool = true
var room_code: String = ""
var level_id: int = -1
var peer_present: bool = false
## Host: true while the room is being opened on the server and the code is
## not known yet.
var connecting: bool = false
## Host: true when fire starts the match (guest present, server opened).
var can_start: bool = false

var _status_label: BitmapText = null
var _sub_label: BitmapText = null
var _title_label: BitmapText = null
var _code_label: BitmapText = null
var _thumbnail: TextureRect = null

func _build() -> void:
	_title_label = add_centered_text(TITLE_HOST if is_host else TITLE_GUEST, HEADING_Y, ITEM_SCALE)
	# The host heading appears with the code; the guest always shows SALA D'ATTESA.
	_title_label.visible = not is_host or not connecting
	_code_label = add_centered_text(room_code, CODE_Y, CODE_SCALE)
	_code_label.visible = is_host and not connecting and room_code != ""
	_thumbnail = TextureRect.new()
	_thumbnail.name = "LevelThumbnail"
	_thumbnail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_thumbnail.stretch_mode = TextureRect.STRETCH_SCALE
	_thumbnail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_thumbnail.visible = false
	add_child(_thumbnail)
	_status_label = add_centered_text("", STATUS_Y, ITEM_SCALE)
	_sub_label = add_centered_text("", STATUS_READY_Y, ITEM_SCALE)
	add_centered_text(HINT_HOST if is_host else HINT_GUEST, HINT_Y, 1)
	_update_status()

func show_level(level: int) -> void:
	level_id = level
	_show_thumbnail()
	_update_status()

func _show_thumbnail() -> void:
	if level_id < 0:
		_thumbnail.visible = false
		return
	if _thumbnail == null:
		return
	var data := LevelLoaderService.get_level_data(level_id)
	if data.is_empty():
		_thumbnail.visible = false
		return
	var texture := load(str(data["thumbnail"])) as Texture2D
	_thumbnail.texture = texture
	if texture == null:
		_thumbnail.visible = false
		return
	# Fit the thumbnail in a THUMBNAIL_HEIGHT band above the status lines.
	var scale_factor := minf(1.0, THUMBNAIL_HEIGHT / float(texture.get_height()))
	var draw_size := Vector2(texture.get_size()) * scale_factor
	_thumbnail.size = draw_size
	_thumbnail.position = Vector2(round((SCREEN_WIDTH - draw_size.x) * 0.5),
			THUMBNAIL_ORIGIN.y + (THUMBNAIL_HEIGHT - draw_size.y) * 0.5)
	_thumbnail.visible = true

## Host: the room was created on the server with this code.
func set_room_code(code: String) -> void:
	connecting = false
	room_code = code
	can_start = is_host and peer_present and not connecting and room_code != ""
	_title_label.visible = true
	_set_centered(_code_label, code, CODE_Y, CODE_SCALE)
	_code_label.visible = code != ""
	_update_status()

func set_peer_present(present: bool) -> void:
	peer_present = present
	can_start = is_host and present and not connecting and room_code != ""
	_update_status()

func _update_status() -> void:
	if _status_label == null:
		return
	var status := ""
	var sub := ""
	if is_host:
		if connecting:
			status = STATUS_CONNECTING
		elif peer_present:
			status = STATUS_CONNECTED
			sub = STATUS_START if can_start else ""
		else:
			status = STATUS_WAITING
	else:
		if level_id < 0:
			status = STATUS_GUEST_TITLE
		else:
			status = STATUS_GUEST_WAIT
	_set_centered(_status_label, status, STATUS_Y, ITEM_SCALE)
	_set_centered(_sub_label, sub, STATUS_READY_Y, ITEM_SCALE)
	_status_label.visible = status != ""
	_sub_label.visible = sub != ""

func _set_centered(label: BitmapText, text: String, y: float, scale: int) -> void:
	if text != "" and (shown_texts.is_empty() or shown_texts[shown_texts.size() - 1] != text):
		shown_texts.append(text)
	var width := BitmapText.measure_text_width(text, scale, 1)
	label.text = text
	label.position = Vector2(center_x_for_width(width), y)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key := event as InputEventKey
	if key.keycode == KEY_ESCAPE:
		leave_requested.emit()
		get_viewport().set_input_as_handled()
		return
	if is_host and can_start:
		if key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER \
				or ControlsService.event_matches_action(event, "p1_gun") \
				or ControlsService.event_matches_action(event, "p2_gun"):
			start_requested.emit()
			get_viewport().set_input_as_handled()
