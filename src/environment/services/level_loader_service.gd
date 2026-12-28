class_name LevelLoaderService
extends RefCounted

## Level metadata access. Collision comes from LevelMapService (levelmNN);
## the old simplified polygon dataset is no longer used.

const METADATA_PATH: String = "res://assets/standard/environment/level_metadata.json"

static var _cached_metadata: Dictionary = {}

static func get_level_data(level_id: int) -> Dictionary:
	if _cached_metadata.is_empty():
		var file = FileAccess.open(METADATA_PATH, FileAccess.READ)
		if not file:
			push_error("Cannot open level metadata file: " + METADATA_PATH)
			return {}
		var json_str = file.get_as_text()
		_cached_metadata = JSON.parse_string(json_str)

	var key = str(level_id)
	if _cached_metadata.has(key):
		return _cached_metadata[key]
	return {}

static func get_level_platforms(level_id: int) -> Array:
	var data = get_level_data(level_id)
	if data.has("platforms"):
		return data["platforms"]
	return []

## Loads the original logical collision map (levelmNN) for this level.
static func get_level_map(level_id: int) -> LevelMapService:
	return LevelMapService.load_for_level(level_id)
