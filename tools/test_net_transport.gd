extends Node

## Phase 3 transport test: NetService over the loopback relay (create/join
## errors, peer_joined/peer_left, LOBBY_INFO/START_MATCH/READY/MATCH_RESULT,
## INPUT bytes, oversize drop, disconnect) plus an optional live check of
## WebSocketLink against a local Go server when OPEN_HEADON_TEST_WS is set
## (e.g. OPEN_HEADON_TEST_WS=ws://127.0.0.1:8787/ws).
## Run with `godot --headless --path . res://tools/test_net_transport.tscn`.

var failures := 0
var events: Array = []

func _ready() -> void:
	await get_tree().process_frame
	await _run()
	NetService.leave_room()
	LoopbackHub.reset_all()
	ConfigService.config = GameConfig.defaults()
	ConfigService.apply()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _pump(frames: int = 3) -> void:
	for _i in range(frames):
		await get_tree().process_frame

func _record(kind: String, value = null) -> void:
	events.append({"kind": kind, "value": value})

func _connect_recorders(service: Node) -> void:
	service.room_created.connect(func(code): _record("created", code))
	service.room_joined.connect(func(code): _record("joined", code))
	service.peer_joined.connect(func(): _record("peer_joined"))
	service.peer_left.connect(func(): _record("peer_left"))
	service.lobby_info_received.connect(func(level_id): _record("lobby_info", level_id))
	service.start_match_received.connect(func(level_id): _record("start_match", level_id))
	service.match_result_received.connect(func(result): _record("match_result", result))
	service.server_error.connect(func(code): _record("server_error", code))
	service.disconnected.connect(func(): _record("disconnected"))

func _take() -> Array:
	var out := events.duplicate(true)
	events.clear()
	return out

func _kinds() -> Array:
	var out: Array = []
	for e in events:
		out.append(e["kind"])
	return out

## A standalone NetService instance for the guest seat inside the same
## process (the autoload is the host). It is added to the tree so _process
## polls its link; test signals are recorded separately by the caller.
func _guest_net() -> Node:
	var script: Script = load("res://src/net/services/net_service.gd")
	var node: Node = script.new()
	node.name = "GuestNetService"
	add_child(node)
	return node

func _run() -> void:
	_connect_recorders(NetService)
	ConfigService.config = GameConfig.defaults()
	ConfigService.config.online_server = "loopback://test"
	LoopbackHub.reset_all()
	var hub := LoopbackHub.for_url("loopback://test")
	hub.relay_binary = true

	_test_config_rule()
	await _test_host_and_join(hub)
	await _test_join_errors(hub)
	await _test_leave_in_lobby(hub)
	await _test_host_leaves(hub)
	await _test_full_and_cap(hub)
	await _test_channel_protocol(hub)
	await _test_drop_midroom(hub)
	await _test_unreachable(hub)
	_test_channel_encoding()
	await _test_live_server()

func _test_config_rule() -> void:
	print("GameConfig.online_server")
	var cfg := GameConfig.defaults()
	_check(cfg.online_server == "ws://127.0.0.1:8787", "default server url")
	var bad := GameConfig.defaults().to_dict()
	bad["online_server"] = "http://example.com"
	var w: Array[String] = []
	var parsed := GameConfig.from_dict(bad, w)
	_check(parsed.online_server == GameConfig.DEFAULT_ONLINE_SERVER and w.size() == 1,
			"http:// rejected with warning, default kept")
	bad["online_server"] = "wss://relay.example.com/ws"
	w = []
	parsed = GameConfig.from_dict(bad, w)
	_check(parsed.online_server == "wss://relay.example.com/ws" and w.is_empty(), "wss:// accepted")
	bad["online_server"] = "ws://"
	w = []
	parsed = GameConfig.from_dict(bad, w)
	_check(parsed.online_server == GameConfig.DEFAULT_ONLINE_SERVER, "bare ws:// rejected")
	# WebSocketLink dials the server's /ws endpoint when the configured URL
	# has no path, and keeps an explicit path as written.
	var cases := {
		"ws://127.0.0.1:8787": "ws://127.0.0.1:8787/ws",
		"ws://127.0.0.1:8787/": "ws://127.0.0.1:8787/ws",
		"wss://relay.example.com": "wss://relay.example.com/ws",
		"wss://relay.example.com/ws": "wss://relay.example.com/ws",
		"wss://relay.example.com/relay": "wss://relay.example.com/relay",
		"wss://relay.example.com?room=1": "wss://relay.example.com/ws?room=1",
		"ws://[::1]:8787": "ws://[::1]:8787/ws",
	}
	for raw in cases.keys():
		var got := WebSocketLink.resolve_url(raw)
		_check(got == cases[raw], "resolve_url(%s) = %s" % [raw, got])

