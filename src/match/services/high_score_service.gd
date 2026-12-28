class_name HighScoreService
extends RefCounted

## In-memory high score tables for the Phase 2 game-over flow.
##
## The defaults are the ten GET and ten WAR entries decoded from the original
## `head-on.cfg` (scores 800..1300 GET, 1186..1290 WAR). Persistence and the
## original XOR-obfuscated config format belong to Phase 5; this service keeps
## the session tables alive so the flow can be exercised.

const TABLE_SIZE: int = 10

static var get_table: Array = [
	{"score": 1300, "name": "5"},
	{"score": 1200, "name": "d"},
	{"score": 1100, "name": "5"},
	{"score": 1000, "name": "aa"},
	{"score": 900, "name": "8"},
	{"score": 900, "name": "w5585"},
	{"score": 900, "name": "8"},
	{"score": 900, "name": "5"},
	{"score": 900, "name": "5"},
	{"score": 800, "name": "8"}
]

static var war_table: Array = [
	{"score": 1290, "name": "5"},
	{"score": 1251, "name": "5"},
	{"score": 1227, "name": "5"},
	{"score": 1217, "name": "5"},
	{"score": 1209, "name": "aa"},
	{"score": 1203, "name": "5"},
	{"score": 1201, "name": "5"},
	{"score": 1192, "name": "5"},
	{"score": 1189, "name": "w"},
	{"score": 1186, "name": "aa"}
]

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
	return rank
