class_name HighScoreService
extends RefCounted

## High score tables (ten GET and ten WAR entries). The defaults are the rows
## decoded from the original head-on.cfg and come from HighScores.defaults();
## the session tables are dictionaries {"score": int, "name": String} as the
## game-over and high-score screens use them. Persistence goes through
## ConfigService (user://head-on.json): ConfigService.apply() loads the file
## into these tables and submit() saves them back.

const TABLE_SIZE: int = 10

static var get_table: Array = _table_dicts(HighScores.defaults().get_table)

static var war_table: Array = _table_dicts(HighScores.defaults().war_table)

static func _table_dicts(entries: Array[ScoreEntry]) -> Array:
	var out: Array = []
	for e in entries:
		out.append({"score": e.score, "name": e.name})
	return out

## Replaces the session tables with the persisted ones (ConfigService.apply).
static func load_from(high_scores: HighScores) -> void:
	if high_scores == null:
		return
	get_table = _table_dicts(high_scores.get_table)
	war_table = _table_dicts(high_scores.war_table)

## Snapshot of the session tables as models, for saving.
static func to_models() -> HighScores:
	var hs := HighScores.new()
	for dict in get_table:
		hs.get_table.append(ScoreEntry.make(int(dict.get("score", 0)), str(dict.get("name", ""))))
	for dict in war_table:
		hs.war_table.append(ScoreEntry.make(int(dict.get("score", 0)), str(dict.get("name", ""))))
	return hs

static func table_for(mode: int) -> Array:
	return war_table if mode == MatchRulesService.Mode.WAR else get_table

static func qualifies(mode: int, score: int) -> bool:
	var table := table_for(mode)
	if table.size() < TABLE_SIZE:
		return true
	return score > int(table[table.size() - 1]["score"])

## Inserts the score, trims to ten entries, and returns the 1-based rank
## (0 when the score did not make the table).
static func submit(mode: int, score: int, name: String) -> int:
	if score <= 0:
		return 0
	var table := table_for(mode)
	var clean_name := name.strip_edges()
	if clean_name.is_empty():
		clean_name = "PLAYER"
	if clean_name.length() > 12:
		clean_name = clean_name.substr(0, 12)
	var entry := {"score": score, "name": clean_name}
	table.append(entry)
	table.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["score"]) > int(b["score"])
	)
	while table.size() > TABLE_SIZE:
		table.pop_back()
	var rank := table.find(entry) + 1
	_persist()
	return rank

## Saves the tables through the ConfigService autoload when it is present
## (tests run headless, where ConfigService starts with saving disabled).
static func _persist() -> void:
	var loop := Engine.get_main_loop()
	if not (loop is SceneTree):
		return
	var tree := loop as SceneTree
	var service := tree.root.get_node_or_null("ConfigService")
	if service != null and service.has_method("save_high_scores"):
		service.save_high_scores()
