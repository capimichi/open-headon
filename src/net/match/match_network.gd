class_name MatchNetwork
extends Node

## Online match replication (WAR 1v1), child of the online ArenaController.
##
## Host: authority. It runs the same simulation as offline (ships read a
## RemoteInputSource for player 2 fed by INPUT packets), waits for the guest's
## READY before unpausing the frozen arena, then sends a binary SNAPSHOT every
## physics frame (60 Hz) plus one EVENT packet per frame with the one-shot
## sounds/effects/particle requests/shapes collected from EventBus and from
## the ParticlePool capture log. At the end of the match it sends MATCH_RESULT.
##
## Guest: both ships are replicas driven by the interpolated snapshot stream
## (~33 ms delay, direct snap on respawn/teleport), the local player's input
## (p1_* bindings) is sent as 1-byte INPUT masks every physics frame, the
## projectiles are extrapolated replicas reconciled by net id, and the EVENTs
## are replayed on EventBus / the visual-only ParticlePool. MATCH_RESULT is
## re-emitted as EventBus.match_finished, the single end-of-match path.

signal ready_timeout

const READY_TIMEOUT_MS: int = 10000
const INTERP_DELAY_MS: int = 33
const STALE_MS: int = 250
const SNAP_DISTANCE: float = 48.0
const MAX_BUFFER: int = 32

## EVENT record types (one EVENT payload is a sequence of records).
const EV_SFX: int = 1
const EV_EXPLOSION: int = 2
const EV_SHRAPNEL: int = 3
const EV_FRAG_BURST: int = 4
const EV_HIT_PUFFS: int = 5
const EV_DUST_PUFFS: int = 6
const EV_SPLASH: int = 7
const EV_BOOST: int = 8
const EV_SHAPES: int = 9
const EV_SHIP_DESTROYED: int = 10
const EV_SHIP_SPAWNED: int = 11
const EV_PROJECTILE: int = 12

var arena: ArenaController = null
var net: Node = null
## True on the host (set in _ready from NetService.role); also read by the
## arena right after add_child to freeze the host before READY.
var is_host: bool = false

var _channel: NetChannel = null
var _started: bool = false
var _finished: bool = false
var _timed_out: bool = false
var _tick: int = 0
var _next_projectile_id: int = 0
var _ready_wait_start_ms: int = 0
## Safety timeout while waiting for the guest READY (tests lower it).
var ready_timeout_ms: int = READY_TIMEOUT_MS

## Host: pending EVENT records of the current physics frame.
var _ev_buf: StreamPeerBuffer = StreamPeerBuffer.new()
## True while this process is emitting EventBus signals on behalf of a
## replayed host event or a received MATCH_RESULT. In game only one machine
## runs per process, but in the single-process tests the host's MatchNetwork
## listens on the same EventBus: it must not capture its own echoes.
static var _emitting_replay: bool = false
## Guest: local input source (p1_* bindings on this machine).
var _local_input: LocalInputSource = null
## Guest: snapshot buffer (oldest first), each entry has "ms" (receive tick).
var _buffer: Array[Dictionary] = []
## Guest: projectile replicas by net id.
var _projectiles: Dictionary = {}

func _ready() -> void:
	process_priority = 20
	if net == null or not is_instance_valid(net):
		return
	is_host = net.is_host()
	_channel = net.channel()
	if _channel != null:
		_channel.packet_received.connect(_on_packet)
	if is_host:
		_ready_wait_start_ms = Time.get_ticks_msec()
		net.peer_ready.connect(_on_peer_ready)
		EventBus.play_sfx_requested.connect(_on_ev_sfx)
		EventBus.explosion_occurred.connect(_on_ev_explosion)
		EventBus.shrapnel_requested.connect(_on_ev_shrapnel)
		EventBus.frag_burst_requested.connect(_on_ev_frag_burst)
		EventBus.hit_puffs_requested.connect(_on_ev_hit_puffs)
		EventBus.dust_puffs_requested.connect(_on_ev_dust_puffs)
		EventBus.splash_requested.connect(_on_ev_splash)
		EventBus.boost_requested.connect(_on_ev_boost)
		EventBus.ship_destroyed.connect(_on_ev_ship_destroyed)
		EventBus.ship_spawned.connect(_on_ev_ship_spawned)
		EventBus.projectile_fired.connect(_on_ev_projectile_fired)
		EventBus.match_finished.connect(_on_ev_match_finished)
	else:
		_local_input = LocalInputSource.new("p1")
		_started = true
		net.send_ready()

