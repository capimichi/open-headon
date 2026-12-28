class_name MatchRulesService
extends RefCounted

## Match rules recovered from the original binary (states 4-5 in main.gd).
##
## GET: a star appears in a free 48x48 area; collecting it gives 100 points and
## spawns another. The timer starts at 65535 and loses 9.1 * dt per logic frame
## (dt = 1.2 at 60 fps), i.e. 10.92 units per 60 Hz tick. Displayed seconds are
## floor(timer / 655); the match ends when the timer reaches zero.
##
## WAR (2 players only): each gun hit on the opponent gives 1 point, each kill
## gives 250 points to the opponent and costs one life. A match ends after the
## player with no lives has finished the respawn delay. When two players are
## active, the leading player takes 1.15x damage (catch-up balance).

enum Mode { GET = 0, WAR = 1 }

const TIMER_START: float = 65535.0
const TIMER_DECAY_PER_TICK: float = 9.1 * 1.2 # 10.92 at 60 Hz
const TIMER_UNITS_PER_SECOND: float = 655.0
const REFERENCE_TICKS_PER_SECOND: float = 60.0

const STAR_BOX: int = 48
const STAR_PICKUP_RADIUS: float = 20.0
const STAR_ANIM_RATE: float = 0.9375 # per logic dt unit
const STAR_ANIM_PERIOD: float = 45.0
const STAR_FRAME_COUNT: int = 8
const STAR_FRAME_DURATION: float = STAR_ANIM_PERIOD / float(STAR_FRAME_COUNT)

const GET_STAR_POINTS: int = 100
const WAR_HIT_POINTS: int = 1
const WAR_KILL_POINTS: int = 250
## The binary stores the multiplier as a 32-bit float (0x4013e3: 0x3f933333 =
## 1.1499999761581421), multiplies in float and truncates with __ftol. With the
## exact f32 value 1200 becomes 1379, 1000 becomes 1149, 2000 becomes 2299.
const LEADER_DAMAGE_MULTIPLIER: float = 1.1499999761581421

var mode: int = Mode.GET
var player_count: int = 1
var timer: float = TIMER_START
var match_over: bool = false

var star_active: bool = false
var star_position: Vector2 = Vector2.ZERO
var star_anim_time: float = 0.0

var _tick_sound_pending: bool = false

func _init(p_mode: int = Mode.GET, p_player_count: int = 1) -> void:
	mode = p_mode
	player_count = clampi(p_player_count, 1, 2)
	if player_count == 1:
		mode = Mode.GET

func is_get() -> bool:
	return mode == Mode.GET

func is_war() -> bool:
	return mode == Mode.WAR and player_count == 2

## Displayed seconds in the HUD: floor(timer / 655), as wsprintf("%d") does.
func displayed_seconds() -> int:
	return int(floor(timer / TIMER_UNITS_PER_SECOND))

## Advances the GET timer by one physics step. Returns true when time expired.
## The original runs the countdown on every GET frame; the star is only the
## scoring objective, not a precondition for the clock.
func tick(step: float) -> bool:
	if match_over or not is_get():
		return false

	var scale := step * REFERENCE_TICKS_PER_SECOND
	var rounded_before := int(round(timer / TIMER_UNITS_PER_SECOND))
	timer = maxf(0.0, timer - TIMER_DECAY_PER_TICK * scale)
	var rounded_after := int(round(timer / TIMER_UNITS_PER_SECOND))
	if rounded_before < 12 and rounded_after != rounded_before:
		_tick_sound_pending = true
	if timer <= 0.0:
		match_over = true
		return true
	return false

func consume_tick_sound() -> bool:
	var pending := _tick_sound_pending
	_tick_sound_pending = false
	return pending

## Catch-up balance from FUN_00401000: with two players the leader receives
## 1.15x damage, the trailing player 1.0. The multiplier is indexed by target.
func damage_multiplier(target_score: int, opponent_score: int) -> float:
	if player_count != 2:
		return 1.0
	if target_score > opponent_score:
		return LEADER_DAMAGE_MULTIPLIER
	return 1.0

func advance_star_animation(step: float) -> void:
	var scale := step * REFERENCE_TICKS_PER_SECOND
	star_anim_time = fmod(star_anim_time + STAR_ANIM_RATE * 1.2 * scale, STAR_ANIM_PERIOD)

func star_frame() -> int:
	return clampi(int(star_anim_time / STAR_FRAME_DURATION), 0, STAR_FRAME_COUNT - 1)