func _test_host_and_join(hub: LoopbackHub) -> void:
	print("Host + guest: room, peer_joined, lobby frames, peer_left")
	_take()
	NetService.host_room()
	await _pump(4)
	_check(NetService.is_host() and NetService.role == NetService.Role.HOST, "host role set")
	_check(NetService.room_code.length() == 5, "5-char room code")
	_check(_kinds() == ["created"] and events[0]["value"] == NetService.room_code,
			"room_created emitted with the code")
	_check(NetService.channel() != null and NetService.channel().is_open(), "channel open on host")
	var code := NetService.room_code
	_take()

	var guest := _guest_net()
	_connect_recorders(guest)
	guest.join_room(code)
	await _pump(4)
	_check(guest.is_online() and guest.role == guest.Role.GUEST and guest.room_code == code,
			"guest joined the room")
	_check(guest.local_player_id() == 2 and NetService.local_player_id() == 1, "player ids 1/2")
	_check(_kinds() == ["joined", "peer_joined"], "guest got joined, host got peer_joined: %s" % str(_kinds()))
	_take()

	NetService.send_lobby_info(3)
	NetService.start_match(5)
	NetService.send_match_result({"winner_id": 1, "reason": "destroyed", "score_p1": 3, "score_p2": 1})
	await _pump(4)
	_check(_kinds() == ["lobby_info", "start_match", "match_result"], "guest got 3 packets: %s" % str(_kinds()))
	if events.size() == 3:
		_check(events[0]["value"] == 3, "LOBBY_INFO level 3")
		_check(events[1]["value"] == 5, "START_MATCH level 5")
		var result: Dictionary = events[2]["value"]
		_check(int(result["winner_id"]) == 1 and int(result["score_p2"]) == 1, "MATCH_RESULT payload")
	_take()

	# Guest closes cleanly (Esc in lobby): host gets peer_left and the room
	# stays open.
	guest.leave_room()
	await _pump(4)
	_check(_kinds() == ["peer_left"], "host got peer_left when guest left: %s" % str(_kinds()))
	_check(NetService.is_host() and hub.room_count() == 1, "room stays open after guest leave")
	_take()
	guest.queue_free()
	await _pump(2)

	# A new guest can join the same code.
	var guest2 := _guest_net()
	_connect_recorders(guest2)
	guest2.join_room(code)
	await _pump(4)
	_check(guest2.is_online() and _kinds() == ["joined", "peer_joined"], "second guest joins same room")
	_take()
	guest2.leave_room()
	guest2.queue_free()
	await _pump(4)
	_check(_kinds() == ["peer_left"], "host got peer_left when second guest left: %s" % str(_kinds()))
	_take()

	NetService.leave_room()
	await _pump(2)
	_check(not NetService.is_online() and hub.room_count() == 0, "host leave frees the room")

func _test_join_errors(hub: LoopbackHub) -> void:
	print("Join errors")
	_take()
	NetService.join_room("ABCD1")
	await _pump(4)
	_check(_kinds() == ["server_error"] and events[0]["value"] == "invalid_code", "malformed code -> invalid_code")
	_check(not NetService.is_online(), "still offline after error")
	_take()
	NetService.join_room("ZZZZZ")
	await _pump(4)
	_check(_kinds() == ["server_error"] and events[0]["value"] == "not_found", "unknown code -> not_found")
	_take()
	# Retry after an error without reopening anything: the same service works.
	NetService.host_room()
	await _pump(4)
	_check(NetService.is_host() and _kinds() == ["created"], "service usable after errors")
	NetService.leave_room()
	LoopbackHub.for_url("loopback://test").reset()
	hub = LoopbackHub.for_url("loopback://test")
	hub.relay_binary = true
	await _pump(2)
	_take()

