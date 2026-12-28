class_name LevelMetadataService
extends RefCounted

## Canonical builder and validator for `level_metadata.json`.
##
## Only the display names and the curated initial spawns live here: they cannot
## be derived from the collision map. Dimensions, platform runs and asset paths
## are recomputed from `levelmNN.png`, using the same `find_platforms()` scan as
## the original (`FUN_00411640`) and the runtime.
##
## Validate the committed file (exit code 1 on drift):
##   godot --headless --path . --script res://tools/generate_level_metadata.gd
## Rewrite it after changing a map or the curated table:
##   godot --headless --path . --script res://tools/generate_level_metadata.gd -- --write

const ASSET_DIR: String = "res://assets/standard/environment"

## Initial spawns use the same platform table as respawns: FUN_00411640 stores
## (run centre, row - 8) and both the match start (0x40e807) and every respawn
## place the ship with FUN_004105c0 on those coordinates (see
## docs/decompiled/respawn-and-docking.md).
const SPAWN_OFFSET: int = 8

## The original samples a 24x24 mask around the ship centre.
const SHIP_HALF_EXTENT: int = 12

const LEVELS: Array[Dictionary] = [
	{"id": 0, "name": "Arctic Conflict", "spawns": [
		{"x": 112, "y": 636},
		{"x": 1371, "y": 91},
	]},
	{"id": 1, "name": "Aquatic Adventure", "spawns": [
		{"x": 248, "y": 108},
		{"x": 1426, "y": 407},
	]},
	{"id": 2, "name": "Angst", "spawns": [
		{"x": 259, "y": 201},
		{"x": 544, "y": 513},
	]},
	{"id": 3, "name": "Blue Dream", "spawns": [
		{"x": 129, "y": 143},
		{"x": 710, "y": 1089},
	]},
	{"id": 4, "name": "Enemy Mine", "spawns": [
		{"x": 138, "y": 117},
		{"x": 1143, "y": 117},
	]},
	{"id": 5, "name": "Dismal Sport", "spawns": [
		{"x": 71, "y": 616},
		{"x": 1159, "y": 616},
	]},
	{"id": 6, "name": "New York", "spawns": [
		{"x": 179, "y": 338},
		{"x": 579, "y": 305},
	]},
	{"id": 7, "name": "Bomb Shelter", "spawns": [
		{"x": 134, "y": 762},
		{"x": 1164, "y": 762},
	]},
	{"id": 8, "name": "Free Enterprise", "spawns": [
		{"x": 74, "y": 748},
		{"x": 999, "y": 748},
	]},
	{"id": 9, "name": "Fractal Frenzy", "spawns": [
		{"x": 417, "y": 486},
		{"x": 711, "y": 600},
		{"x": 984, "y": 604},
	]},
]

static func build_all() -> Dictionary:
	var out := {}
	for info in LEVELS:
		var id: int = int(info["id"])
		var map := LevelMapService.load_for_level(id)
		if map == null:
			push_error("LevelMetadataService: cannot load logical map for level %02d" % id)
			continue
		out[str(id)] = build_entry(map, info)
	return out

static func build_entry(map: LevelMapService, info: Dictionary) -> Dictionary:
	var id: int = map.level_id
	return {
		"id": id,
		"name": str(info["name"]),
		"width": map.width,
		"height": map.height,
		"map_texture": "%s/level%02d.png" % [ASSET_DIR, id],
		"thumbnail": "%s/level%02dt.png" % [ASSET_DIR, id],
		"spawns": _copy_spawns(info["spawns"]),
		"platforms": platforms_for(map),
	}

## Platform runs as stored in the metadata: x-sorted, top landing row only,
## width derived from the run bounds.
static func platforms_for(map: LevelMapService) -> Array:
	var out: Array = []
	for plat in map.find_platforms():
		var x_start := int(plat["x_start"])
		var x_end := int(plat["x_end"])
		out.append({
			"x_start": x_start,
			"x_end": x_end,
			"y": int(plat["y"]),
			"height": int(plat["height"]),
			"width": x_end - x_start + 1,
		})
	out.sort_custom(_platform_before)
	return out

static func _platform_before(a: Dictionary, b: Dictionary) -> bool:
	if int(a["x_start"]) != int(b["x_start"]):
		return int(a["x_start"]) < int(b["x_start"])
	return int(a["y"]) < int(b["y"])

static func _copy_spawns(spawns: Array) -> Array:
	var out: Array = []
	for spawn in spawns:
		out.append({"x": int(spawn["x"]), "y": int(spawn["y"])})
	return out

