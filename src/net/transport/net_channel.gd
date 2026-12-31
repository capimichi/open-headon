class_name NetChannel
extends RefCounted

## Binary game protocol on top of a RelayLink: every WebSocket binary frame is
## [1-byte opcode][payload]. Owned by NetService during a room, and by
## MatchNetwork (obtained via NetService.channel()) during a match.
##
## The channel does not poll the link: NetService polls the link every frame,
## the link emits binary_received/closed and the channel translates them into
## packet_received/disconnected.

signal packet_received(opcode: int, payload: PackedByteArray)
signal disconnected(reason: String)

enum Opcode {
	LOBBY_INFO = 1,   # host -> guest: level_id (int16)
	START_MATCH = 2,  # host -> guest: level_id (int16)
	READY = 3,        # guest -> host: arena built, can start the simulation
	INPUT = 4,        # guest -> host: 1 byte = ShipInput mask
	SNAPSHOT = 5,     # host -> guest: world state at a tick
	EVENT = 6,        # host -> guest: one-shot effects/spawns
	MATCH_RESULT = 7, # host -> guest: match end
}

var _link: RelayLink = null
var _disconnected: bool = false

func _init(link: RelayLink) -> void:
	_link = link
	_link.binary_received.connect(_on_binary_received)
	_link.closed.connect(_on_link_closed)

func is_open() -> bool:
	return _link != null and not _disconnected and _link.get_state() == RelayLink.State.OPEN

## Sends [opcode][payload]. Returns false when the link is not open.
func send(opcode: int, payload: PackedByteArray = PackedByteArray()) -> bool:
	if _link == null or _disconnected:
		return false
	var frame := PackedByteArray()
	frame.resize(1 + payload.size())
	frame[0] = opcode & 0xFF
	if payload.size() > 0:
		frame = frame.slice(0, 1) + payload
	return _link.send_binary(frame)

func close() -> void:
	if _link != null:
		_link.close()
	_link = null
	_disconnected = true

func _on_binary_received(data: PackedByteArray) -> void:
	if data.is_empty():
		return
	var opcode := int(data[0])
	var payload := data.slice(1) if data.size() > 1 else PackedByteArray()
	packet_received.emit(opcode, payload)

func _on_link_closed(reason: String) -> void:
	if _disconnected:
		return
	_disconnected = true
	disconnected.emit(reason)