func _test_leave_in_lobby(hub: LoopbackHub) -> void:
	print("Guest leaves in lobby, host room stays")
	_take()
	NetService.host_room()
	await _pump(4)
	var code := NetService.room_code
	var guest := _guest_net()
	guest.join_room(code)
	await _pump(4)
	_take()
	guest.leave_room()
	guest.queue_free()
	await _pump(4)
	_check(_kinds() == ["peer_left"], "host sees guest leave")
	_check(NetService.is_host(), "host still in room")
	# Host can still send to the room; a new guest gets LOBBY_INFO again.
	var guest2 := _guest_net()
	var guest_events: Array = []
	guest2.lobby_info_received.connect(func(level_id): guest_events.append(level_id))
	guest2.join_room(code)
	await _pump(4)
	NetService.send_lobby_info(7)
	await _pump(4)
	_check(guest_events == [7], "host re-sends lobby info to the new guest")
	guest2.leave_room()
	guest2.queue_free()
	await _pump(3)
	NetService.leave_room()
	await _pump(2)
	_check(hub.room_count() == 0, "room freed after host leaves")
	_take()

func _test_host_leaves(hub: LoopbackHub) -> void:
	print("Host leaves notifies guest")
	_take()
	NetService.host_room()
	await _pump(4)
	var code := NetService.room_code
	var guest := _guest_net()
	_connect_recorders(guest)
	guest.join_room(code)
	await _pump(4)
	_take()
	NetService.leave_room()
	await _pump(4)
	_check(not guest.is_online(), "guest offline after host leave")
	_check(_kinds() == ["peer_left"], "guest got peer_left: %s" % str(_kinds()))
	guest.queue_free()
	await _pump(2)
	_take()

func _test_full_and_cap(hub: LoopbackHub) -> void:
	print("Full room and room cap")
	_take()
	NetService.host_room()
	await _pump(4)
	var code := NetService.room_code
	var guest := _guest_net()
	guest.join_room(code)
	await _pump(4)
	_take()
	var late := _guest_net()
	_connect_recorders(late)
	late.join_room(code)
	await _pump(4)
	_check(_kinds() == ["server_error"] and events[0]["value"] == "full", "third player gets full")
	late.queue_free()
	guest.leave_room()
	guest.queue_free()
	await _pump(3)
	NetService.leave_room()
	await _pump(2)
	_take()

	hub.room_cap = 1
	_take()
	NetService.host_room()
	await _pump(4)
	_check(NetService.is_host() and _kinds() == ["created"], "first room with cap 1 created")
	_take()
	var host2 := _guest_net()
	_connect_recorders(host2)
	host2.host_room()
	await _pump(4)
	_check(_kinds() == ["server_error"] and events[0]["value"] == "busy", "second room gets busy")
	host2.queue_free()
	NetService.leave_room()
	await _pump(2)
	hub.room_cap = 0
	_take()

func _test_channel_protocol(hub: LoopbackHub) -> void:
	print("Channel guest->host: READY and INPUT bytes")
	_take()
	NetService.host_room()
	await _pump(4)
	var code := NetService.room_code
	var guest := _guest_net()
	guest.join_room(code)
	await _pump(4)
	var got_ops: Array = []
	var got_inputs: Array = []
	NetService.channel().packet_received.connect(func(op, payload):
		got_ops.append(op)
		if op == NetChannel.Opcode.INPUT and payload.size() == 1:
			got_inputs.append(payload[0]))
	guest.send_ready()
	for m in [1, 9, 0, 17]:
		guest.send_input(m)
	await _pump(4)
	_check(got_ops == [NetChannel.Opcode.READY, NetChannel.Opcode.INPUT, NetChannel.Opcode.INPUT,
			NetChannel.Opcode.INPUT, NetChannel.Opcode.INPUT], "opcodes in order: %s" % str(got_ops))
	_check(got_inputs == [1, 9, 0, 17], "INPUT masks intact: %s" % str(got_inputs))
	# Host-only API on a guest is refused locally (no frame sent).
	guest.send_lobby_info(2)
	guest.start_match(2)
	guest.send_match_result({})
	await _pump(3)
	_check(got_ops.size() == 5, "guest host-only calls send nothing")
	# Guest-only API on the host is refused locally too.
	var guest_ops: Array = []
	guest.channel().packet_received.connect(func(op, _p): guest_ops.append(op))
	NetService.send_ready()
	NetService.send_input(3)
	await _pump(3)
	_check(guest_ops.is_empty(), "host ready/input send nothing")
	# Oversize binary frame: the server drops the guest (64 KiB limit).
	var big := PackedByteArray()
	big.resize(64 * 1024 + 1)
	guest.channel().send(NetChannel.Opcode.INPUT, big)
	await _pump(6)
	_check(not guest.is_online(), "guest disconnected on oversize frame")
	await _pump(4)
	_check(_kinds().has("peer_left"), "host notified of peer_left after oversize drop")
	guest.queue_free()
	NetService.leave_room()
	await _pump(2)
	_take()

