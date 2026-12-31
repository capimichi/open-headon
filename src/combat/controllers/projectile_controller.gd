class_name ProjectileController
extends Node2D

## Projectile used by guns and specials. Movement, gravity and hits are
## resolved against the logical level map, like the original; ships are
## hit-tested against their 24x24 sprite mask.
##
## The original keeps two arrays: ordinary bullets (FUN_00405ab0) and 7-float
## "birds" (FUN_00405010) used by specials. Both move by velocity * dt and
## ordinary bullets add 2 * 0.008 * dt of gravity per frame (69.12 px/s^2 at
## the fixed 60 Hz step). Ordinary bullets die on solid cells; there is no
## ricochet in the 1.1a binary (the "ric" sounds are ship-hit sounds).

enum Kind { NORMAL, FRAGMENT, HOMING, SHOCKWAVE }

const GRAVITY: float = 69.12
const SUBSTEP_PIXELS: float = 2.0
const UNIT_TO_PX_PER_SECOND: float = 72.0

## FUN_00409360 spawns 250 real shard bullets: 150 slow random ones and a ring
## of 100 bullets every 3.6 degrees at pi units/tick (226 px/s).
const FRAG_RANDOM_SHARDS: int = 150
const FRAG_RING_SHARDS: int = 100
const FRAG_RING_STEP_RADIANS: float = 0.06281407

## Special projectiles are owned for 7-float records with a per-tick timer:
## the fragmentation bomb and the shockwave start at 0xff and lose
## ftol(6 * dt) per tick; at the original 72 Hz reference (dt = 1.0) that is 6
## per tick, so they burst on the 43rd tick (255 - 6 * 43 = -3) = 43/72 s
## (0.597 s). The homing missile gains 10 per tick and starts steering past
## 511: 52 ticks = 52/72 s (~0.72 s).
const FRAGMENT_DELAY: float = 43.0 / 72.0
const SHOCKWAVE_DELAY: float = 43.0 / 72.0
const HOMING_DELAY: float = 0.72
## FUN_00405010: while homing, each axis of the position is overwritten with
## old +/- dt * 1.3 px (0x420688), discarding the missile's own velocity.
const HOMING_SPEED: float = 1.3 * UNIT_TO_PX_PER_SECOND # px/s per axis
## FUN_00405010 impact: if the bird counter is above 400 (0x190) the missile
## releases 100 real bullets (FUN_00408f10 type 8 writes into the 5-float
## bullet array) with (rand(255) - rand(255)) / 64 units/tick per axis. The
## counter gains 10 per tick, so 400 is 40 ticks and the check first passes on
## tick 41 (41/72 s).
const HOMING_BULLET_TIME: float = 41.0 / 72.0
const HOMING_BULLETS: int = 100
const HOMING_BULLET_JITTER: float = 1.0 / 64.0
## FUN_004046e0 special-2 branch: once the bird counter passes 0x1FF (the same
## lock threshold as the steering) a pixel ring pulses around the missile. The
## counter gains 10 per 72 Hz tick, the radius is ((counter >> 3) & 0x1F) + 1
## and the ring is sampled every int(1000 / radius) milliradians, i.e. about
## one pixel of arc. The colour is sprite-palette grey 0xDF + (radius >> 1):
## white while small, dark grey at full radius.
const HOMING_COUNTER_PER_SECOND: float = 10.0 * UNIT_TO_PX_PER_SECOND
const HOMING_RING_LOCK_COUNTER: int = 0x1ff
const HOMING_RING_POINTS: int = 6283
## FUN_00405ab0 marker branch: every bullet deals 1200 shield points.
const BULLET_DAMAGE: int = 1200

const FRAGMENT_RADIUS: float = 64.0