## Two-space indent, no trailing newline: matches the committed file byte for
## byte and keeps the key order of build_entry()/build_all().
static func to_json(metadata: Dictionary) -> String:
	return JSON.stringify(metadata, "  ", false)

## Returns every deviation between `metadata` and the maps/curated table.
static func validate(metadata: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	for info in LEVELS:
		var id: int = int(info["id"])
		var key := str(id)
		if not metadata.has(key):
			errors.append("level %02d: missing from metadata" % id)
			continue
		var map := LevelMapService.load_for_level(id)
		if map == null:
			errors.append("level %02d: cannot load logical map" % id)
			continue

		var entry: Variant = metadata[key]
		if not entry is Dictionary:
			errors.append("level %02d: entry is not an object" % id)
			continue
		var expected := build_entry(map, info)
		_compare(errors, "level %02d" % id, entry, expected)

		for field in ["map_texture", "thumbnail"]:
			var path := str(entry.get(field, ""))
			if not ResourceLoader.exists(path):
				errors.append("level %02d: %s does not exist (%s)" % [id, field, path])

		var spawns: Variant = entry.get("spawns", [])
		if not spawns is Array:
			errors.append("level %02d: spawns is not an array" % id)
			continue
		for spawn in spawns:
			_validate_spawn(errors, map, id, expected["platforms"], spawn)

	for key in metadata.keys():
		if not str(key).is_valid_int() or int(key) < 0 or int(key) >= LEVELS.size():
			errors.append("metadata: unexpected level key %s" % str(key))
	return errors

## Structural diff; `actual` is the stored entry, `expected` the generated one.
## JSON has a single number type, so parsed ints arrive as floats: compare
## numbers by value before looking at the Variant type.
static func _compare(errors: Array[String], context: String, actual: Variant,
		expected: Variant) -> void:
	if _is_number(actual) and _is_number(expected):
		if float(actual) != float(expected):
			errors.append("%s: %s, expected %s" % [
				context, JSON.stringify(actual), JSON.stringify(expected)])
		return
	if typeof(actual) != typeof(expected):
		errors.append("%s: type %s, expected %s" % [
			context, type_string(typeof(actual)), type_string(typeof(expected))])
		return
	if actual is Dictionary:
		for key in expected.keys():
			if not actual.has(key):
				errors.append("%s: missing key %s" % [context, key])
			else:
				_compare(errors, "%s.%s" % [context, key], actual[key], expected[key])
		for key in actual.keys():
			if not expected.has(key):
				errors.append("%s: stale key %s" % [context, key])
		return
	if actual is Array:
		if actual.size() != expected.size():
			errors.append("%s: %d entries, expected %d" % [
				context, actual.size(), expected.size()])
		for i in range(mini(actual.size(), expected.size())):
			_compare(errors, "%s[%d]" % [context, i], actual[i], expected[i])
		return
	if actual != expected:
		errors.append("%s: %s, expected %s" % [
			context, JSON.stringify(actual), JSON.stringify(expected)])

static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT

static func _validate_spawn(errors: Array[String], map: LevelMapService, id: int,
		platforms: Array, spawn: Variant) -> void:
	if not spawn is Dictionary:
		errors.append("level %02d: spawn is not an object" % id)
		return
	var x := int(spawn.get("x", -1))
	var y := int(spawn.get("y", -1))
	var label := "level %02d spawn (%d,%d)" % [id, x, y]

	var matched := false
	var platform_top := -1
	for plat in platforms:
		if y != int(plat["y"]) - SPAWN_OFFSET:
			continue
		if x >= int(plat["x_start"]) and x <= int(plat["x_end"]):
			matched = true
			platform_top = int(plat["y"])
			break
	if not matched:
		errors.append(label + ": not %d px above a platform top run" % SPAWN_OFFSET)
		return

	if not map.is_platform_at(x, y + SPAWN_OFFSET):
		errors.append(label + ": platform top row missing under x")

	# The original parks the ship at row - 8, so its 24x24 box dips 4 px into
	# the platform; only the rows above the surface must stay clear.
	for yy in range(y - SHIP_HALF_EXTENT, platform_top):
		for xx in range(x - SHIP_HALF_EXTENT, x + SHIP_HALF_EXTENT + 1):
			var code := map.code_at(xx, yy)
			if not LevelMapService.is_solid_code(code):
				continue
			errors.append(label + ": solid code 0x%02x at (%d,%d) inside the ship footprint" % [
				code, xx, yy])
			return
