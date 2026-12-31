extends Node

## Autoload that owns the online transport (see docs/novita-multiplayer.md).
##
## Offline (single player and local two-player matches) no link exists:
## every ship reads its own LocalInputSource and the game runs exactly as the
## faithful port always did. Online, the host and the guest of one room talk
## through the Go relay server over WebSocket (RelayLink) using the binary
## NetChannel protocol (1-byte opcode frames). This service owns the room
## layer (server control messages, lobby signals); per-match replication lives
## in MatchNetwork (child of the arena), so nothing here touches the
## simulation.
##
## The link is polled every frame while it exists. Tests swap the transport
## by setting online_server to a "loopback://..." URL: NetService then builds a
## LoopbackLink instead of a WebSocketLink.

signal room_created(code: String)
signal room_joined(code: String)
signal peer_joined
signal peer_left
signal peer_ready
signal lobby_info_received(level_id: int)
signal start_match_received(level_id: int)
signal match_result_received(result: Dictionary)
signal server_error(code: String)
signal disconnected

enum Role { NONE, HOST, GUEST }

const LOOPBACK_SCHEME := "loopback://"

var role: int = Role.NONE
var room_code: String = ""
## True while the other member of the room is connected.
var peer_present: bool = false
var _link: RelayLink = null
var _channel: NetChannel = null
## What the next link handshake sends once the socket is open: "" (idle),
## "create" or "join".
var _pending_action: String = ""
var _pending_code: String = ""
## True between host_room()/join_room() and the server's answer.
var _awaiting_answer: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _exit_tree() -> void:
	# Leaving the tree (scene change, application quit, test cleanup) closes
	# the room so the other player is told immediately.
	leave_room()

func _process(_delta: float) -> void:
	if _link != null:
		_link.poll()

func is_online() -> bool:
	return role != Role.NONE

func is_host() -> bool:
	return role == Role.HOST

## 1 = host = player 1, 2 = guest = player 2; 0 offline.
func local_player_id() -> int:
	if role == Role.HOST:
		return 1
	if role == Role.GUEST:
		return 2
	return 0

## The active binary channel (null offline or before the room is open).
func channel() -> NetChannel:
	return _channel

## Relay server URL from the configuration (ws:// or wss://; loopback:// in
## tests).
func server_url() -> String:
	return ConfigService.config.online_server

# --- Room API ---------------------------------------------------------------

## Opens a room as host. Answers with room_created(code) or server_error(code)
## ("UNREACHABLE" when the server cannot be reached).
func host_room() -> void:
	_begin_connect("create", "")

## Joins the room with the given code as guest. Answers with room_joined(code)
## or server_error(code: not_found | full | invalid_code | busy | UNREACHABLE).
func join_room(code: String) -> void:
	_begin_connect("join", code)

## Leaves the room and closes the link (idempotent, silent: no signals).
func leave_room() -> void:
	_close_quietly()
	role = Role.NONE
	room_code = ""
	peer_present = false

## Host -> guest: the level the host picked in the level select screen.
func send_lobby_info(level_id: int) -> void:
	if _channel != null and role == Role.HOST:
		_channel.send(NetChannel.Opcode.LOBBY_INFO, _encode_int16(level_id))

## Host -> guest: start the match on the given level.
func start_match(level_id: int) -> void:
	if _channel != null and role == Role.HOST:
		_channel.send(NetChannel.Opcode.START_MATCH, _encode_int16(level_id))

## Guest -> host: the arena is built and the simulation can start.
func send_ready() -> void:
	if _channel != null and role == Role.GUEST:
		_channel.send(NetChannel.Opcode.READY)

## Guest -> host: one tick of the local player's input mask.
func send_input(mask: int) -> void:
	if _channel != null and role == Role.GUEST:
		_channel.send(NetChannel.Opcode.INPUT, PackedByteArray([mask & 0xFF]))

## Host -> guest: final result of the match (winner_id, reason, score_p1,
## score_p2).
func send_match_result(result: Dictionary) -> void:
	if _channel != null and role == Role.HOST:
		_channel.send(NetChannel.Opcode.MATCH_RESULT, JSON.stringify(result).to_utf8_buffer())

# --- Transport internals ----------------------------------------------------