func _exit_tree() -> void:
	if is_host:
		for method in ["_on_ev_sfx", "_on_ev_explosion", "_on_ev_shrapnel",
				"_on_ev_frag_burst", "_on_ev_hit_puffs", "_on_ev_dust_puffs",
				"_on_ev_splash", "_on_ev_boost", "_on_ev_ship_destroyed",
				"_on_ev_ship_spawned", "_on_ev_projectile_fired",
				"_on_ev_match_finished"]:
			var sig := _bus_signal_for(method)
			var cb := Callable(self, method)
			if sig.is_connected(cb):
				sig.disconnect(cb)
		if net != null and is_instance_valid(net):
			var cb_r := Callable(self, "_on_peer_ready")
			if net.peer_ready.is_connected(cb_r):
				net.peer_ready.disconnect(cb_r)
	if _channel != null:
		var cb_p := Callable(self, "_on_packet")
		if _channel.packet_received.is_connected(cb_p):
			_channel.packet_received.disconnect(cb_p)
		_channel = null

func _bus_signal_for(method: String) -> Signal:
	match method:
		"_on_ev_sfx":
			return EventBus.play_sfx_requested
		"_on_ev_explosion":
			return EventBus.explosion_occurred
		"_on_ev_shrapnel":
			return EventBus.shrapnel_requested
		"_on_ev_frag_burst":
			return EventBus.frag_burst_requested
		"_on_ev_hit_puffs":
			return EventBus.hit_puffs_requested
		"_on_ev_dust_puffs":
			return EventBus.dust_puffs_requested
		"_on_ev_splash":
			return EventBus.splash_requested
		"_on_ev_boost":
			return EventBus.boost_requested
		"_on_ev_ship_destroyed":
			return EventBus.ship_destroyed
		"_on_ev_ship_spawned":
			return EventBus.ship_spawned
		"_on_ev_projectile_fired":
			return EventBus.projectile_fired
		_:
			return EventBus.match_finished

# --- Host: READY handshake ---------------------------------------------------

func _on_peer_ready() -> void:
	if not is_host or _started or _finished:
		return
	_started = true
	if arena != null:
		arena.set_simulation_paused(false)

func _process(_delta: float) -> void:
	if not is_host or _started or _finished or _timed_out:
		return
	if Time.get_ticks_msec() - _ready_wait_start_ms >= ready_timeout_ms:
		_timed_out = true
		ready_timeout.emit()

func _physics_process(_delta: float) -> void:
	if is_host:
		if not _started or _finished or arena == null or _channel == null:
			return
		if not _channel.is_open():
			return
		_tick += 1
		_flush_events()
		_channel.send(NetChannel.Opcode.SNAPSHOT, build_snapshot_payload())
		return
	# Guest.
	if not _started:
		return
	if not _finished and net != null and is_instance_valid(net):
		var mask := _local_input.sample_tick() if _local_input != null else 0
		net.send_input(mask)
	_apply_interpolated(Time.get_ticks_msec())

# --- Packet dispatch ---------------------------------------------------------