## FUN_00405ab0 terrain branch (0x405d2f-0x405e51): the bullet is tested
## against the per-player view rectangle (DAT_00429960 + 0x24*i, initialized
## by FUN_004081e0 and moved with the player each frame). x = rect[pos],
## y = rect[pos+1], w = rect[pos+2], h = rect[pos+3]; the hit registers when
## 0 < ftol(pos.x) - x < w - 1 and 0 < ftol(pos.y) - y < h - 1. The 50 dust
## puffs and the hit sound are emitted only if at least one rect matches; a
## bullet that dies on terrain outside every view rectangle is silent.
const TERRAIN_HIT_DUST: int = 50
## rand(0x7f) < 0x76 (=118/128, 0x405da9 cmp eax,0x75 jle) picks shipHit2;
## otherwise FUN_0040b580(2) picks ric1/ric2/ric3 (0, 1 or 2).
const TERRAIN_SHIPT_HIT_THRESHOLD: int = 0x76
const TERRAIN_RIC_SOUNDS: Array[String] = ["ric1", "ric2", "ric3"]

## FUN_00409360 is called with the bird's velocity scaled by 0x42069c = 0.25;
## the shards and the puff cloud inherit that fraction as a base velocity.
const FRAG_INHERITED_VELOCITY: float = 0.25
## FUN_004096f0 is the shockwave burst: 0x15e = 350 exhaust-pool puffs, type
## 0xff, random direction and a random speed of 386..450 px/s. The timer
## passes the bird velocity at 0.25 (0x42069c), a collision passes (0, 0).
## The function has no radius: it deals no damage and spawns no shards.
const SHOCKWAVE_PUFFS: int = 350
const SHOCKWAVE_INHERITED_VELOCITY: float = 0.25
## FUN_00405010 direct hit: the ship gets 2/3 of the bird velocity
## (0x420670) and 50 type-0x10 puffs (FUN_00408f10).
const FRAG_HIT_VELOCITY_FRACTION: float = 2.0 / 3.0
const FRAG_HIT_PUFFS: int = 50

## Ordinary bullets have no timer in FUN_00405ab0: they die only on a solid or
## reactive cell, on a ship marker, or when their centre leaves the map (the
## "Runaway Bullet" branch, which parks the record off-screen and frees it).
## Only the 7-float specials keep a per-tick counter.
var shooter_player_id: int = 1
var damage: int = 1200
var lifetime: float = INF
var level_map: LevelMapService = null
var velocity: Vector2 = Vector2.ZERO
var kind: int = Kind.NORMAL
var age: float = 0.0
## The original arms a lock tone (S2_2) when the missile starts homing and stops
## it on impact; the port plays it once, since it has no looping handle.
var _lock_beeped: bool = false
## Special projectiles splash once when they enter water (FUN_00405010 calls
## FUN_00409820 with one droplet on water cells).
var _in_water: bool = false
## Pre-move position of the current frame (old_x/old_y of FUN_00405ab0 and
## FUN_00405010): every effect the original emits uses it, while the map cell
## is read at the new position.
var last_old_position: Vector2 = Vector2.ZERO
## Optional arena reference (the "arena" group is the fallback): the terrain
## branch asks it whether the impact point falls inside a player view rect.
var arena: Node = null
## Ships group of the arena that owns this projectile (same as the shooter's
## ShipController.ships_group). Empty: resolved from the arena on demand.
var ships_group: String = ""

## Online match: the host assigns a monotonic id to every live projectile
## (MatchNetwork snapshot list). On the guest the projectile is a replica: no
## movement simulation, no collisions, no events; it extrapolates from the
## last host snapshot (velocity + gravity for NORMAL, capped at
## EXTRAPOLATION_CAP) for drawing only.
var net_id: int = 0
var replica: bool = false
const EXTRAPOLATION_CAP: float = 0.15
var _snap_pos: Vector2 = Vector2.ZERO
var _snap_vel: Vector2 = Vector2.ZERO
var _snap_age: float = 0.0
var _snap_ms: float = 0.0
var _has_snapshot: bool = false

