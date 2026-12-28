extends SceneTree

## level_metadata.json regression test: derived fields must match the logical
## maps, spawns must sit on real platform runs, and the committed file must be
## byte-identical to the generator output.

const METADATA_PATH: String = "res://assets/standard/environment/level_metadata.json"

var failures := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var file := FileAccess.open(METADATA_PATH, FileAccess.READ)
	if file == null:
		print("  FAIL: cannot read ", METADATA_PATH)
		_finish()
		return
	var text := file.get_as_text()
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		print("  FAIL: metadata is not a JSON object")
		_finish()
		return
	var metadata: Dictionary = parsed
	var expected := LevelMetadataService.build_all()

	_check(metadata.size() == LevelMetadataService.LEVELS.size(), "ten levels")
	for error in LevelMetadataService.validate(metadata):
		_check(false, error)
	_check(text == LevelMetadataService.to_json(expected), "file formatting matches the generator")
	_check(not text.ends_with("\n"), "no trailing newline")

	# Regressions for the stale values the first hand-made file carried.
	var l0: Array = metadata["0"]["platforms"]
	_check(l0[0]["x_start"] == 75 and l0[0]["x_end"] == 149, "level 00 left run is 75..149")
	_check(l0[3]["x_start"] == 1334 and l0[3]["x_end"] == 1408, "level 00 right run is 1334..1408")
	var l2: Array = metadata["2"]["platforms"]
	_check(l2[0]["height"] == 9 and l2[1]["height"] == 31 and l2[2]["height"] == 8,
			"level 02 heights are 9/31/8")
	var l5: Array = metadata["5"]["platforms"]
	_check(l5[0]["x_start"] < l5[1]["x_start"], "platforms are sorted by x_start")
	for level_id in range(LevelMetadataService.LEVELS.size()):
		_check(not metadata[str(level_id)].has("solid_mask"), "level %02d has no solid_mask" % level_id)

	# The validator must catch drift in every derived/curated area.
	var mutated: Dictionary = expected.duplicate(true)
	mutated["0"]["platforms"][0]["x_end"] = 999
	_check(not LevelMetadataService.validate(mutated).is_empty(), "validator detects platform drift")
	mutated = expected.duplicate(true)
	mutated["1"]["width"] += 1
	_check(not LevelMetadataService.validate(mutated).is_empty(), "validator detects size drift")
	mutated = expected.duplicate(true)
	mutated["9"]["spawns"][0]["y"] += 1
	_check(not LevelMetadataService.validate(mutated).is_empty(), "validator detects spawn drift")
	mutated = expected.duplicate(true)
	mutated["2"]["solid_mask"] = "res://assets/standard/environment/level_solid02.png"
	_check(not LevelMetadataService.validate(mutated).is_empty(), "validator detects stale keys")

	_finish()

func _check(condition: bool, message: String) -> void:
	if not condition:
		print("  FAIL: ", message)
		failures += 1

func _finish() -> void:
	if failures == 0:
		print("METADATA: ALL CHECKS PASSED")
	else:
		print("METADATA: %d FAILURE(S)" % failures)
	quit(0 if failures == 0 else 1)