func _on_packet(opcode: int, payload: PackedByteArray) -> void:
	match opcode:
		NetChannel.Opcode.INPUT:
			if is_host and payload.size() >= 1 and arena != null \
					and arena.remote_input != null:
				arena.remote_input.push_mask(int(payload[0]))
		NetChannel.Opcode.SNAPSHOT:
			if not is_host:
				apply_snapshot_payload(payload, Time.get_ticks_msec())
		NetChannel.Opcode.EVENT:
			if not is_host:
				_emitting_replay = true
				_replay_events(payload)
				_emitting_replay = false
		NetChannel.Opcode.MATCH_RESULT:
			if not is_host:
				_on_match_result(payload)

func _on_match_result(payload: PackedByteArray) -> void:
	if _finished:
		return
	_finished = true
	var parsed = JSON.parse_string(payload.get_string_from_utf8())
	if parsed is Dictionary:
		EventBus.match_finished.emit(parsed)

# --- Host: event capture -----------------------------------------------------

func _ev_open(kind: int) -> void:
	_ev_buf.put_u8(kind)

func _ev_sfx(name: String, pos: Vector2) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_open(EV_SFX)
	_ev_buf.put_utf8_string(name)
	_ev_buf.put_float(pos.x)
	_ev_buf.put_float(pos.y)

func _ev_pos2(kind: int, pos: Vector2) -> void:
	_ev_open(kind)
	_ev_buf.put_float(pos.x)
	_ev_buf.put_float(pos.y)

func _on_ev_sfx(sfx_name: String, position: Vector2) -> void:
	_ev_sfx(sfx_name, position)

func _on_ev_explosion(position: Vector2, radius: float) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_pos2(EV_EXPLOSION, position)
	_ev_buf.put_float(radius)

func _on_ev_shrapnel(position: Vector2, count: int, base_velocity: Vector2) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_pos2(EV_SHRAPNEL, position)
	_ev_buf.put_u16(clampi(count, 0, 65535))
	_ev_buf.put_float(base_velocity.x)
	_ev_buf.put_float(base_velocity.y)

func _on_ev_frag_burst(position: Vector2, base_velocity: Vector2) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_pos2(EV_FRAG_BURST, position)
	_ev_buf.put_float(base_velocity.x)
	_ev_buf.put_float(base_velocity.y)

func _on_ev_hit_puffs(position: Vector2, count: int, owner_id: int) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_pos2(EV_HIT_PUFFS, position)
	_ev_buf.put_u16(clampi(count, 0, 65535))
	_ev_buf.put_u8(owner_id & 0xFF)

func _on_ev_dust_puffs(position: Vector2, count: int) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_pos2(EV_DUST_PUFFS, position)
	_ev_buf.put_u16(clampi(count, 0, 65535))

func _on_ev_splash(position: Vector2, count: int) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_pos2(EV_SPLASH, position)
	_ev_buf.put_u16(clampi(count, 0, 65535))

func _on_ev_boost(position: Vector2, ship_velocity: Vector2,
		angle_degrees: float, owner_id: int) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_pos2(EV_BOOST, position)
	_ev_buf.put_float(ship_velocity.x)
	_ev_buf.put_float(ship_velocity.y)
	_ev_buf.put_float(angle_degrees)
	_ev_buf.put_u8(owner_id & 0xFF)

func _on_ev_ship_destroyed(player_id: int, killer_id: int) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_open(EV_SHIP_DESTROYED)
	_ev_buf.put_u8(player_id & 0xFF)
	_ev_buf.put_u8(killer_id & 0xFF)

func _on_ev_ship_spawned(player_id: int, position: Vector2) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	_ev_open(EV_SHIP_SPAWNED)
	_ev_buf.put_u8(player_id & 0xFF)
	_ev_buf.put_float(position.x)
	_ev_buf.put_float(position.y)