func _test_drop_midroom(hub: LoopbackHub) -> void:
	print("Dropped connection mid-room")
	_take()
	var host := _guest_net()
	_connect_recorders(host)
	host.host_room()
	await _pump(4)
	var code: String = host.room_code
	var guest := _guest_net()
	_connect_recorders(guest)
	guest.join_room(code)
	await _pump(4)
	events.clear()
	# Drop the guest's link server-side.
	var gid := hub.id_of(guest._link)
	hub.drop(gid, "unreachable")
	await _pump(4)
	_check(not guest.is_online(), "guest knows it is disconnected")
	_check(_kinds() == ["disconnected", "peer_left"], "guest disconnected + host peer_left: %s" % str(_kinds()))
	guest.queue_free()
	host.queue_free()
	await _pump(2)
	_take()

func _test_unreachable(hub: LoopbackHub) -> void:
	print("Unreachable server")
	_take()
	var saved := ConfigService.config.online_server
	ConfigService.config.online_server = "loopback://nothing"
	LoopbackHub.for_url("loopback://nothing").refusing = true
	NetService.host_room()
	await _pump(4)
	_check(_kinds() == ["server_error"] and events[0]["value"] == "UNREACHABLE", "refused connect -> UNREACHABLE")
	_take()
	var slow := LoopbackHub.for_url("loopback://nothing")
	slow.refusing = false
	slow.connect_delay_polls = 2
	NetService.host_room()
	await _pump(1)
	_check(events.is_empty(), "no answer while the handshake is pending")
	await _pump(8)
	_check(NetService.is_host() and _kinds() == ["created"], "connects after handshake polls")
	NetService.leave_room()
	ConfigService.config.online_server = saved
	await _pump(2)
	_take()

func _test_channel_encoding() -> void:
	print("NetChannel encoding")
	var link := LoopbackLink.new()
	link.connect_to("loopback://chan")
	link.poll()
	var ch := NetChannel.new(link)
	var encoded: Array = []
	# Spy on what the channel writes on the link.
	var spy := _SpyLink.new()
	spy.state = RelayLink.State.OPEN
	var ch2 := NetChannel.new(spy)
	var got: Array = []
	ch2.packet_received.connect(func(op, payload): got.append([op, payload]))
	ch2.send(NetChannel.Opcode.LOBBY_INFO, PackedByteArray([0, 7]))
	encoded = spy.sent.duplicate()
	_check(encoded.size() == 1 and encoded[0] == PackedByteArray([NetChannel.Opcode.LOBBY_INFO, 0, 7]),
			"frame is [opcode][payload]")
	# Empty payload round trip through the receive path.
	spy.emit_binary(PackedByteArray([NetChannel.Opcode.READY]))
	_check(got.size() == 1 and got[0][0] == NetChannel.Opcode.READY and got[0][1].is_empty(),
			"receive empty payload")
	# Empty binary frame is ignored.
	spy.emit_binary(PackedByteArray())
	_check(got.size() == 1, "empty frame ignored")
	# Link close reaches the channel once.
	var reasons: Array = []
	ch2.disconnected.connect(func(reason): reasons.append(reason))
	spy.emit_closed("unreachable")
	spy.emit_closed("again")
	_check(reasons == ["unreachable"] and not ch2.is_open(), "disconnected emitted once")
	_check(not ch2.send(NetChannel.Opcode.READY), "send fails after disconnect")
	ch.close()
	ch2.close()

