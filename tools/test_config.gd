extends Node

## ConfigService regression: JSON persistence of GameConfig in user://, atomic
## save with .bak fallback, corrupt file backup, example file, high score
## persistence and reset_defaults.
## Run with `godot --headless --path . res://tools/test_config.tscn`.
## Uses its own file in user:// and removes it (plus .bak / .tmp) at the end.

const TEST_PATH := "user://test_config_svc.json"

var failures := 0
var _saved_get: Array
var _saved_war: Array

func _ready() -> void:
	_saved_get = HighScoreService.get_table.duplicate(true)
	_saved_war = HighScoreService.war_table.duplicate(true)
	_cleanup_files()
	# Headless autoload starts isolated: saving disabled and a separate path.
	_check(not ConfigService.save_enabled, "headless autoload starts with saving disabled")
	_check(ConfigService.storage_path == ConfigService.HEADLESS_TEST_PATH,
			"headless autoload uses the test path")

	await get_tree().process_frame
	_test_defaults()
	_test_round_trip()
	_test_corrupt_file()
	_test_example_file()
	_test_high_score_persistence()
	_test_duplicate_keys()
	_test_reset_defaults()
	_test_save_disabled()

	_cleanup_files()
	HighScoreService.get_table = _saved_get
	HighScoreService.war_table = _saved_war
	ConfigService.config = GameConfig.defaults()
	ConfigService.set_storage_path(ConfigService.HEADLESS_TEST_PATH, false)
	ConfigService.apply()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _cleanup_files() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		var path: String = TEST_PATH + suffix
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _test_defaults() -> void:
	ConfigService.set_storage_path(TEST_PATH, true)
	ConfigService.load_config()
	var cfg := ConfigService.config
	_check(cfg.split == "vertical" and cfg.player_count == 2 and cfg.war_mode,
			"missing file gives the original defaults")
	_check(not cfg.dual_head and not cfg.music_enabled, "DualHead and music are off")
	_check(HighScoreService.get_table.size() == 10 and HighScoreService.war_table.size() == 10,
			"high score tables are loaded from the defaults")
	_check(int(HighScoreService.get_table[0]["score"]) == 1300,
			"GET table top score 1300")
	_check(int(HighScoreService.war_table[0]["score"]) == 1290,
			"WAR table top score 1290")

func _test_round_trip() -> void:
	ConfigService.set_storage_path(TEST_PATH, true)
	ConfigService.load_config()
	var cfg := ConfigService.config
	cfg.split = "horizontal"
	cfg.player_count = 1
	cfg.war_mode = false
	cfg.players[0].gun = ControlBinding.make([KeySpec.make(KEY_K)])
	_check(ConfigService.save_config(), "save_config writes the file")
	_check(FileAccess.file_exists(TEST_PATH), "file exists after save")
	_check(not FileAccess.file_exists(TEST_PATH + ".tmp"), "no .tmp residue")
	var text := FileAccess.get_file_as_string(TEST_PATH)
	var parsed = JSON.parse_string(text)
	_check(parsed is Dictionary, "saved file is valid JSON")
	_check((parsed as Dictionary).has("players"), "saved JSON has players")

	# Overwrite an existing file: the content is replaced.
	cfg.split = "vertical"
	cfg.players[0].gun = ControlBinding.make([KeySpec.make(KEY_J)])
	_check(ConfigService.save_config(), "second save over an existing file")
	_check(not FileAccess.file_exists(TEST_PATH + ".tmp"), "no .tmp after overwrite")
	ConfigService.load_config()
	cfg = ConfigService.config
	_check(cfg.split == "vertical", "reload sees the newest split")
	_check(cfg.player_count == 1 and not cfg.war_mode, "reload keeps player_count / war_mode")
	_check(cfg.players[0].gun.keys.size() == 1 and cfg.players[0].gun.keys[0].keycode == KEY_J,
			"reload keeps the remapped gun")
	_check(int(ConfigService.last_warnings.size()) == 0, "clean reload has no warnings")
	_on_file_with_custom_fields()

func _on_file_with_custom_fields() -> void:
	# Missing fields and invalid values in the file: defaults plus warnings.
	var path := TEST_PATH
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"split": "diagonal", "player_count": 5, "dual_head": true, "music_enabled": true}')
	file.close()
	ConfigService.load_config()
	var cfg := ConfigService.config
	_check(cfg.split == "vertical", "invalid split falls back to vertical")
	_check(cfg.player_count == 2, "invalid player_count falls back to 2")
	_check(not cfg.dual_head and not cfg.music_enabled, "forced fields stay false")
	var warnings := ConfigService.last_warnings
	var has_forced := false
	for w in warnings:
		if w.find("dual_head") >= 0:
			has_forced = true
	_check(has_forced, "forced dual_head is reported")
	_check(cfg.validate().is_empty(), "loaded config validates")

