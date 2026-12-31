class_name LoopbackHub
extends RefCounted

## Fake relay server for tests: a process-wide registry of hubs keyed by the
## server URL, mirroring the Go server rules (server/internal/services and
## controllers): JSON text control messages, opaque binary relay between the
## two room members, same error codes, 64 KiB frame limit, room cap, room
## freed when the host leaves, guest slot cleared and room kept when the guest
## leaves.
##
## Tests reach the hub with `LoopbackHub.for_url(NetService.server_url())`
## and reset it with `LoopbackHub.reset_all()`.

const MAX_MESSAGE_BYTES := 64 * 1024

static var _hubs: Dictionary = {} # url -> LoopbackHub

## When true new connections are refused (simulates the server being down).
var refusing: bool = false
## Hard cap on live rooms (0 = unlimited).
var room_cap: int = 0
## Extra poll() calls before a new link reaches OPEN (0 = next poll).
var connect_delay_polls: int = 0
## When false, binary frames are dropped (simulates a slow/unreachable peer).
var relay_binary: bool = false
## Number of binary frames relayed so far (tests assert on traffic).
var binary_count: int = 0

var _next_id: int = 1
var _clients: Dictionary = {} # client_id -> LoopbackLink
var _rooms: Dictionary = {} # code -> {host: int, guest: int} (guest 0 = none)

static func for_url(url: String) -> LoopbackHub:
	if not _hubs.has(url):
		_hubs[url] = LoopbackHub.new()
	return _hubs[url]

static func reset_all() -> void:
	_hubs.clear()

## Server-side disconnect of a client id (used by drop()).
static func _discard_client(hub: LoopbackHub, id: int) -> void:
	hub._clients.erase(id)
	for code in hub._rooms.keys():
		var room: Dictionary = hub._rooms[code]
		if room["host"] == id:
			var guest: int = room["guest"]
			hub._rooms.erase(code)
			if guest != 0:
				hub._send_json(guest, {"type": "peer_left"})
			return
		if room["guest"] == id:
			room["guest"] = 0
			hub._send_json(room["host"], {"type": "peer_left"})
			return

func register(link: LoopbackLink) -> int:
	var id := _next_id
	_next_id += 1
	_clients[id] = link
	return id

## Client closed the socket cleanly (or the link was closed locally).
func disconnect_client(id: int) -> void:
	if not _clients.has(id):
		return
	_discard_client(self, id)

## Simulates a connection loss (crash, network cut): the client's link gets
## the closed event on its next poll via _dropped, the room sees it leave.
func drop(client_id: int, reason: String = "unreachable") -> void:
	var link: LoopbackLink = _clients.get(client_id)
	_discard_client(self, client_id)
	if link != null:
		link._dropped(reason)

## Maps a link to its hub id (tests). Returns 0 when unknown.
func id_of(link: LoopbackLink) -> int:
	for id in _clients.keys():
		if _clients[id] == link:
			return id
	return 0

func receive_text(id: int, text: String) -> void:
	if not _clients.has(id):
		return
	if text.to_utf8_buffer().size() > MAX_MESSAGE_BYTES:
		drop(id, "oversize")
		return
	var parsed = JSON.parse_string(text)
	if not (parsed is Dictionary):
		_send_json(id, {"type": "error", "code": "bad_request"})
		drop(id, "bad_request")
		return
	var msg: Dictionary = parsed
	var kind := String(msg.get("type", ""))
	match kind:
		"create":
			if _room_of(id) != "":
				_send_json(id, {"type": "error", "code": "bad_request"})
				drop(id, "bad_request")
				return
			if room_cap > 0 and _rooms.size() >= room_cap:
				_send_json(id, {"type": "error", "code": "busy"})
				return
			var code := _fresh_code()
			var max_players := int(msg.get("max_players", 2))
			if max_players <= 0 or max_players > 2:
				max_players = 2
			_rooms[code] = {"host": id, "guest": 0, "max_players": max_players}
			_send_json(id, {"type": "created", "code": code, "max_players": max_players})
		"join":
			if _room_of(id) != "":
				_send_json(id, {"type": "error", "code": "bad_request"})
				drop(id, "bad_request")
				return
			var code := String(msg.get("code", ""))
			if not _valid_code(code):
				_send_json(id, {"type": "error", "code": "invalid_code"})
				return
			if not _rooms.has(code):
				_send_json(id, {"type": "error", "code": "not_found"})
				return
			var room: Dictionary = _rooms[code]
			if int(room["guest"]) != 0 or int(room["max_players"]) < 2:
				_send_json(id, {"type": "error", "code": "full"})
				return
			room["guest"] = id
			_send_json(id, {"type": "joined", "code": code})
			_send_json(int(room["host"]), {"type": "peer_joined"})
		_:
			_send_json(id, {"type": "error", "code": "bad_request"})
			drop(id, "bad_request")

func receive_binary(id: int, data: PackedByteArray) -> void:
	if not _clients.has(id):
		return
	if data.size() > MAX_MESSAGE_BYTES:
		drop(id, "oversize")
		return
	var peer := _peer_of(id)
	if peer == 0 or not relay_binary:
		return
	binary_count += 1
	var target: LoopbackLink = _clients.get(peer)
	if target != null:
		target._deliver_binary(data)

## Clears all rooms and drops all links (a fresh server for the next test).
func reset() -> void:
	for id in _clients.keys():
		var link: LoopbackLink = _clients[id]
		_clients.erase(id)
		if link != null:
			link._dropped("closed")
	_rooms.clear()
	binary_count = 0
	refusing = false
	room_cap = 0
	connect_delay_polls = 0

func room_count() -> int:
	return _rooms.size()

func _send_json(id: int, msg: Dictionary) -> void:
	var link: LoopbackLink = _clients.get(id)
	if link != null:
		link._deliver_text(JSON.stringify(msg))

func _room_of(id: int) -> String:
	for code in _rooms.keys():
		var room: Dictionary = _rooms[code]
		if int(room["host"]) == id or int(room["guest"]) == id:
			return code
	return ""

func _peer_of(id: int) -> int:
	for code in _rooms.keys():
		var room: Dictionary = _rooms[code]
		if int(room["host"]) == id:
			return int(room["guest"])
		if int(room["guest"]) == id:
			return int(room["host"])
	return 0

func _fresh_code() -> String:
	for _attempt in range(1000):
		var c := ""
		for _i in range(5):
			var idx := randi() % 32
			c += _ALPHABET[idx]
		if not _rooms.has(c):
			return c
	return "AAAAA"

const _ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

static func _valid_code(s: String) -> bool:
	if s.length() != 5:
		return false
	for i in range(s.length()):
		if _ALPHABET.find(s[i]) < 0:
			return false
	return true