## FUN_00405ab0 blits ordinary bullets as a single 0xe0 pixel, which is the
## white entry 32 of the sprite palette loaded with frames640.bear.
const BULLET_COLOR: Color = Color8(0xff, 0xff, 0xff)
## FUN_004046e0 draws special bird types (9) as a 3x3 plus: four 0xf0 arms
## (sprite palette entry 48, yellow) around a 0xcb core (entry 11, red) when
## the owner's selected special level is 2 (bed8). Every other level swaps
## them: red arms around a yellow core.
const SPECIAL_ARM_COLOR: Color = Color8(0xff, 0xff, 0x00)
const SPECIAL_CORE_COLOR: Color = Color8(0xff, 0x00, 0x00)

func _draw() -> void:
	if kind == Kind.NORMAL:
		draw_rect(Rect2(Vector2(-0.5, -0.5), Vector2.ONE), BULLET_COLOR)
		return
	var arm := special_arm_color()
	var core := special_core_color()
	draw_rect(Rect2(0, 1, 1, 1), arm)
	draw_rect(Rect2(1, 0, 1, 1), arm)
	draw_rect(Rect2(1, 2, 1, 1), arm)
	draw_rect(Rect2(2, 1, 1, 1), arm)
	draw_rect(Rect2(1, 1, 1, 1), core)
	if homing_ring_active():
		_draw_homing_ring()

## FUN_004046e0 reads the bird counter (10 per 72 Hz tick, 720 per second).
func homing_counter() -> int:
	return int(age * HOMING_COUNTER_PER_SECOND)

func homing_ring_active() -> bool:
	return kind == Kind.HOMING and homing_counter() > HOMING_RING_LOCK_COUNTER

## Radius pulse: ((counter >> 3) & 0x1F) + 1, so 1..32 px and a full sweep
## every 256 counter units (~25 frames).
func homing_ring_radius() -> int:
	return ((homing_counter() >> 3) & 0x1f) + 1

## The binary plots one pixel per sample at
## (int(radius * sin(a) + 1), int(radius * cos(a) + 1)), a from 0 to 6283
## milliradians in steps of int(1000 / radius).
func _draw_homing_ring() -> void:
	var radius := homing_ring_radius()
	var step := int(1000.0 / float(radius))
	var color := ParticlePool.grey_entry(0xdf + (radius >> 1))
	var angle := 0
	while angle < HOMING_RING_POINTS:
		var radians := float(angle) * 0.001
		var offset := Vector2(
			float(int(float(radius) * sin(radians) + 1.0)),
			float(int(float(radius) * cos(radians) + 1.0))
		)
		draw_rect(Rect2(offset, Vector2.ONE), color)
		angle += step

## FUN_004046e0: `bed8 == 2` is the "yellow arms, red core" case; all other
## levels invert the pair.
func special_arm_color() -> Color:
	return SPECIAL_ARM_COLOR if _owner_special_level() == 2 \
			else SPECIAL_CORE_COLOR

func special_core_color() -> Color:
	return SPECIAL_CORE_COLOR if _owner_special_level() == 2 \
			else SPECIAL_ARM_COLOR

func _ships() -> Array:
	var grp := ships_group
	if grp.is_empty():
		# Spawned by a ship or MatchNetwork: ships_group is set. Otherwise walk
		# up from the owning world root to the arena.
		var node: Node = get_parent()
		while node != null:
			if node is ArenaController:
				grp = (node as ArenaController).ship_group
				break
			node = node.get_parent()
		if grp.is_empty():
			var a := arena_view()
			if a != null:
				grp = a.ship_group
			else:
				grp = "ships"
	return get_tree().get_nodes_in_group(grp)

func _owner_special_level() -> int:
	for node in _ships():
		var ship := node as ShipController
		if ship != null and ship.player_id == shooter_player_id:
			return ship.state.selected_special
	return 0