## Host: a projectile was spawned during the physics step, after the last
## snapshot: send it at once so the replica appears on the guest on the same
## frame (a short-lived bullet could otherwise die before the next snapshot).
## The snapshot keeps the projectile list for reconciliation.
func _on_ev_projectile_fired(player_id: int, weapon_id: int, origin: Vector2,
		velocity: Vector2) -> void:
	if not is_host or not _started or _finished or _emitting_replay:
		return
	if arena == null:
		return
	for child in arena.world_root.get_children():
		var proj := child as ProjectileController
		if proj == null or proj.replica or proj.is_queued_for_deletion():
			continue
		if proj.net_id != 0 or proj.shooter_player_id != player_id:
			continue
		if proj.global_position.distance_to(origin) > 24.0:
			continue
		_next_projectile_id += 1
		proj.net_id = _next_projectile_id
		_ev_open(EV_PROJECTILE)
		_ev_buf.put_u32(proj.net_id)
		_ev_buf.put_u8(proj.kind & 0xFF)
		_ev_buf.put_u8(proj.shooter_player_id & 0xFF)
		_ev_buf.put_float(proj.global_position.x)
		_ev_buf.put_float(proj.global_position.y)
		_ev_buf.put_float(proj.velocity.x)
		_ev_buf.put_float(proj.velocity.y)
		_ev_buf.put_float(proj.age)
		return

func _on_ev_match_finished(result: Dictionary) -> void:
	if not is_host or _finished or _emitting_replay:
		return
	_finished = true
	# The result is the only end-of-match channel: no EVENT, just MATCH_RESULT.
	if net != null and is_instance_valid(net):
		net.send_match_result(result)

## Encodes the shapes/dust captured by the particle pool during this frame
## and sends the accumulated EVENT payload (one packet per frame when needed).
func _flush_events() -> void:
	if arena != null and arena.particle_pool != null:
		var captured: Array = arena.particle_pool.drain_captured()
		var shapes: Array = []
		for cap in captured:
			if String(cap.get("kind", "")) == "shape":
				shapes.append(cap)
			else:
				_on_ev_dust_puffs(cap["pos"], int(cap["count"]))
		if not shapes.is_empty():
			_ev_open(EV_SHAPES)
			_ev_buf.put_u16(clampi(shapes.size(), 0, 65535))
			for cap in shapes:
				var pos: Vector2 = cap["pos"]
				var vel: Vector2 = cap["vel"]
				_ev_buf.put_float(pos.x)
				_ev_buf.put_float(pos.y)
				_ev_buf.put_float(vel.x)
				_ev_buf.put_float(vel.y)
				_ev_buf.put_u8(int(cap["counter"]) & 0xFF)
				_ev_buf.put_u8(int(cap["type"]) & 0xFF)
				_ev_buf.put_u8(int(cap["owner"]) & 0xFF)
	var payload := _ev_buf.data_array
	_ev_buf = StreamPeerBuffer.new()
	if payload.size() > 0 and _channel != null:
		_channel.send(NetChannel.Opcode.EVENT, payload)

# --- Host: snapshot encoding -------------------------------------------------

func _assign_projectile_ids() -> Array:
	var out: Array = []
	if arena == null or arena.world_root == null:
		return out
	for child in arena.world_root.get_children():
		var proj := child as ProjectileController
		if proj == null or proj.replica or proj.is_queued_for_deletion():
			continue
		if proj.net_id == 0:
			_next_projectile_id += 1
			proj.net_id = _next_projectile_id
		out.append(proj)
	return out

## Builds the SNAPSHOT payload from the host's current arena state. Public so
## tests can inspect/feed snapshots without a transport.
func build_snapshot_payload() -> PackedByteArray:
	var rules: MatchRulesService = arena.match_rules if arena != null else null
	var ships: Array = []
	if arena != null:
		for ship in arena.ships:
			if ship != null and is_instance_valid(ship):
				ships.append(ship.snapshot_state())
	var raw := _assign_projectile_ids()
	var projectiles: Array = []
	for proj in raw:
		projectiles.append({"id": proj.net_id, "kind": proj.kind,
				"owner": proj.shooter_player_id,
				"pos": proj.global_position, "vel": proj.velocity,
				"age": proj.age})
	return encode_snapshot(
		_tick,
		rules.timer if rules != null else 0.0,
		rules.star_active if rules != null else false,
		rules.star_position if rules != null else Vector2.ZERO,
		rules.star_anim_time if rules != null else 0.0,
		ships, projectiles)

