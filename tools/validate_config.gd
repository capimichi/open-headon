extends SceneTree

## Command line validator for the JSON configuration (user://head-on.json).
##
##   godot --headless --path . --script res://tools/validate_config.gd -- FILE [--strict]
##   godot --headless --path . --script res://tools/validate_config.gd -- --example
##
## Exit codes (single convention):
##   0  the file is readable and loadable as a JSON object; missing or invalid
##      fields are replaced by their defaults with a warning, exactly as the
##      game does;
##   1  the file is unreadable or its content is not a JSON object;
##   1  with --strict, also when there is at least one warning.
## `--example` writes docs/config.example.json from GameConfig.defaults().

const EXAMPLE_PATH := "res://docs/config.example.json"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var strict := false
	var path := ""
	var example := false
	for arg in args:
		if arg == "--strict":
			strict = true
		elif arg == "--example":
			example = true
		elif path.is_empty():
			path = arg
		else:
			_fail("unexpected argument: %s" % arg)
			return
	if example:
		_write_example()
		return
	if path.is_empty():
		_fail("usage: validate_config.gd -- FILE [--strict] | -- --example")
		return
	if not FileAccess.file_exists(path):
		_fail("cannot read %s: file not found" % path)
		return
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty() and FileAccess.get_open_error() != OK:
		_fail("cannot read %s (error %d)" % [path, FileAccess.get_open_error()])
		return
	var parsed = JSON.parse_string(text)
	if not (parsed is Dictionary):
		_fail("%s: not a JSON object" % path)
		return
	var warnings: Array[String] = []
	var config := GameConfig.from_dict(parsed as Dictionary, warnings)
	for w in warnings:
		printerr("warning: %s" % w)
	print(JSON.stringify(config.to_dict(), "\t"))
	print("OK: %s (%d warning%s)" % [path, warnings.size(), "" if warnings.size() == 1 else "s"])
	if strict and not warnings.is_empty():
		quit(1)
		return
	quit(0)

func _write_example() -> void:
	var path := ProjectSettings.globalize_path(EXAMPLE_PATH)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_fail("cannot write %s (error %d)" % [path, FileAccess.get_open_error()])
		return
	file.store_string(JSON.stringify(GameConfig.defaults().to_dict(), "\t") + "\n")
	file.close()
	print("wrote %s" % path)
	quit(0)

func _fail(message: String) -> void:
	printerr("error: %s" % message)
	quit(1)
