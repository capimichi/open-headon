class_name WebSocketLink
extends RelayLink

## RelayLink over a Godot WebSocketPeer: ws:// works on desktop and export,
## wss:// is required when the client is served from an https page (Web build).
## poll() must be called regularly (NetService does it every frame); the
## handshake needs at least one poll to reach OPEN.

var _peer: WebSocketPeer = null
var _state: int = RelayLink.State.CLOSED
var _close_emitted: bool = false

## Path of the relay WebSocket endpoint on the Go server.
const DEFAULT_PATH := "/ws"

func _init() -> void:
	_peer = WebSocketPeer.new()
	# The protocol is binary frames + small JSON control messages; no
	# subprotocol negotiation is needed.
	_peer.inbound_buffer_size = 256 * 1024

## Resolves the URL actually dialled: a bare server URL ("ws://host:8787",
## "wss://host", "wss://host/") gets the server's "/ws" endpoint appended, so
## the default online_server works as written; an explicit path ("/ws",
## "/relay", ...) or query string is kept. Behind a TLS reverse proxy that
## reaches only the server's /ws (same server_name, no path rule), a bare
## wss://host works too.
static func resolve_url(target_url: String) -> String:
	var scheme_end := target_url.find("://")
	var host_start := scheme_end + 3 if scheme_end >= 0 else 0
	var authority_end := target_url.length()
	for marker in ["/", "?", "#"]:
		var pos := target_url.find(marker, host_start)
		if pos >= 0 and pos < authority_end:
			authority_end = pos
	var path := ""
	if authority_end < target_url.length() and target_url[authority_end] == "/":
		var path_end := target_url.length()
		for marker in ["?", "#"]:
			var pos := target_url.find(marker, authority_end)
			if pos >= 0 and pos < path_end:
				path_end = pos
		path = target_url.substr(authority_end, path_end - authority_end)
	if path == "" or path == "/":
		# Keep only a query/fragment tail after the authority (drop the "/").
		var tail := target_url.substr(authority_end + path.length())
		return target_url.substr(0, authority_end) + DEFAULT_PATH + tail
	return target_url

## Starts connecting to the given ws:// or wss:// URL.
func connect_to(target_url: String) -> Error:
	url = resolve_url(target_url)
	if _peer.get_ready_state() != WebSocketPeer.STATE_CLOSED:
		_peer.close()
	_peer = WebSocketPeer.new()
	_peer.inbound_buffer_size = 256 * 1024
	var err := _peer.connect_to_url(url)
	if err != OK:
		_state = RelayLink.State.CLOSED
		return err
	_state = RelayLink.State.CONNECTING
	_close_emitted = false
	return OK

func get_state() -> int:
	return _state

func poll() -> void:
	if _peer == null or _state == RelayLink.State.CLOSED:
		return
	_peer.poll()
	var ready := _peer.get_ready_state()
	match ready:
		WebSocketPeer.STATE_OPEN:
			if _state == RelayLink.State.CONNECTING:
				_state = RelayLink.State.OPEN
				connected.emit()
			else:
				_state = RelayLink.State.OPEN
		WebSocketPeer.STATE_CLOSED:
			if _state == RelayLink.State.CONNECTING:
				# connect_to_url failed on the network (refused, DNS, TLS).
				_finish("unreachable")
				return
			_finish("closed")
			return
		_:
			pass
	if _state != RelayLink.State.OPEN:
		return
	while _peer.get_available_packet_count() > 0:
		var packet := _peer.get_packet()
		if _peer.was_string_packet():
			text_received.emit(packet.get_string_from_utf8())
		else:
			binary_received.emit(packet)

func send_text(text: String) -> bool:
	if _peer == null or _peer.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return false
	return _peer.send(text.to_utf8_buffer(), WebSocketPeer.WRITE_MODE_TEXT) == OK

func send_binary(data: PackedByteArray) -> bool:
	if _peer == null or _peer.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return false
	return _peer.send(data, WebSocketPeer.WRITE_MODE_BINARY) == OK

func close() -> void:
	if _peer != null and _peer.get_ready_state() != WebSocketPeer.STATE_CLOSED:
		if _peer.get_ready_state() == WebSocketPeer.STATE_OPEN:
			_peer.close(1000, "bye")
		else:
			# Still connecting: close() aborts the pending handshake.
			_peer.close()
	_state = RelayLink.State.CLOSED

func _finish(reason: String) -> void:
	_state = RelayLink.State.CLOSED
	if not _close_emitted:
		_close_emitted = true
		closed.emit(reason)