class _SpyLink extends RelayLink:
	var state: int = RelayLink.State.OPEN
	var sent: Array = []
	func get_state() -> int:
		return state
	func send_binary(data: PackedByteArray) -> bool:
		sent.append(data)
		return true
	func send_text(_text: String) -> bool:
		return true
	func emit_binary(data: PackedByteArray) -> void:
		binary_received.emit(data)
	func emit_closed(reason: String) -> void:
		state = RelayLink.State.CLOSED
		closed.emit(reason)

func _test_live_server() -> void:
	print("Live WebSocketLink")
	var ws_url := OS.get_environment("OPEN_HEADON_TEST_WS")
	if ws_url.is_empty():
		print("  skip: OPEN_HEADON_TEST_WS not set")
		return
	var link := WebSocketLink.new()
	var states: Array = []
	var texts: Array = []
	var binaries: Array = []
	link.connected.connect(func(): states.append("connected"))
	link.closed.connect(func(reason): states.append("closed:" + reason))
	link.text_received.connect(func(t): texts.append(t))
	link.binary_received.connect(func(b): binaries.append(b))
	_check(link.connect_to(ws_url) == OK, "ws connect_to accepted")
	await _wait_until(func(): return states.has("connected"), 5.0, [link])
	_check(states.has("connected"), "connected to live server: %s" % str(states))
	if not states.has("connected"):
		return
	link.send_text(JSON.stringify({"type": "create", "max_players": 2}))
	await _wait_until(func(): return not texts.is_empty(), 5.0, [link])
	_check(not texts.is_empty(), "server answered create")
	if texts.is_empty():
		link.close()
		return
	var created = JSON.parse_string(texts[0])
	_check(created is Dictionary and created["type"] == "created" and String(created["code"]).length() == 5,
			"created message with 5-char code")
	var code := String(created["code"])
	# Second link joins; binary relay works in both directions.
	var guest := WebSocketLink.new()
	var gstates: Array = []
	var gtexts: Array = []
	var gbin: Array = []
	guest.connected.connect(func(): gstates.append("connected"))
	guest.closed.connect(func(reason): gstates.append("closed:" + reason))
	guest.text_received.connect(func(t): gtexts.append(t))
	guest.binary_received.connect(func(b): gbin.append(b))
	guest.connect_to(ws_url)
	await _wait_until(func(): return gstates.has("connected"), 5.0, [link, guest])
	guest.send_text(JSON.stringify({"type": "join", "code": code}))
	await _wait_until(func(): return not gtexts.is_empty() and not texts.is_empty(), 5.0, [link, guest])
	_check(texts.size() >= 2 and String(JSON.parse_string(texts[1])["type"]) == "peer_joined",
			"host got peer_joined")
	guest.send_binary(PackedByteArray([5, 1, 2, 3]))
	await _wait_until(func(): return not binaries.is_empty(), 5.0, [link, guest])
	_check(binaries.size() == 1 and binaries[0] == PackedByteArray([5, 1, 2, 3]), "binary relay guest->host")
	link.send_binary(PackedByteArray([4, 7]))
	await _wait_until(func(): return not gbin.is_empty(), 5.0, [link, guest])
	_check(gbin.size() == 1 and gbin[0] == PackedByteArray([4, 7]), "binary relay host->guest")
	# Host leaves: guest is told peer_left (NetService then closes the guest's
	# own link; the raw link stays open until closed locally).
	texts.clear()
	link.close()
	await _wait_until(func(): return gtexts.has('{"type":"peer_left"}'), 5.0, [guest, link])
	_check(gtexts.has('{"type":"peer_left"}'), "guest got peer_left: %s" % str(gtexts))
	guest.close()
	# Unreachable port: connect_to then closed:unreachable.
	var dead := WebSocketLink.new()
	var dstates: Array = []
	dead.closed.connect(func(reason): dstates.append(reason))
	dead.connect_to("ws://127.0.0.1:1/ws")
	await _wait_until(func(): return not dstates.is_empty(), 5.0, [dead])
	_check(dstates == ["unreachable"], "connection refused -> closed unreachable: %s" % str(dstates))

## Waits until predicate() is true, polling every frame, for at most
## `seconds` of real time (headless frames are uncapped, so frame counts are
## not a time unit for socket handshakes).
func _wait_until(predicate: Callable, seconds: float = 5.0, links: Array = []) -> void:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		for l in links:
			l.poll()
		if predicate.call():
			return
		await get_tree().process_frame
