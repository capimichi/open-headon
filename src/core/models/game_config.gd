class_name GameConfig
extends JsonModel

## The whole persistent configuration (user://head-on.json). It is a documented
## superset of the original 957-byte head-on.cfg:
##   - players[0..1] = controls (see PlayerControls);
##   - split = the original cfg byte 0xC8 (mislabeled "sound" in
##     decode_config.py: there is no sound flag), 0xFF = vertical in the cfg;
##   - player_count / war_mode = the 1P-2P and MODE choices of the main menu;
##   - dual_head / music_enabled = the cfg flags, forced to false because the
##     port has neither DualHead rendering nor music yet;
##   - player_names = the two 16-byte names ("Player1"/"Player2");
##   - high_scores = GET and WAR tables (the original XOR/PRNG obfuscation is
##     gone, the JSON is plain text).

const VERSION := 1
const SPLIT_VERTICAL := "vertical"
const SPLIT_HORIZONTAL := "horizontal"

@export var version: int = VERSION
@export var players: Array[PlayerControls] = []
@export var split: String = SPLIT_VERTICAL
@export var player_count: int = 2
@export var war_mode: bool = true
## True when the main menu MODE choice is MULTIPLAYER (online WAR 1v1): the
## match starts from the online screens instead of the level select.
@export var multiplayer: bool = false
@export var dual_head: bool = false
@export var music_enabled: bool = false
@export var player_names: Array[String] = ["Player1", "Player2"]
@export var high_scores: HighScores = HighScores.defaults()
## Relay server of online multiplayer matches. ws:// for local/LAN servers,
## wss:// required when the Web client is served from an https page.
@export var online_server: String = DEFAULT_ONLINE_SERVER

const DEFAULT_ONLINE_SERVER := "ws://127.0.0.1:8787"

static func defaults() -> GameConfig:
	var cfg := GameConfig.new()
	cfg.players = [_player1_defaults(), _player2_defaults()]
	cfg.player_names = ["Player1", "Player2"]
	cfg.high_scores = HighScores.defaults()
	return cfg

## Original head-on.cfg schedule with the factory defaults kept as secondary
## keys (what the port shipped before the JSON config): P1 W/A/D, Left Shift
## gun (+ Left Ctrl), S special; P2 arrows, Right Shift gun (+ Num 0),
## Down Arrow special (+ Num 5).
static func _player1_defaults() -> PlayerControls:
	var p := PlayerControls.new()
	p.left = ControlBinding.make([KeySpec.make(KEY_A)])
	p.right = ControlBinding.make([KeySpec.make(KEY_D)])
	p.thrust = ControlBinding.make([KeySpec.make(KEY_W)])
	p.gun = ControlBinding.make([
		KeySpec.make(KEY_SHIFT, KeySpec.LOCATION_LEFT),
		KeySpec.make(KEY_CTRL, KeySpec.LOCATION_LEFT),
	])
	p.special = ControlBinding.make([KeySpec.make(KEY_S)])
	return p

static func _player2_defaults() -> PlayerControls:
	var p := PlayerControls.new()
	p.left = ControlBinding.make([KeySpec.make(KEY_LEFT)])
	p.right = ControlBinding.make([KeySpec.make(KEY_RIGHT)])
	p.thrust = ControlBinding.make([KeySpec.make(KEY_UP)])
	p.gun = ControlBinding.make([
		KeySpec.make(KEY_SHIFT, KeySpec.LOCATION_RIGHT),
		KeySpec.make(KEY_KP_0),
	])
	p.special = ControlBinding.make([
		KeySpec.make(KEY_DOWN),
		KeySpec.make(KEY_KP_5),
	])
	return p

static func from_dict(data: Dictionary, warnings: Array[String] = []) -> GameConfig:
	return _deserialize(defaults(), data, warnings) as GameConfig

## Music and DualHead do not exist in the port yet: a hand-written true is
## forced back to false (and reported), so a stale file cannot start
## single-view matches or pretend to play music.
func _normalize(warnings: Array[String]) -> void:
	if dual_head:
		dual_head = false
		warnings.append("GameConfig.dual_head: not available yet, forced to false")
	if music_enabled:
		music_enabled = false
		warnings.append("GameConfig.music_enabled: not available yet, forced to false")

func _extra_errors() -> Array[String]:
	var errors: Array[String] = []
	if dual_head:
		errors.append("dual_head: not available yet, must be false")
	if music_enabled:
		errors.append("music_enabled: not available yet, must be false")
	return errors

func _rules() -> Dictionary:
	return {
		"version": func(v): return int(v) == VERSION,
		"split": func(v): return v == SPLIT_VERTICAL or v == SPLIT_HORIZONTAL,
		"player_count": func(v): return int(v) == 1 or int(v) == 2,
		"multiplayer": func(v): return typeof(v) == TYPE_BOOL,
		"player_names": _player_names_rule,
		"online_server": _online_server_rule,
	}

func _fixed_arrays() -> Dictionary:
	return {"players": 2, "player_names": 2}

static func _online_server_rule(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING:
		return false
	var s := String(value)
	if s.contains(" ") or s.contains("\t") or s.contains("\n"):
		return false
	if s.begins_with("ws://"):
		return s.length() > "ws://".length()
	if s.begins_with("wss://"):
		return s.length() > "wss://".length()
	return false

func _player_names_rule(value: Variant) -> bool:
	if not (value is Array) or (value as Array).size() != 2:
		return false
	for item in (value as Array):
		if typeof(item) != TYPE_STRING or String(item).length() > 16:
			return false
	return true

func is_vertical_split() -> bool:
	return split == SPLIT_VERTICAL