func _create_link(url: String) -> RelayLink:
	if url.begins_with(LOOPBACK_SCHEME):
		return LoopbackLink.new()
	return WebSocketLink.new()

func _begin_connect(action: String, code: String) -> void:
	_close_quietly()
	role = Role.NONE
	room_code = ""
	peer_present = false
	_pending_action = action
	_pending_code = code
	_awaiting_answer = true
	var link := _create_link(server_url())
	_link = link
	link.connected.connect(_on_link_connected)
	link.text_received.connect(_on_text_received)
	link.closed.connect(_on_link_closed)
	var link_any: Variant = link
	if link_any.has_method("connect_to"):
		var err: int = link_any.connect_to(server_url())
		if err != OK:
			_fail_connect()

func _fail_connect() -> void:
	_close_quietly()
	_awaiting_answer = false
	_pending_action = ""
	server_error.emit("UNREACHABLE")

func _on_link_connected() -> void:
	if _link == null:
		return
	match _pending_action:
		"create":
			_link.send_text(JSON.stringify({"type": "create", "max_players": 2}))
		"join":
			_link.send_text(JSON.stringify({"type": "join", "code": _pending_code}))
		_:
			pass

func _on_text_received(text: String) -> void:
	var parsed = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return
	var msg: Dictionary = parsed
	match String(msg.get("type", "")):
		"created":
			_awaiting_answer = false
			role = Role.HOST
			room_code = String(msg.get("code", ""))
			_pending_action = ""
			_open_channel()
			room_created.emit(room_code)
		"joined":
			_awaiting_answer = false
			role = Role.GUEST
			room_code = String(msg.get("code", _pending_code))
			_pending_action = ""
			_open_channel()
			room_joined.emit(room_code)
		"peer_joined":
			peer_present = true
			peer_joined.emit()
		"peer_left":
			peer_present = false
			if role == Role.GUEST:
				# The host left: the room no longer exists on the server, so
				# the guest's own link is useless from now on. Go offline, then
				# tell the lobby/game layer that the other player is gone.
				_close_quietly()
				role = Role.NONE
				room_code = ""
				peer_left.emit()
			else:
				# The host's room stays open waiting for a new guest.
				peer_left.emit()
		"error":
			var code := String(msg.get("code", "unknown"))
			var was_awaiting := _awaiting_answer
			_awaiting_answer = false
			_pending_action = ""
			_close_quietly()
			server_error.emit(code if was_awaiting else code)

func _on_link_closed(reason: String) -> void:
	var link := _link
	_link = null
	_channel = null
	_pending_action = ""
	if _awaiting_answer:
		_awaiting_answer = false
		server_error.emit("UNREACHABLE")
		return
	if role != Role.NONE:
		role = Role.NONE
		room_code = ""
		peer_present = false
		disconnected.emit()
	# Link is already closed; nothing else to clean up.

func _open_channel() -> void:
	_channel = NetChannel.new(_link)
	_channel.packet_received.connect(_on_packet)

func _on_packet(opcode: int, payload: PackedByteArray) -> void:
	match opcode:
		NetChannel.Opcode.READY:
			peer_ready.emit()
		NetChannel.Opcode.LOBBY_INFO:
			if payload.size() >= 2:
				lobby_info_received.emit(_decode_int16(payload))
		NetChannel.Opcode.START_MATCH:
			if payload.size() >= 2:
				start_match_received.emit(_decode_int16(payload))
		NetChannel.Opcode.MATCH_RESULT:
			var parsed = JSON.parse_string(payload.get_string_from_utf8())
			if parsed is Dictionary:
				match_result_received.emit(parsed)
		_:
			pass

func _close_quietly() -> void:
	if _link != null:
		var link := _link
		_link = null
		_channel = null
		link.connected.disconnect(_on_link_connected)
		link.text_received.disconnect(_on_text_received)
		link.closed.disconnect(_on_link_closed)
		link.close()
	_channel = null

static func _encode_int16(value: int) -> PackedByteArray:
	var buf := StreamPeerBuffer.new()
	buf.put_16(value & 0xFFFF)
	return buf.data_array

static func _decode_int16(data: PackedByteArray) -> int:
	var buf := StreamPeerBuffer.new()
	buf.data_array = data
	return buf.get_16()