func _test_corrupt_file() -> void:
	ConfigService.set_storage_path(TEST_PATH, true)
	var original := "{ this is not json"
	var file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string(original)
	file.close()
	ConfigService.load_config()
	_check(ConfigService.config.split == "vertical", "corrupt file falls back to defaults")
	_check(FileAccess.file_exists(TEST_PATH + ".bak"), "corrupt file is moved to .bak")
	_check(FileAccess.get_file_as_string(TEST_PATH + ".bak") == original,
			".bak keeps the original content intact")
	_check(not FileAccess.file_exists(TEST_PATH), "no file left at the main path")
	ConfigService.config.split = "horizontal"
	_check(ConfigService.save_config(), "saving after the corrupt file works")
	_check(FileAccess.get_file_as_string(TEST_PATH + ".bak") == original,
			"the next save does not touch the .bak")

func _test_example_file() -> void:
	var path := "res://docs/config.example.json"
	_check(FileAccess.file_exists(path), "docs/config.example.json exists")
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	_check(parsed is Dictionary, "example is a JSON object")
	var warnings: Array[String] = []
	var cfg := GameConfig.from_dict(parsed as Dictionary, warnings)
	_check(warnings.is_empty(), "example loads without warnings")
	_check(cfg.to_dict() == GameConfig.defaults().to_dict(),
			"example equals the defaults")

func _test_high_score_persistence() -> void:
	ConfigService.set_storage_path(TEST_PATH, true)
	_cleanup_files()
	ConfigService.load_config()
	var rank := HighScoreService.submit(MatchRulesService.Mode.GET, 5000, "TESTER")
	_check(rank == 1, "a high score qualifies")
	_check(FileAccess.file_exists(TEST_PATH), "submit writes the config file")
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(TEST_PATH)) as Dictionary
	var top: Dictionary = parsed["high_scores"]["get"][0]
	_check(int(top["score"]) == 5000 and String(top["name"]) == "TESTER",
			"the new score is persisted in the file")
	# Save disabled: submit changes the session tables only.
	ConfigService.set_save_enabled(false)
	HighScoreService.submit(MatchRulesService.Mode.GET, 6000, "NOSAVE")
	parsed = JSON.parse_string(FileAccess.get_file_as_string(TEST_PATH)) as Dictionary
	_check(int(parsed["high_scores"]["get"][0]["score"]) == 5000,
			"save_enabled = false leaves the file untouched")
	HighScoreService.get_table = _saved_get.duplicate(true)
	HighScoreService.war_table = _saved_war.duplicate(true)
	ConfigService.set_save_enabled(true)

func _test_duplicate_keys() -> void:
	ConfigService.set_storage_path(TEST_PATH, true)
	_cleanup_files()
	ConfigService.load_config()
	ConfigService.config.players[0].gun = ControlBinding.make([KeySpec.make(KEY_SPACE)])
	ConfigService.config.players[0].special = ControlBinding.make([KeySpec.make(KEY_SPACE)])
	_check(ConfigService.save_config(), "duplicate keys are accepted and saved")
	ConfigService.load_config()
	var cfg := ConfigService.config
	_check(cfg.players[0].gun.keys[0].keycode == KEY_SPACE
			and cfg.players[0].special.keys[0].keycode == KEY_SPACE,
			"the duplicate binding round-trips")
	_check(ConfigService.last_warnings.is_empty(), "no warnings for a duplicate binding")

func _test_reset_defaults() -> void:
	ConfigService.load_config()
	ConfigService.config.high_scores.get_table[0] = ScoreEntry.make(4242, "KEEP")
	ConfigService.config.player_names[0] = "ALICE"
	ConfigService.config.split = "horizontal"
	ConfigService.config.players[0].gun = ControlBinding.make([KeySpec.make(KEY_K)])
	ConfigService.reset_defaults()
	_check(ConfigService.config.split == "vertical", "reset restores the split")
	_check(ConfigService.config.players[0].gun.keys.size() == 2
			and ConfigService.config.players[0].gun.keys[0].keycode == KEY_SHIFT,
			"reset restores the default controls")
	_check(ConfigService.config.high_scores.get_table[0].score == 4242
			and ConfigService.config.high_scores.get_table[0].name == "KEEP",
			"reset keeps the high scores by default")
	_check(ConfigService.config.player_names[0] == "ALICE", "reset keeps the player names")
	ConfigService.reset_defaults(false)
	_check(ConfigService.config.high_scores.get_table[0].score == 1300,
			"reset_defaults(false) restores the default scores")

func _test_save_disabled() -> void:
	ConfigService.set_storage_path(TEST_PATH, true)
	_cleanup_files()
	ConfigService.load_config()
	ConfigService.set_save_enabled(false)
	var before := FileAccess.get_modified_time(TEST_PATH) if FileAccess.file_exists(TEST_PATH) else 0
	ConfigService.config.split = "horizontal"
	_check(not ConfigService.save_config(), "save_config returns false when disabled")
	_check(not FileAccess.file_exists(TEST_PATH), "disabled save creates no file")
	_check(before == 0, "no file existed before")
