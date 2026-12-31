class_name OriginalBezelHudController
extends Control

## HUD drawn inside the bezel cut-outs. The bars are the original slot gradients
## in the frame art; we only cover their depleted portion and draw the values.

const BAR_WIDTH: float = 82.0
const BAR_HEIGHT: float = 3.0
const EMPTY_COLOR: Color = Color(0.0, 56.0 / 255.0, 47.0 / 255.0, 1.0)

## [x, y] of the four slots: shield, fuel, gun, special.
const METER_SLOTS := {
	"single": {
		1: [Vector2(20, 465), Vector2(124, 465), Vector2(228, 465), Vector2(332, 465)]
	},
	"vertical": {
		# The vertical frame prints Shield/Gun on the top row and Fuel/Special
		# on the bottom row, unlike single/horizontal which read left to right.
		1: [Vector2(18, 446), Vector2(18, 463), Vector2(119, 446), Vector2(119, 463)],
		2: [Vector2(333, 446), Vector2(333, 463), Vector2(434, 446), Vector2(434, 463)]
	},
	"horizontal": {
		1: [Vector2(20, 234), Vector2(124, 234), Vector2(228, 234), Vector2(332, 234)],
		2: [Vector2(20, 472), Vector2(124, 472), Vector2(228, 472), Vector2(332, 472)]
	}
}

## [lives, score] value positions, to the right of the printed labels.
const LABEL_SLOTS := {
	"single": {
		1: [Vector2(470, 451), Vector2(572, 451)]
	},
	"vertical": {
		1: [Vector2(246, 434), Vector2(248, 452)],
		2: [Vector2(562, 434), Vector2(564, 452)]
	},
	"horizontal": {
		1: [Vector2(470, 220), Vector2(572, 220)],
		2: [Vector2(470, 458), Vector2(572, 458)]
	}
}

## Timer text positions inside each bezel view (original: 20,20 / +half width).
const TIMER_SLOTS := {
	"single": {1: Vector2(20, 20)},
	"vertical": {1: Vector2(20, 20), 2: Vector2(340, 20)},
	"horizontal": {1: Vector2(20, 20), 2: Vector2(20, 260)}
}

var _layout: String = "single"
var _player_count: int = 1
var _mode: int = MatchRulesService.Mode.GET
var _covers: Dictionary = {}
var _lives_labels: Dictionary = {}
var _score_labels: Dictionary = {}
var _timer_labels: Dictionary = {}
var _lives: Dictionary = {1: 4, 2: 4}
var _scores: Dictionary = {1: 0, 2: 0}
## Online matches: the single-view bezel shows only the local ship, whatever
## its player id (host = 1, guest = 2). Maps a ship player_id to its HUD slot.
var _slot_for_player: Dictionary = {1: 1, 2: 2}

func _ready() -> void:
	EventBus.ship_shield_changed.connect(_on_shield_changed)
	EventBus.ship_fuel_changed.connect(_on_fuel_changed)
	EventBus.ship_ammo_changed.connect(_on_ammo_changed)
	EventBus.score_updated.connect(_on_score_updated)
	EventBus.ship_destroyed.connect(_on_ship_destroyed)
	EventBus.timer_updated.connect(_on_timer_updated)

func configure(layout_name: String, player_count: int, mode: int = MatchRulesService.Mode.GET,
		local_player_id: int = 0) -> void:
	_layout = layout_name if METER_SLOTS.has(layout_name) else "single"
	_player_count = clampi(player_count, 1, 2)
	_mode = mode
	_slot_for_player = {1: 1, 2: 2}
	if local_player_id > 0 and _layout == "single":
		# Online: the single bezel slot shows the local ship.
		_slot_for_player = {local_player_id: 1}
		_player_count = 1
	_covers.clear()
	_lives_labels.clear()
	_score_labels.clear()
	_timer_labels.clear()
	_lives = {1: 4, 2: 4}
	_scores = {1: 0, 2: 0}

	for child in get_children():
		remove_child(child)
		child.queue_free()

	for p_id in range(1, _player_count + 1):
		var slots: Array = METER_SLOTS[_layout][p_id]
		var names := ["shield", "fuel", "gun", "special"]
		for i in range(slots.size()):
			var cover := ColorRect.new()
			cover.name = "P%d_%sCover" % [p_id, names[i].capitalize()]
			cover.color = EMPTY_COLOR
			cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cover.position = slots[i]
			cover.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
			add_child(cover)
			_covers["%d_%d" % [p_id, i]] = cover
			_set_cover(cover, slots[i].x, 1.0)

		var label_slots: Array = LABEL_SLOTS[_layout][p_id]

		var lives_label := Label.new()
		lives_label.name = "P%d_LivesLabel" % p_id
		lives_label.position = label_slots[0]
		lives_label.size = Vector2(40, 12)
		lives_label.add_theme_font_size_override("font_size", 9)
		lives_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
		lives_label.text = _lives_text(p_id)
		add_child(lives_label)
		_lives_labels[p_id] = lives_label

		var score_label := Label.new()
		score_label.name = "P%d_ScoreLabel" % p_id
		score_label.position = label_slots[1]
		score_label.size = Vector2(52, 12)
		score_label.add_theme_font_size_override("font_size", 9)
		score_label.add_theme_color_override("font_color", Color.WHITE)
		score_label.text = str(_scores[p_id])
		add_child(score_label)
		_score_labels[p_id] = score_label

		var timer_label := Label.new()
		timer_label.name = "P%d_TimerLabel" % p_id
		timer_label.position = TIMER_SLOTS[_layout][p_id]
		timer_label.size = Vector2(60, 18)
		timer_label.add_theme_font_size_override("font_size", 14)
		timer_label.add_theme_color_override("font_color", Color.WHITE)
		timer_label.text = "100"
		timer_label.visible = false
		add_child(timer_label)
		_timer_labels[p_id] = timer_label