## SNAPSHOT wire encoder. ships: array of ShipController.snapshot_state()
## dictionaries; projectiles: array of {id, kind, owner, pos, vel, age}.
static func encode_snapshot(
		tick: int,
		timer: float,
		star_active: bool,
		star_pos: Vector2,
		star_anim: float,
		ships: Array,
		projectiles: Array
	) -> PackedByteArray:
	var buf := StreamPeerBuffer.new()
	buf.put_u32(tick & 0xFFFFFFFF)
	buf.put_float(timer)
	buf.put_u8(1 if star_active else 0)
	buf.put_float(star_pos.x)
	buf.put_float(star_pos.y)
	buf.put_float(star_anim)
	buf.put_u8(ships.size() & 0xFF)
	for d in ships:
		_put_ship(buf, d)
	buf.put_u16(projectiles.size() & 0xFFFF)
	for proj in projectiles:
		buf.put_u32(int(proj["id"]) & 0xFFFFFFFF)
		buf.put_u8(int(proj["kind"]) & 0xFF)
		buf.put_u8(int(proj["owner"]) & 0xFF)
		var pos: Vector2 = proj["pos"]
		var vel: Vector2 = proj["vel"]
		buf.put_float(pos.x)
		buf.put_float(pos.y)
		buf.put_float(vel.x)
		buf.put_float(vel.y)
		buf.put_float(float(proj["age"]))
	return buf.data_array

static func _put_ship(buf: StreamPeerBuffer, d: Dictionary) -> void:
	var pos: Vector2 = d["position"]
	var vel: Vector2 = d["velocity"]
	buf.put_float(pos.x)
	buf.put_float(pos.y)
	buf.put_float(vel.x)
	buf.put_float(vel.y)
	buf.put_float(d["angle"])
	var flags := 0
	if d["alive"]:
		flags |= 1
	if d["docked"]:
		flags |= 2
	if d["in_water"]:
		flags |= 4
	if d["thrusting"]:
		flags |= 8
	if d["hit_flash"]:
		flags |= 16
	buf.put_u8(flags)
	buf.put_u8(int(d["docked_platform_code"]) & 0xFF)
	buf.put_float(d["respawn_timer"])
	buf.put_u8(int(d["lives"]) & 0xFF)
	buf.put_u32(int(d["score"]) & 0xFFFFFFFF)
	buf.put_u16(clampi(int(d["shield"]), 0, 65535))
	buf.put_u16(clampi(int(d["fuel"]), 0, 65535))
	buf.put_u16(clampi(int(d["ammo_gun"]), 0, 65535))
	buf.put_u16(clampi(int(d["ammo_special"]), 0, 65535))
	buf.put_u8(int(d["selected_gun"]) & 0xFF)
	buf.put_u8(int(d["selected_special"]) & 0xFF)
	buf.put_u8(int(d["weapon_select_mode"]) & 0xFF)
	buf.put_32(int(d["player_label_timer"]))
	buf.put_float(d["out_of_control"])
	buf.put_float(d["water_timer"])
	buf.put_float(d["docking_cooldown"])
	buf.put_float(d["gun_cooldown"])
	buf.put_float(d["special_cooldown"])
	buf.put_float(d["weapon_switch_cooldown"])
	buf.put_float(d["gun2_muzzle_side"])

