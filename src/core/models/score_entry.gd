class_name ScoreEntry
extends JsonModel

## One high-score row. Names are limited to 12 characters like the original
## name entry.

const MAX_NAME_LENGTH := 12

@export var score: int = 0
@export var name: String = ""

static func make(value: int, player_name: String) -> ScoreEntry:
	var e := ScoreEntry.new()
	e.score = value
	e.name = player_name
	return e

static func from_dict(data: Dictionary, warnings: Array[String] = []) -> ScoreEntry:
	return _deserialize(ScoreEntry.new(), data, warnings) as ScoreEntry

func _rules() -> Dictionary:
	return {
		"score": func(v): return int(v) >= 0,
		"name": func(v): return String(v).length() <= MAX_NAME_LENGTH,
	}
