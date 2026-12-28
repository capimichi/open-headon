extends SceneTree

## Validates `level_metadata.json` against the logical maps and the curated
## names/spawns in LevelMetadataService, or rewrites it.
##
## Dry run (default; exit code 1 on drift):
##   godot --headless --path . --script res://tools/generate_level_metadata.gd
## Rewrite:
##   godot --headless --path . --script res://tools/generate_level_metadata.gd -- --write

const OUTPUT_PATH: String = "res://assets/standard/environment/level_metadata.json"

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var write := "--write" in OS.get_cmdline_user_args()
	var expected_text := LevelMetadataService.to_json(LevelMetadataService.build_all())

	var failures := _check_file(expected_text)

	if write:
		var out := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
		if out == null:
			print("ERROR: cannot write ", OUTPUT_PATH)
			quit(1)
			return
		out.store_string(expected_text)
		out.close()
		print("wrote %s (%d bytes)" % [OUTPUT_PATH, expected_text.length()])
		failures = _check_file(expected_text)

	if failures == 0:
		print("level_metadata.json: OK")
	else:
		print("level_metadata.json: %d problem(s)" % failures)
	quit(0 if failures == 0 else 1)

func _check_file(expected_text: String) -> int:
	var file := FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if file == null:
		print("ERROR: cannot read ", OUTPUT_PATH)
		return 1
	var text := file.get_as_text()

	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		print("ERROR: ", OUTPUT_PATH, " is not a JSON object")
		return 1

	var failures := 0
	for error in LevelMetadataService.validate(parsed):
		print("ERROR: ", error)
		failures += 1
	if text != expected_text:
		print("ERROR: file is stale; regenerate with -- --write")
		failures += 1
	return failures