func setup(
		origin: Vector2,
		initial_vel: Vector2,
		p_id: int,
		dmg: int = 1200,
		map: LevelMapService = null,
		p_kind: int = Kind.NORMAL,
		p_arena: Node = null
	) -> void:
	global_position = origin
	last_old_position = origin
	velocity = initial_vel
	shooter_player_id = p_id
	damage = dmg
	level_map = map
	kind = p_kind
	arena = p_arena
	age = 0.0
	match kind:
		Kind.FRAGMENT:
			# The bomb flies for 43 original ticks (FUN_00405010 timer 0xff,
			# -6 per tick = 43/72 s) before FUN_00409360 bursts it.
			lifetime = FRAGMENT_DELAY + 1.0
		Kind.HOMING:
			lifetime = 8.0
		Kind.SHOCKWAVE:
			lifetime = 0.7
		_:
			# No timer: bullets and shards live until they hit something or
			# leave the map, exactly like the 5-float bullet array.
			lifetime = INF

## Guest replica: one host snapshot for this projectile.
func apply_replica_snapshot(pos: Vector2, vel: Vector2, p_age: float, now_ms: float) -> void:
	_snap_pos = pos
	_snap_vel = vel
	_snap_age = p_age
	_snap_ms = now_ms
	_has_snapshot = true
	_update_replica(now_ms)

func _update_replica(now_ms: float) -> void:
	if not _has_snapshot:
		return
	var elapsed := clampf((now_ms - _snap_ms) / 1000.0, 0.0, EXTRAPOLATION_CAP)
	age = _snap_age + elapsed
	velocity = _snap_vel
	if kind == Kind.NORMAL:
		velocity.y += GRAVITY * elapsed
	global_position = _snap_pos + _snap_vel * elapsed + Vector2(
		0.0, 0.5 * GRAVITY * elapsed * elapsed if kind == Kind.NORMAL else 0.0)
	if kind != Kind.NORMAL:
		queue_redraw()

func _physics_process(delta: float) -> void:
	if replica:
		_update_replica(Time.get_ticks_msec())
		return
	# FUN_00405010/FUN_00405ab0 save old_x/old_y at the top of the frame, before
	# the lifetime/timer branches can emit anything.
	last_old_position = global_position
	age += delta
	lifetime -= delta
	if kind != Kind.NORMAL:
		# The plus colours follow the owner's live special selection (bed8).
		queue_redraw()
	if lifetime <= 0.0:
		_finish()
		return

	match kind:
		Kind.FRAGMENT:
			if _move(delta):
				return
			if age + 1e-6 >= FRAGMENT_DELAY:
				_detonate_frag()
				queue_free()
		Kind.SHOCKWAVE:
			if _move(delta):
				return
			if age + 1e-6 >= SHOCKWAVE_DELAY:
				_burst_shockwave(velocity * SHOCKWAVE_INHERITED_VELOCITY)
				queue_free()
		Kind.HOMING:
			_steer_homing(delta)
			_move(delta)
		_:
			velocity.y += GRAVITY * delta
			_move(delta)

