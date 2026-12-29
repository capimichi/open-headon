extends Node

## Autoload that owns the persistent GameConfig (user://head-on.json, a
## documented JSON superset of the original 957-byte head-on.cfg).
##
## Test isolation: the autoload also runs in headless mode. When the display
## server is "headless" it starts with `save_enabled = false` and a separate
## test path, so the test suite (test_main, test_main_menu, visual_*, ...)
## can never read or overwrite the player's real file. Tests that check
## persistence call set_storage_path() and set save_enabled = true themselves.

const DEFAULT_PATH := "user://head-on.json"
const HEADLESS_TEST_PATH := "user://test_config.json"

var config: GameConfig = GameConfig.defaults()
var storage_path: String = DEFAULT_PATH
var save_enabled: bool = true
## Warnings of the last load_config(), for logs and tests.
var last_warnings: Array[String] = []

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		storage_path = HEADLESS_TEST_PATH
		save_enabled = false
	load_config()

## Test hook: switch to another file and (optionally) allow or forbid writes.
## Headless runs start with the test path and saving disabled, so a test that
## wants to write must opt in explicitly.
func set_storage_path(path: String, enable_saving: bool = true) -> void:
	storage_path = path
	save_enabled = enable_saving

## Test hook: allow or forbid writing (the headless default is false).
func set_save_enabled(enabled: bool) -> void:
	save_enabled = enabled

func load_config() -> void:
	last_warnings = []
	config = GameConfig.defaults()
	var path := storage_path
	if not FileAccess.file_exists(path):
		_apply_loaded()
		return
	var text := FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(text) if not text.is_empty() else null
	if not (parsed is Dictionary):
		# Unreadable or corrupt: keep the original aside as .bak before the
		# next save can overwrite it, then run on the defaults.
		var bak := _backup_path(path)
		_move_overwriting(path, bak)
		push_warning("[ConfigService] %s is not a JSON object; moved to %s, using defaults"
				% [path, bak])
		last_warnings.append("%s is not a valid JSON object; moved to %s" % [path, bak])
		_apply_loaded()
		return
	config = GameConfig.from_dict(parsed, last_warnings)
	for w in last_warnings:
		push_warning("[ConfigService] %s" % w)
	_apply_loaded()

func save_config() -> bool:
	if not save_enabled:
		return false
	var path := storage_path
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("[ConfigService] cannot write %s (error %d)" % [tmp, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(config.to_dict(), "\t") + "\n")
	file.close()

	var err := DirAccess.rename_absolute(tmp, path)
	if err == OK:
		return true
	# Windows may refuse to rename over an existing file: move the old file
	# aside as .bak first, then retry. Nothing is ever deleted: if the retry
	# fails the backup is put back where it was.
	if not FileAccess.file_exists(path):
		return _save_failed(tmp, path, "rename failed (error %d)" % err)
	var bak := _backup_path(path)
	if not _move_overwriting(path, bak):
		return _save_failed(tmp, path, "rename failed (error %d) and no backup" % err)
	err = DirAccess.rename_absolute(tmp, path)
	if err == OK:
		return true
	if FileAccess.file_exists(bak):
		DirAccess.rename_absolute(bak, path)
	return _save_failed(tmp, path, "rename failed after backup (error %d)" % err)

## Copies the current HighScoreService tables into the config and saves it.
func save_high_scores() -> bool:
	if not save_enabled:
		return false
	config.high_scores = HighScoreService.to_models()
	return save_config()

## Pushes the config into the engine: input bindings and high score tables.
func apply() -> void:
	ControlsService.apply(config)
	HighScoreService.load_from(config.high_scores)

## Restores the default options and controls. High scores (and player names)
## are kept unless `keep_high_scores` is false, so a reset of the options
## does not wipe the rankings stored in the same file.
func reset_defaults(keep_high_scores: bool = true) -> void:
	var old := config
	if old == null:
		old = GameConfig.defaults()
	config = GameConfig.defaults()
	if keep_high_scores:
		config.high_scores = old.high_scores
		config.player_names = old.player_names

func _apply_loaded() -> void:
	apply()

static func _backup_path(path: String) -> String:
	return path + ".bak"

## Renames `from` to `to`, replacing an existing `to` when possible.
static func _move_overwriting(from: String, to: String) -> bool:
	var err := DirAccess.rename_absolute(from, to)
	if err == OK:
		return true
	if FileAccess.file_exists(to):
		DirAccess.remove_absolute(to)
		err = DirAccess.rename_absolute(from, to)
	return err == OK

func _save_failed(tmp: String, path: String, reason: String) -> bool:
	push_error("[ConfigService] could not save %s: %s" % [path, reason])
	if FileAccess.file_exists(tmp):
		DirAccess.remove_absolute(tmp)
	return false