static func _read_ship(buf: StreamPeerBuffer) -> Dictionary:
	var pos := Vector2(buf.get_float(), buf.get_float())
	var vel := Vector2(buf.get_float(), buf.get_float())
	var angle := buf.get_float()
	var flags := buf.get_u8()
	var platform := buf.get_u8()
	return {
		"position": pos,
		"velocity": vel,
		"angle": angle,
		"alive": (flags & 1) != 0,
		"docked": (flags & 2) != 0,
		"in_water": (flags & 4) != 0,
		"thrusting": (flags & 8) != 0,
		"hit_flash": (flags & 16) != 0,
		"docked_platform_code": platform,
		"respawn_timer": buf.get_float(),
		"lives": buf.get_u8(),
		"score": buf.get_u32(),
		"shield": buf.get_u16(),
		"fuel": buf.get_u16(),
		"ammo_gun": buf.get_u16(),
		"ammo_special": buf.get_u16(),
		"selected_gun": buf.get_u8(),
		"selected_special": buf.get_u8(),
		"weapon_select_mode": buf.get_u8(),
		"player_label_timer": buf.get_32(),
		"out_of_control": buf.get_float(),
		"water_timer": buf.get_float(),
		"docking_cooldown": buf.get_float(),
		"gun_cooldown": buf.get_float(),
		"special_cooldown": buf.get_float(),
		"weapon_switch_cooldown": buf.get_float(),
		"gun2_muzzle_side": buf.get_float(),
	}

# --- Guest: snapshot decoding and application --------------------------------

## Decodes one SNAPSHOT payload. Empty dictionary when truncated.
static func decode_snapshot(data: PackedByteArray) -> Dictionary:
	if data.size() < 4:
		return {}
	var buf := StreamPeerBuffer.new()
	buf.data_array = data
	var tick := buf.get_u32()
	var timer := buf.get_float()
	var star_active := buf.get_u8() != 0
	var star_pos := Vector2(buf.get_float(), buf.get_float())
	var star_anim := buf.get_float()
	if buf.get_available_bytes() < 1:
		return {}
	var ship_count := buf.get_u8()
	var ships: Array = []
	# pos(8) vel(8) angle(4) flags(1) platform(1) respawn(4) lives(1)
	# score(4) 4 resources(8) 3 selection bytes(3) label timer(4)
	# 7 cooldown/state floats(28) = 74 bytes.
	var expected_ship_bytes := 74
	for _i in range(ship_count):
		if buf.get_available_bytes() < expected_ship_bytes:
			return {}
		ships.append(_read_ship(buf))
	if buf.get_available_bytes() < 2:
		return {}
	var proj_count := buf.get_u16()
	var projectiles: Array = []
	for _i in range(proj_count):
		if buf.get_available_bytes() < 26:
			break
		var id := buf.get_u32()
		var kind := buf.get_u8()
		var owner := buf.get_u8()
		var pos := Vector2(buf.get_float(), buf.get_float())
		var vel := Vector2(buf.get_float(), buf.get_float())
		var age := buf.get_float()
		projectiles.append({"id": id, "kind": kind, "owner": owner,
				"pos": pos, "vel": vel, "age": age})
	return {
		"tick": tick,
		"timer": timer,
		"star_active": star_active,
		"star_pos": star_pos,
		"star_anim": star_anim,
		"ships": ships,
		"projectiles": projectiles,
	}

## Guest: one SNAPSHOT arrived at recv_ms (Time.get_ticks_msec). Public for
## deterministic tests.
func apply_snapshot_payload(payload: PackedByteArray, recv_ms: int) -> void:
	if is_host or arena == null:
		return
	var decoded := decode_snapshot(payload)
	if decoded.is_empty():
		return
	decoded["ms"] = recv_ms
	_buffer.append(decoded)
	while _buffer.size() > 1 and recv_ms - int(_buffer[0]["ms"]) > STALE_MS:
		_buffer.pop_front()
	while _buffer.size() > MAX_BUFFER:
		_buffer.pop_front()
	if arena.match_rules != null:
		arena.match_rules.timer = decoded["timer"]
		arena.match_rules.star_active = decoded["star_active"]
		arena.match_rules.star_position = decoded["star_pos"]
		arena.match_rules.star_anim_time = decoded["star_anim"]
	_reconcile_projectiles(decoded["projectiles"], recv_ms)

func snapshot_count() -> int:
	return _buffer.size()