## Moves in small substeps so fast projectiles cannot tunnel through terrain.
## Returns true when the projectile was consumed (hit, detonation or off-map).
##
## Ships are tested once per frame, at the final position, exactly like
## FUN_00405ab0/FUN_00405010 read the map byte after moving: a bullet fired
## from the muzzle of Gun 2 (7 px ahead, inside the ship's own silhouette)
## must not blow up on its first frame.
func _move(delta: float) -> bool:
	last_old_position = global_position
	var travel := velocity * delta
	var substeps := maxi(1, ceili(travel.length() / SUBSTEP_PIXELS))
	var step_vec := travel / float(substeps)
	for _i in range(substeps):
		global_position += step_vec
		if _left_map():
			# "Runaway Bullet": outside the map the original parks the record
			# off-screen and frees it.
			queue_free()
			return true
		if level_map == null:
			continue

		var cell := Vector2i(floori(global_position.x), floori(global_position.y))
		var code := level_map.code_at(cell.x, cell.y)

		if code == LevelMapService.CODE_WATER:
			if kind != Kind.NORMAL and not _in_water:
				# FUN_00405010 type 9/21 (0x4057a6): droplet at old_x/old_y.
				EventBus.splash_requested.emit(last_old_position, 1)
			_in_water = true
		else:
			_in_water = false

		if kind == Kind.NORMAL and LevelMapService.is_reactive_code(code):
			# FUN_00405ab0: every bullet on 0x84 material dies and emits 30
			# dust puffs (0x405bb7: old_x/old_y); the 51st one also detonates
			# the material.
			_spawn_hit_spark(global_position)
			EventBus.dust_puffs_requested.emit(last_old_position, 30)
			if level_map.register_reactive_hit(global_position):
				EventBus.play_sfx_requested.emit("shipExp", last_old_position)
				EventBus.explosion_occurred.emit(last_old_position, 48.0)
				EventBus.shrapnel_requested.emit(
					last_old_position, 350, Vector2.ZERO
				)
				# FUN_004095c0(x, y, 0, 0, 2): 100 death-burst shapes.
				EventBus.shape_burst_requested.emit(
					last_old_position, Vector2.ZERO, 2
				)
			queue_free()
			return true

		# FUN_00405ab0/FUN_00405010: every code >= 0x80 below 0xf0 is terrain
		# (0x84 reactive was handled above); 0xf0/0xf1 are ship markers.
		if code >= LevelMapService.CODE_SOLID \
				and code < LevelMapService.CODE_SHIP_MARKER_1:
			if kind == Kind.SHOCKWAVE:
				# FUN_00405010 special 3: any cell >= 0x80 (wall or ship
				# marker) calls FUN_004096f0 with a zero base velocity.
				_burst_shockwave(Vector2.ZERO)
				queue_free()
			elif kind == Kind.HOMING:
				# FUN_00405010 special 2: any cell >= 0x80 (wall or ship
				# marker) ends the missile with the same impact effects.
				_impact_homing()
			elif kind == Kind.FRAGMENT:
				# The frag bomb only bursts from its timer: a bird that reaches
				# a wall first dies with the S3_2 sound and 50 puffs
				# (FUN_00405010 branch for any code >= 0x80).
				_impact_frag(null)
			else:
				# FUN_00405ab0 terrain branch (0x405d2f-0x405e51): the bullet
				# always dies; 50 dust puffs and a hit sound only when the
				# impact lies inside a player view rect, otherwise silent.
				_terrain_hit()
				queue_free()
			return true

	# Ship markers are part of the same map byte: the shot also hits the ship
	# that fired it (the original only skips the WAR hit point in that case).
	var ship := _find_ship_hit(global_position)
	if ship == null:
		return false
	if kind == Kind.FRAGMENT:
		# FUN_00405010: a bird that reaches a ship marker dies on it instead of
		# bursting (shield formula + 2/3 velocity push).
		_impact_frag(ship)
		return true
	if kind == Kind.HOMING:
		# The homing missile never damages a ship directly: its impact
		# releases the bullet spray plus the puff cloud.
		_impact_homing()
		return true
	if kind == Kind.SHOCKWAVE:
		# A ship marker (0xf0/0xf1) is still a cell >= 0x80, so the shockwave
		# bursts on it with a zero base velocity and leaves the hull intact:
		# the ship only moves if the puffs land on its silhouette.
		_burst_shockwave(Vector2.ZERO)
		queue_free()
		return true
	if kind == Kind.NORMAL:
		# The marker branch of FUN_00405ab0 plays shipHit1 before touching the
		# target, so every bullet that lands on a ship is heard, including one
		# that hits the ship that fired it.
		EventBus.play_sfx_requested.emit("shipHit1", global_position)
		# 0x405cde: FUN_00408f10(old_x, old_y, 0x96, 0x14, 0) — 150 dust puffs
		# in the bird pool on every bullet that lands on a ship.
		EventBus.dust_puffs_requested.emit(last_old_position, 150)
		ship.apply_damage(damage, velocity * 0.1, shooter_player_id)
		# FUN_00405010/FUN_00405ab0: five droplets when a hit lands on a water
		# cell (cell read at the new position, 0x405ce5-0x405d1c; droplets at
		# the old position).
		_splash_if_over_water(5)
		_spawn_hit_spark(global_position)
		queue_free()
		return true
	return false

