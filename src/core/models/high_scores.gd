class_name HighScores
extends JsonModel

## The two ten-entry tables of the original head-on.cfg: GET (called
## "primary" in decode_config.py) and two-player WAR. Defaults are the rows
## decoded from that file.

const TABLE_SIZE := 10

@export var get_table: Array[ScoreEntry] = []
@export var war_table: Array[ScoreEntry] = []

static func defaults() -> HighScores:
	var hs := HighScores.new()
	hs.get_table = [
		ScoreEntry.make(1300, "5"), ScoreEntry.make(1200, "d"),
		ScoreEntry.make(1100, "5"), ScoreEntry.make(1000, "aa"),
		ScoreEntry.make(900, "8"), ScoreEntry.make(900, "w5585"),
		ScoreEntry.make(900, "8"), ScoreEntry.make(900, "5"),
		ScoreEntry.make(900, "5"), ScoreEntry.make(800, "8"),
	]
	hs.war_table = [
		ScoreEntry.make(1290, "5"), ScoreEntry.make(1251, "5"),
		ScoreEntry.make(1227, "5"), ScoreEntry.make(1217, "5"),
		ScoreEntry.make(1209, "aa"), ScoreEntry.make(1203, "5"),
		ScoreEntry.make(1201, "5"), ScoreEntry.make(1192, "5"),
		ScoreEntry.make(1189, "w"), ScoreEntry.make(1186, "aa"),
	]
	return hs

static func from_dict(data: Dictionary, warnings: Array[String] = []) -> HighScores:
	return _deserialize(defaults(), data, warnings) as HighScores

func _json_keys() -> Dictionary:
	return {"get_table": "get", "war_table": "war"}

func _fixed_arrays() -> Dictionary:
	return {"get_table": TABLE_SIZE, "war_table": TABLE_SIZE}