func _apply_interpolated(now_ms: int) -> void:
	if _buffer.is_empty() or arena == null:
		return
	var newest: Dictionary = _buffer[_buffer.size() - 1]
	var oldest: Dictionary = _buffer[0]
	var render_ms := now_ms - INTERP_DELAY_MS
	var a: Dictionary = newest
	var b: Dictionary = newest
	if render_ms <= int(oldest["ms"]):
		a = oldest
		b = oldest
	elif render_ms < int(newest["ms"]):
		for i in range(_buffer.size() - 1):
			if int(_buffer[i]["ms"]) <= render_ms \
					and int(_buffer[i + 1]["ms"]) >= render_ms:
				a = _buffer[i]
				b = _buffer[i + 1]
				break
	var alpha := 0.0
	var span := int(b["ms"]) - int(a["ms"])
	if span > 0:
		alpha = clampf(float(render_ms - int(a["ms"])) / float(span), 0.0, 1.0)
	var count := mini(arena.ships.size(), mini(a["ships"].size(), b["ships"].size()))
	for i in range(count):
		var sa: Dictionary = a["ships"][i]
		var sb: Dictionary = b["ships"][i]
		var state: Dictionary = interpolate_ship(sa, sb, alpha)
		var ship: ShipController = arena.ships[i]
		if ship != null and is_instance_valid(ship):
			ship.apply_snapshot(state)
		if arena.local_player_id == i + 1 and arena.hud != null:
			arena.hud.apply_snapshot_values(i + 1, int(state["shield"]),
					int(state["fuel"]), int(state["ammo_gun"]),
					int(state["ammo_special"]), int(state["lives"]),
					int(state["score"]))

## Guest: one ship state between two decoded snapshots. Position/velocity are
## interpolated and the angle follows the shortest arc, except on a respawn
## (alive flips) or a teleport (more than SNAP_DISTANCE px apart), where the
## newer snapshot is applied directly.
static func interpolate_ship(sa: Dictionary, sb: Dictionary, alpha: float) -> Dictionary:
	var state: Dictionary = sb.duplicate()
	if sa["alive"] != sb["alive"]:
		return state
	var pa: Vector2 = sa["position"]
	var pb: Vector2 = sb["position"]
	if pa.distance_to(pb) > SNAP_DISTANCE:
		return state
	state["position"] = pa.lerp(pb, alpha)
	state["velocity"] = (sa["velocity"] as Vector2).lerp(sb["velocity"], alpha)
	var a_rad := deg_to_rad(float(sa["angle"]))
	var b_rad := deg_to_rad(float(sb["angle"]))
	state["angle"] = wrapf(rad_to_deg(lerp_angle(a_rad, b_rad, alpha)), 0.0, 360.0)
	return state

func _reconcile_projectiles(list: Array, recv_ms: int) -> void:
	var seen := {}
	for entry in list:
		var id := int(entry["id"])
		seen[id] = true
		var proj: ProjectileController = _projectiles.get(id)
		if proj == null or not is_instance_valid(proj):
			proj = _spawn_projectile_replica(entry)
			if proj == null:
				continue
			_projectiles[id] = proj
		proj.apply_replica_snapshot(entry["pos"], entry["vel"],
				float(entry["age"]), float(recv_ms))
	for id in _projectiles.keys():
		if not seen.has(id):
			var old: ProjectileController = _projectiles[id]
			if old != null and is_instance_valid(old):
				old.queue_free()
			_projectiles.erase(id)

func _spawn_projectile_replica(entry: Dictionary) -> ProjectileController:
	if arena == null or arena.world_root == null or not arena.is_inside_tree():
		return null
	var scene: PackedScene = load("res://src/combat/views/projectile.tscn")
	var proj := scene.instantiate() as ProjectileController
	proj.setup(entry["pos"], entry["vel"], int(entry["owner"]),
			ProjectileController.BULLET_DAMAGE, arena.level_map,
			int(entry["kind"]), arena)
	proj.replica = true
	proj.net_id = int(entry["id"])
	proj.ships_group = arena.ship_group
	arena.world_root.add_child(proj)
	return proj