## FUN_00405ab0 terrain branch (0x405d2f-0x405e51) for ordinary bullets.
## The view-rect test is on the new position, the dust on old_x/old_y. With
## rand(0x7f) <= 0x75 (0x405da9) the original plays shipHit2 with volume
## 0x49 + rand(0xf); otherwise FUN_0040b580(2) picks ric1/ric2/ric3 at volume
## 0x52. The port's EventBus carries no volume.
func _terrain_hit() -> void:
	var view := arena_view()
	if view == null or not view.view_rect_hit(global_position):
		return
	if (randi() & 0x7f) <= TERRAIN_SHIPT_HIT_THRESHOLD:
		EventBus.play_sfx_requested.emit("shipHit2", last_old_position)
	else:
		EventBus.play_sfx_requested.emit(
			TERRAIN_RIC_SOUNDS[randi_range(0, 2)], last_old_position
		)
	EventBus.dust_puffs_requested.emit(last_old_position, TERRAIN_HIT_DUST)

func arena_view() -> ArenaController:
	if arena != null and is_instance_valid(arena):
		return arena as ArenaController
	return get_tree().get_first_node_in_group("arena") as ArenaController

func _left_map() -> bool:
	if level_map == null:
		return false
	var p := global_position
	return p.x < 0.0 or p.y < 0.0 \
			or p.x > float(level_map.width) or p.y > float(level_map.height)

func _finish() -> void:
	if kind == Kind.FRAGMENT:
		_detonate_frag()
	elif kind == Kind.SHOCKWAVE:
		_burst_shockwave(velocity * SHOCKWAVE_INHERITED_VELOCITY)
	queue_free()

## FUN_00405010 homing (0x4051ff-0x4053a4). Once the counter passes 511 the
## missile picks the nearest ship measured from its own position and stores a
## per-axis velocity of +/- 1.3 px per original dt unit in the direction of
## that ship. Both axes are overwritten, so the velocity it was fired with is
## discarded while it homes. The shooter is a candidate too: there is no
## "enemy" filter, only the distance.
func _steer_homing(_delta: float) -> void:
	if age < HOMING_DELAY:
		return
	var target := _nearest_ship()
	if target == null:
		return
	if not _lock_beeped:
		# 0x40522d: the original starts the S2_2 lock tone here and stops it
		# (0x411e20) on impact; the port plays it once.
		_lock_beeped = true
		EventBus.play_sfx_requested.emit("S2_2", global_position)
	var offset := target.global_position - global_position
	velocity = Vector2(signf(offset.x), signf(offset.y)) * HOMING_SPEED

## Nearest ship by distance, exactly like the decoded loop: a ship whose
## respawn/block timer is still running counts as 99999 (0x42068c) but is
## still chosen when it is the only one (a single-player game always targets
## ship 0, the player).
func _nearest_ship() -> ShipController:
	var nearest: ShipController = null
	var best := INF
	for node in _ships():
		var ship := node as ShipController
		if ship == null:
			continue
		var dist := 99999.0
		if ship.state.is_alive:
			dist = global_position.distance_to(ship.global_position)
		if dist < best:
			best = dist
			nearest = ship
	return nearest

