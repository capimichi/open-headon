class_name RelayLink
extends RefCounted

## Transport underneath NetChannel: a text channel (JSON control messages of
## the relay server) and a binary channel (opaque game frames), plus a
## non-blocking poll that turns transport state into events.
##
## Concrete links: WebSocketLink (real server, ws:// or wss://) and
## LoopbackLink (in-process fake server for headless tests, same rules).
## The link never parses game frames: it only moves strings and PackedByteArrays
## between the caller and the peer.

signal connected
signal text_received(text: String)
signal binary_received(data: PackedByteArray)
signal closed(reason: String)

enum State { CONNECTING, OPEN, CLOSED }

## URL of the relay server (only for network links; loopback links use "").
var url: String = ""

func get_state() -> int:
	return State.CLOSED

## True while the socket can send (OPEN).
func is_open() -> bool:
	return get_state() == State.OPEN

## Advances the transport and emits the signals for anything that happened.
func poll() -> void:
	pass

## Queues a text message. Returns false when not connected.
func send_text(_text: String) -> bool:
	return false

## Queues a binary message. Returns false when not connected.
func send_binary(_data: PackedByteArray) -> bool:
	return false

## Closes the link (idempotent). No closed signal is emitted by this call.
func close() -> void:
	pass
