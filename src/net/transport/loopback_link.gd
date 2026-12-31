class_name LoopbackLink
extends RelayLink

## In-process client endpoint of LoopbackHub: the same text/binary relay the
## Go server implements, without sockets, for headless tests. NetService and
## NetChannel use it exactly like WebSocketLink; nothing in the game depends
## on which link is behind the service.

var _hub: LoopbackHub = null
var _client_id: int = 0
var _state: int = RelayLink.State.CONNECTING
var _close_emitted: bool = false
var _inbox_text: Array[String] = []
var _inbox_binary: Array[PackedByteArray] = []

func connect_to(target_url: String) -> Error:
	url = target_url
	_hub = LoopbackHub.for_url(target_url)
	if _hub == null or _hub.refusing:
		_state = RelayLink.State.CLOSED
		return ERR_CANT_CONNECT
	_open_after_polls = _hub.connect_delay_polls
	_state = RelayLink.State.CONNECTING
	_client_id = _hub.register(self)
	_close_emitted = false
	_inbox_text.clear()
	_inbox_binary.clear()
	return OK

var _open_after_polls: int = 0

func get_state() -> int:
	return _state

func poll() -> void:
	if _hub == null or _state == RelayLink.State.CLOSED:
		return
	if _state == RelayLink.State.CONNECTING:
		if _open_after_polls > 0:
			_open_after_polls -= 1
			return
		_state = RelayLink.State.OPEN
		connected.emit()
	while not _inbox_text.is_empty():
		var t: String = _inbox_text.pop_front()
		text_received.emit(t)
	while not _inbox_binary.is_empty():
		var b: PackedByteArray = _inbox_binary.pop_front()
		binary_received.emit(b)

func send_text(text: String) -> bool:
	if _hub == null or _state != RelayLink.State.OPEN:
		return false
	_hub.receive_text(_client_id, text)
	return true

func send_binary(data: PackedByteArray) -> bool:
	if _hub == null or _state != RelayLink.State.OPEN:
		return false
	_hub.receive_binary(_client_id, data)
	return true

func close() -> void:
	if _hub != null and _state != RelayLink.State.CLOSED:
		var id := _client_id
		_hub.disconnect_client(id)
	_state = RelayLink.State.CLOSED
	_hub = null

## Hub hook: queues a text frame for the next poll().
func _deliver_text(text: String) -> void:
	_inbox_text.append(text)

## Hub hook: queues a binary frame for the next poll().
func _deliver_binary(data: PackedByteArray) -> void:
	_inbox_binary.append(data)

## Hub hook: the server or the network dropped this connection.
func _dropped(reason: String) -> void:
	_hub = null
	_state = RelayLink.State.CLOSED
	if not _close_emitted:
		_close_emitted = true
		closed.emit(reason)