## FUN_00405010 special 2 on a cell >= 0x80. No direct shield damage: if the
## bird counter is above 400 it spawns 100 real bullets (FUN_00408f10 type 8)
## with the S2_3 sound, then always plays S3_2 and spawns 50 type-0x10 puffs.
## The bullets and the puffs use old_x/old_y (0x40583a-0x405878).
func _impact_homing() -> void:
	if age + 1e-6 >= HOMING_BULLET_TIME:
		EventBus.play_sfx_requested.emit("S2_3", last_old_position)
		_spawn_homing_bullets()
	EventBus.play_sfx_requested.emit("S3_2", last_old_position)
	EventBus.hit_puffs_requested.emit(
		last_old_position, FRAG_HIT_PUFFS, shooter_player_id
	)
	queue_free()

## FUN_00408f10 with type 8 writes into the ordinary bullet array, so the
## spray hurts like any other bullet (1200 shield points). Like every type,
## the emitter first runs the spot search (0x409220-0x409270): the exact cell,
## then up to 14 retries on the diagonal neighbours, rejecting only 0x80; if
## all 15 checks fail nothing is emitted. The spot is resolved once for the
## whole spray; each bullet's velocity is the FUN_00408f10 jitter alone
## (+/-(rand(255)-rand(255)) / 64 units/tick per axis, 0x4206d8), with no
## inheritance of the missile velocity.
func _spawn_homing_bullets() -> void:
	var spot: Variant = ParticlePool.spot_search(level_map, last_old_position)
	if spot == null:
		return
	var origin: Vector2 = spot
	var scene: PackedScene = load("res://src/combat/views/projectile.tscn")
	for _i in range(HOMING_BULLETS):
		var bullet_velocity := Vector2(
			float(randi() % 256 - randi() % 256),
			float(randi() % 256 - randi() % 256)
		) * HOMING_BULLET_JITTER * UNIT_TO_PX_PER_SECOND
		var bullet := scene.instantiate() as ProjectileController
		bullet.ships_group = ships_group
		get_parent().add_child(bullet)
		bullet.setup(
			origin, bullet_velocity, shooter_player_id, BULLET_DAMAGE,
			level_map, Kind.NORMAL
		)

## FUN_00405010: any map code >= 0x80 stops the fragmentation bird before its
## timer. The original plays S3_2 and spawns 50 type-0x10 puffs; on a ship
## marker (0xf0/0xf1) it also overwrites the shield with
## int(0.85 * shield) - 5000 and adds 2/3 of the bird velocity.
func _impact_frag(ship: ShipController) -> void:
	EventBus.play_sfx_requested.emit("S3_2", last_old_position)
	EventBus.hit_puffs_requested.emit(
		last_old_position, FRAG_HIT_PUFFS, shooter_player_id
	)
	if ship != null:
		ship.apply_fragment_impact(
			velocity * FRAG_HIT_VELOCITY_FRACTION, shooter_player_id
		)
	queue_free()

## FUN_00409360: the fragmentation bomb does not deal radial damage. On the
## first update it bursts into 250 real bullets, plus the 250-puff cloud from
## the particle pool. Everything is skipped when the bomb sits inside a solid
## cell (the original returns when the map byte is 0x80).
func _detonate_frag() -> void:
	# FUN_00409360 is called with old_x/old_y (0x4053c1-0x4053e7): its solid
	# check, the sound and the 250 shards all use the pre-move position.
	EventBus.explosion_occurred.emit(last_old_position, FRAGMENT_RADIUS)
	var cell := Vector2i(floori(last_old_position.x), floori(last_old_position.y))
	if level_map != null and level_map.code_at(cell.x, cell.y) == LevelMapService.CODE_SOLID:
		return
	EventBus.frag_burst_requested.emit(last_old_position, velocity * FRAG_INHERITED_VELOCITY)
	_spawn_frag_shards()