func _slot(p_id: int) -> int:
	return int(_slot_for_player.get(p_id, 0))

func _on_shield_changed(p_id: int, current: int, max_val: int) -> void:
	_set_meter(_slot(p_id), 0, current, max_val)

func _on_fuel_changed(p_id: int, current: int, max_val: int) -> void:
	_set_meter(_slot(p_id), 1, current, max_val)

func _on_ammo_changed(p_id: int, weapon_slot: int, current: int) -> void:
	if weapon_slot == 1:
		_set_meter(_slot(p_id), 2, current, ShipState.MAX_RESOURCE_VALUE)
	elif weapon_slot == 2:
		_set_meter(_slot(p_id), 3, current, ShipState.MAX_RESOURCE_VALUE)

func _on_score_updated(p_id: int, new_score: int) -> void:
	var slot := _slot(p_id)
	if slot == 0:
		return
	_scores[slot] = new_score
	var label := _score_labels.get(slot) as Label
	if label:
		var text := str(new_score)
		if label.text != text:
			label.text = text

func _on_ship_destroyed(victim_id: int, _killer_id: int) -> void:
	var slot := _slot(victim_id)
	if _mode != MatchRulesService.Mode.WAR or slot == 0 or not _lives.has(slot):
		return
	_lives[slot] = maxi(0, int(_lives[slot]) - 1)
	var label := _lives_labels.get(slot) as Label
	if label:
		label.text = _lives_text(slot)

## Guest (online replica): all values come from the host snapshot every tick.
func apply_snapshot_values(player_id: int, shield: int, fuel: int, gun: int,
		special: int, lives: int, score: int) -> void:
	var slot := _slot(player_id)
	if slot == 0:
		return
	_set_meter(slot, 0, shield, ShipState.MAX_RESOURCE_VALUE)
	_set_meter(slot, 1, fuel, ShipState.MAX_RESOURCE_VALUE)
	_set_meter(slot, 2, gun, ShipState.MAX_RESOURCE_VALUE)
	_set_meter(slot, 3, special, ShipState.MAX_RESOURCE_VALUE)
	if _lives.get(slot, -1) != lives:
		_lives[slot] = lives
		var lives_label := _lives_labels.get(slot) as Label
		if lives_label:
			lives_label.text = _lives_text(slot)
	if _scores.get(slot, -1) != score:
		_scores[slot] = score
		var score_label := _score_labels.get(slot) as Label
		if score_label:
			score_label.text = str(score)

func _on_timer_updated(seconds: int, visible: bool) -> void:
	for p_id in _timer_labels:
		var label := _timer_labels[p_id] as Label
		if label:
			label.text = str(seconds)
			label.visible = visible

## WAR shows lives as repeated '^' (0x5e in the original); GET shows '--'.
func _lives_text(p_id: int) -> String:
	if _mode != MatchRulesService.Mode.WAR:
		return "--"
	var count := maxi(0, int(_lives.get(p_id, 0)))
	return "^".repeat(count)

func _set_meter(p_id: int, slot: int, current: int, max_val: int) -> void:
	if max_val <= 0:
		return
	var pct := clampf(float(current) / float(max_val), 0.0, 1.0)
	var cover := _covers.get("%d_%d" % [p_id, slot]) as ColorRect
	if cover == null:
		return
	var slots: Array = METER_SLOTS.get(_layout, {}).get(p_id, [])
	if slot >= slots.size():
		return
	_set_cover(cover, slots[slot].x, pct)

## Covers the depleted part of a slot, from the fill level to the right edge.
func _set_cover(cover: ColorRect, slot_x: float, pct: float) -> void:
	if cover == null:
		return
	var fill_w := BAR_WIDTH * pct
	cover.position.x = slot_x + fill_w
	cover.size.x = BAR_WIDTH - fill_w