func projectile_ids() -> Array:
	return _projectiles.keys()

# --- Guest: event replay -----------------------------------------------------

func _replay_events(data: PackedByteArray) -> void:
	var buf := StreamPeerBuffer.new()
	buf.data_array = data
	while buf.get_available_bytes() > 0:
		var kind := buf.get_u8()
		match kind:
			EV_SFX:
				var sfx_name := buf.get_utf8_string()
				var pos := Vector2(buf.get_float(), buf.get_float())
				EventBus.play_sfx_requested.emit(sfx_name, pos)
			EV_EXPLOSION:
				var pos := Vector2(buf.get_float(), buf.get_float())
				var radius := buf.get_float()
				EventBus.explosion_occurred.emit(pos, radius)
			EV_SHRAPNEL:
				var pos := Vector2(buf.get_float(), buf.get_float())
				var count := buf.get_u16()
				var base := Vector2(buf.get_float(), buf.get_float())
				EventBus.shrapnel_requested.emit(pos, count, base)
			EV_FRAG_BURST:
				var pos := Vector2(buf.get_float(), buf.get_float())
				var base := Vector2(buf.get_float(), buf.get_float())
				EventBus.frag_burst_requested.emit(pos, base)
			EV_HIT_PUFFS:
				var pos := Vector2(buf.get_float(), buf.get_float())
				var count := buf.get_u16()
				var owner_id := buf.get_u8()
				EventBus.hit_puffs_requested.emit(pos, count, owner_id)
			EV_DUST_PUFFS:
				var pos := Vector2(buf.get_float(), buf.get_float())
				var count := buf.get_u16()
				EventBus.dust_puffs_requested.emit(pos, count)
			EV_SPLASH:
				var pos := Vector2(buf.get_float(), buf.get_float())
				var count := buf.get_u16()
				EventBus.splash_requested.emit(pos, count)
			EV_BOOST:
				var pos := Vector2(buf.get_float(), buf.get_float())
				var ship_vel := Vector2(buf.get_float(), buf.get_float())
				var angle := buf.get_float()
				var owner_id := buf.get_u8()
				EventBus.boost_requested.emit(pos, ship_vel, angle, owner_id)
			EV_SHAPES:
				var count := buf.get_u16()
				var positions := PackedVector2Array()
				var velocities := PackedVector2Array()
				var counters := PackedInt32Array()
				var types := PackedInt32Array()
				var owners := PackedInt32Array()
				for _i in range(count):
					if buf.get_available_bytes() < 23:
						break
					positions.append(Vector2(buf.get_float(), buf.get_float()))
					velocities.append(Vector2(buf.get_float(), buf.get_float()))
					counters.append(buf.get_u8())
					types.append(buf.get_u8())
					owners.append(buf.get_u8())
				if arena != null and arena.particle_pool != null:
					arena.particle_pool.add_bird_replica(
						positions, velocities, counters, types, owners)
			EV_SHIP_DESTROYED:
				var player_id := buf.get_u8()
				var killer_id := buf.get_u8()
				EventBus.ship_destroyed.emit(player_id, killer_id)
			EV_SHIP_SPAWNED:
				var player_id := buf.get_u8()
				var pos := Vector2(buf.get_float(), buf.get_float())
				EventBus.ship_spawned.emit(player_id, pos)
			EV_PROJECTILE:
				if buf.get_available_bytes() < 26:
					return
				var entry := {
					"id": buf.get_u32(),
					"kind": buf.get_u8(),
					"owner": buf.get_u8(),
					"pos": Vector2(buf.get_float(), buf.get_float()),
					"vel": Vector2(buf.get_float(), buf.get_float()),
					"age": buf.get_float(),
				}
				if arena != null:
					_reconcile_projectiles([entry], float(Time.get_ticks_msec()))
			_:
				return