func _spawn_frag_shards() -> void:
	var scene: PackedScene = load("res://src/combat/views/projectile.tscn")
	var base := velocity * FRAG_INHERITED_VELOCITY
	# 150 random shards: rand(2047) * 0.17857143 rad, (rand(255) + 2048) *
	# 0.02 * pi/180 units/tick, i.e. 51..58 px/s.
	for _i in range(FRAG_RANDOM_SHARDS):
		var angle := float(randi() % 2048) * 0.17857143
		var speed := float(randi() % 256 + 2048) * 0.02 * PI / 180.0 \
				* UNIT_TO_PX_PER_SECOND
		_add_shard(scene, base + Vector2(sin(angle), cos(angle)) * speed)
	# 100 ring shards: direction i * 3.6 degrees, speed pi units/tick.
	for i in range(FRAG_RING_SHARDS):
		var angle := float(i) * FRAG_RING_STEP_RADIANS
		var speed := PI * UNIT_TO_PX_PER_SECOND
		_add_shard(scene, base + Vector2(sin(angle), cos(angle)) * speed)

func _add_shard(scene: PackedScene, shard_velocity: Vector2) -> void:
	var shard := scene.instantiate() as ProjectileController
	shard.ships_group = ships_group
	get_parent().add_child(shard)
	shard.setup(
		last_old_position, shard_velocity, shooter_player_id, damage, level_map,
		Kind.NORMAL
	)

## FUN_004096f0: the shockwave has no radial damage and no shards. It plays
## S3_2 and spawns 350 puffs into the exhaust pool (0x430508) with type 0xff,
## a random direction (rand(0x7ff) * 0.17857143 rad) and a random speed of
## (rand(0x1ff) + 3072) * 0.1 * pi/180 units/tick (386..450 px/s), plus the
## base velocity the caller passes. Field5/field6 stay zero, so the puffs also
## push ships with the usual velocity/30 rule: all of the shockwave's effect on
## a ship comes from those puffs, never from a damage radius.
## The function returns immediately, without a sound and without a single
## puff, when the burst point sits exactly on a solid cell (0x80).
func _burst_shockwave(base_velocity: Vector2) -> void:
	# FUN_004096f0 receives old_x/old_y (0x4051cd timer, 0x4057e6 impact) and
	# reads the map cell and spawns the puffs there.
	if level_map != null:
		var cell := Vector2i(floori(last_old_position.x), floori(last_old_position.y))
		if level_map.code_at(cell.x, cell.y) == LevelMapService.CODE_SOLID:
			return
	EventBus.play_sfx_requested.emit("S3_2", last_old_position)
	EventBus.shrapnel_requested.emit(
		last_old_position, SHOCKWAVE_PUFFS, base_velocity
	)

## Any alive ship whose opaque mask covers the bullet cell, the shooter
## included: FUN_00405ab0 applies the damage to whoever owns the marker it hit
## and only skips the WAR hit point when the marker is the shooter's own.
func _find_ship_hit(at_position: Vector2) -> ShipController:
	for node in _ships():
		var ship := node as ShipController
		if ship == null:
			continue
		if not ship.state.is_alive:
			continue
		if at_position.distance_squared_to(ship.global_position) > 400.0:
			continue
		var bullet_cell := Vector2i(floori(at_position.x), floori(at_position.y))
		for offset in ship.view.get_collision_offsets():
			var cell := Vector2i(
				floori(ship.global_position.x + offset.x),
				floori(ship.global_position.y + offset.y)
			)
			if cell == bullet_cell:
				return ship
	return null

func _splash_if_over_water(count: int) -> void:
	if level_map == null:
		return
	var cell := Vector2i(floori(global_position.x), floori(global_position.y))
	if level_map.code_at(cell.x, cell.y) == LevelMapService.CODE_WATER:
		# 0x405d11: FUN_00409820(old_x, old_y, 5, 0x13).
		EventBus.splash_requested.emit(last_old_position, count)

func _spawn_hit_spark(pos: Vector2) -> void:
	var spark = Node2D.new()
	spark.global_position = pos
	get_parent().add_child(spark)
	var tween = spark.create_tween()
	tween.tween_callback(spark.queue_free).set_delay(0.1)
