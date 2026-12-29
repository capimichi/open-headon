extends SceneTree

## Regression for the generic JsonModel mapper (src/core/models/json_model.gd)
## and the GameConfig model family: round-trip, merge onto defaults, nested
## class instantiation, field rules and forced fields.
## Run with `godot --headless --path . --script res://tools/test_json_model.gd`.

var failures: int = 0

func _init() -> void:
	_test_defaults_and_round_trip()
	_test_nested_instances()
	_test_missing_and_unknown()
	_test_wrong_types()
	_test_rules()
	_test_fixed_arrays()
	_test_forced_fields()
	_test_validate_after_from_dict()
	_test_json_floats()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("ok: ", message)
	else:
		print("FAIL: ", message)
		failures += 1

func _test_defaults_and_round_trip() -> void:
	var cfg := GameConfig.defaults()
	_check(cfg.validate().is_empty(), "defaults are valid")
	_check(cfg.players.size() == 2, "two players in the defaults")
	_check(cfg.players[0].gun.keys.size() == 2 and cfg.players[0].gun.keys[0].keycode == KEY_SHIFT
			and cfg.players[0].gun.keys[0].location == KeySpec.LOCATION_LEFT,
			"P1 gun defaults to Left Shift (left)")
	_check(cfg.players[0].gun.keys[1].keycode == KEY_CTRL
			and cfg.players[0].gun.keys[1].location == KeySpec.LOCATION_LEFT,
			"P1 gun keeps Left Ctrl (left) as secondary")
	_check(cfg.players[1].gun.keys[1].keycode == KEY_KP_0, "P2 gun keeps Num 0 as secondary")
	_check(cfg.players[1].special.keys.size() == 2
			and cfg.players[1].special.keys[1].keycode == KEY_KP_5, "P2 special keeps Num 5")
	_check(cfg.split == GameConfig.SPLIT_VERTICAL and cfg.player_count == 2 and cfg.war_mode,
			"menu defaults: vertical split, 2 players, WAR")
	_check(not cfg.dual_head and not cfg.music_enabled, "dual head and music off by default")
	_check(cfg.high_scores.get_table.size() == 10 and cfg.high_scores.war_table.size() == 10,
			"both high score tables have ten entries")
	_check(cfg.high_scores.get_table[0].score == 1300 and cfg.high_scores.get_table[0].name == "5",
			"GET table default top score 1300")
	_check(cfg.high_scores.war_table[9].score == 1186 and cfg.high_scores.war_table[9].name == "aa",
			"WAR table default last score 1186")

	var dict := cfg.to_dict()
	var hs_dict: Dictionary = dict["high_scores"]
	_check(hs_dict.has("get") and hs_dict["get"] is Array and (hs_dict["get"] as Array).size() == 10,
			"to_dict maps get_table to high_scores.get")
	_check(hs_dict.has("war") and not hs_dict.has("get_table"), "war table mapped to high_scores.war")
	_check(dict["players"] is Array and (dict["players"][0] as Dictionary)["gun"] is Dictionary,
			"players are plain dictionaries")
	_check(dict["dual_head"] == false and dict["music_enabled"] == false, "forced fields serialized false")

	var warnings: Array[String] = []
	var again := GameConfig.from_dict(dict, warnings)
	_check(warnings.is_empty(), "round trip produces no warnings: %s" % str(warnings))
	_check(JSON.stringify(again.to_dict()) == JSON.stringify(dict), "round trip is identical")
	_check(again.players[1].gun.keys[1].keycode == KEY_KP_0, "nested key survives the round trip")

func _test_nested_instances() -> void:
	var dict := GameConfig.defaults().to_dict()
	var warnings: Array[String] = []
	var cfg := GameConfig.from_dict(dict, warnings)
	_check(cfg.players[1] is PlayerControls, "players[1] is a PlayerControls")
	_check(cfg.players[1].gun is ControlBinding, "players[1].gun is a ControlBinding")
	_check(cfg.players[1].gun.keys[0] is KeySpec and cfg.players[1].gun.keys[0].keycode == KEY_SHIFT,
			"players[1].gun.keys[0] is a KeySpec (Right Shift)")
	_check(cfg.high_scores.get_table[0] is ScoreEntry, "high_scores.get_table holds ScoreEntry")
	_check(cfg.high_scores.get_table[3].name == "aa", "nested score entry value restored")

	# Optional nested model: joystick absent -> null, explicit object -> instance.
	var partial := {"players": [{}, {"gun": {"keys": [{"keycode": KEY_K}]}}]}
	var w2: Array[String] = []
	var cfg2 := GameConfig.from_dict(partial, w2)
	_check(cfg2.players[1].gun.keys.size() == 1 and cfg2.players[1].gun.keys[0].keycode == KEY_K,
			"single remapped key parsed")
	_check(cfg2.players[1].left.keys[0].keycode == KEY_LEFT,
			"partial P2 inherits the P2 defaults (LEFT arrow), not P1's")
	_check(cfg2.players[0].gun.keys[0].keycode == KEY_SHIFT,
			"partial P1 keeps the P1 defaults")
	var with_joy := {"players": [{"gun": {"keys": [{"keycode": KEY_K}],
			"joystick": {"kind": "button", "index": 3, "device_guid": "abc"}}}]}
	var w3: Array[String] = []
	var cfg3 := GameConfig.from_dict(with_joy, w3)
	_check(cfg3.players[0].gun.joystick is JoystickBinding
			and cfg3.players[0].gun.joystick.index == 3, "joystick binding parsed")
	_check(cfg3.players[0].left.joystick == null, "absent joystick stays null")

func _test_missing_and_unknown() -> void:
	var warnings: Array[String] = []
	var cfg := GameConfig.from_dict({"split": "horizontal", "surprise": 1}, warnings)
	_check(cfg.split == GameConfig.SPLIT_HORIZONTAL, "given field applied on a partial file")
	_check(cfg.players.size() == 2 and cfg.players[0].thrust.keys[0].keycode == KEY_W,
			"missing players default to the factory schedule")
	_check(cfg.high_scores.get_table.size() == 10, "missing scores default to the decoded tables")
	_check(not warnings.is_empty(), "missing fields warn")
	var joined := " | ".join(warnings)
	_check(joined.find("surprise") >= 0, "unknown key reported: %s" % joined)
	_check(joined.find("missing") >= 0, "missing field reported")

	var w2: Array[String] = []
	var hs := HighScores.from_dict({"get": [{"score": 5000, "name": "ME"}]}, w2)
	_check(hs.get_table[0].score == 5000 and hs.get_table[0].name == "ME",
			"first GET entry replaced")
	_check(hs.get_table[1].score == 1200, "missing entries keep the default at their index")
	_check(hs.war_table[0].score == 1290, "missing WAR table keeps all defaults")

func _test_wrong_types() -> void:
	var w: Array[String] = []
	var cfg := GameConfig.from_dict({
		"split": 5, "player_count": "two", "war_mode": "yes",
		"player_names": "bob", "players": "none", "high_scores": [],
		"version": "1",
	}, w)
	_check(cfg.split == GameConfig.SPLIT_VERTICAL, "bad split falls back to default")
	_check(cfg.player_count == 2, "bad player_count falls back to default")
	_check(cfg.war_mode == true, "non-bool war_mode falls back to default")
	_check(cfg.player_names[0] == "Player1", "bad player_names falls back to default")
	_check(cfg.players.size() == 2, "non-array players falls back to defaults")
	_check(cfg.high_scores.get_table.size() == 10, "non-object high_scores falls back")
	_check(cfg.version == 1, "string version falls back to 1")
	_check(cfg.validate().is_empty(), "wrong types still give a valid model")
	_check(w.size() >= 7, "every wrong field warns (%d)" % w.size())

	var w2: Array[String] = []
	var cfg2 := GameConfig.from_dict(
		{"players": [{"left": {"keys": [{"keycode": "A"}]}}, "oops"]}, w2)
	_check(cfg2.players[0].left.keys[0].keycode == KEY_A, "bad key element skipped, default kept")
	_check(cfg2.players[1] is PlayerControls and cfg2.players[1].left.keys[0].keycode == KEY_LEFT,
			"non-object player keeps P2 defaults")
	_check(cfg2.validate().is_empty(), "model valid after bad elements")

func _test_rules() -> void:
	var w: Array[String] = []
	var cfg := GameConfig.from_dict({
		"split": "diagonal", "player_count": 5,
		"players": [{"left": {"keys": []}}, {"gun": {"keys": [{"keycode": KEY_A, "location": 2}]}}],
	}, w)
	_check(cfg.split == GameConfig.SPLIT_VERTICAL, "split diagonal -> default")
	_check(cfg.player_count == 2, "player_count 5 -> default")
	_check(cfg.players[0].left.keys.size() == 1, "empty keys rejected, default kept")
	_check(cfg.players[1].gun.keys.size() == 1 and cfg.players[1].gun.keys[0].keycode == KEY_A
			and cfg.players[1].gun.keys[0].location == KeySpec.LOCATION_ANY,
			"side location on a non-modifier key rejected (location back to 0, key kept)")
	_check(cfg.validate().is_empty(), "model valid after rule failures")
	var joined := " | ".join(w)
	_check(joined.find("diagonal") >= 0 and joined.find("ControlBinding.keys: invalid value []") >= 0
			and joined.find("KeySpec.location: invalid value 2") >= 0,
			"rule failures reported: %s" % joined)

	var w2: Array[String] = []
	var cfg2 := GameConfig.from_dict({"players": [{"gun": {"keys": [{"keycode": KEY_CTRL, "location": 2}]}}]}, w2)
	_check(cfg2.players[0].gun.keys.size() == 1
			and cfg2.players[0].gun.keys[0].location == KeySpec.LOCATION_RIGHT,
			"Right Ctrl accepted for a modifier")

	var w3: Array[String] = []
	var cfg3 := GameConfig.from_dict({"players": [{"gun": {"keys": [{"keycode": KEY_CTRL, "location": 7}]}}]}, w3)
	_check(cfg3.players[0].gun.keys[0].location == KeySpec.LOCATION_ANY, "location 7 -> 0")

	var w4: Array[String] = []
	var hs := HighScores.from_dict({"get": [{"score": -5, "name": "x"}, {"score": 10, "name": "1234567890123"}]}, w4)
	_check(hs.get_table[0].score == 1300, "negative score -> default")
	_check(hs.get_table[1].name == "d" and hs.get_table[1].score == 10,
			"too-long name -> default name, score kept")
	_check(hs.validate().is_empty(), "HighScores valid after rule failures")

	var w5: Array[String] = []
	var cfg5 := GameConfig.from_dict({"player_names": ["A", "B"]}, w5)
	_check(cfg5.player_names[0] == "A" and cfg5.player_names[1] == "B", "player names accepted")
	var w6: Array[String] = []
	var cfg6 := GameConfig.from_dict({"player_names": ["A", "B", "C"]}, w6)
	_check(cfg6.player_names.size() == 2 and cfg6.player_names[0] == "A",
			"three names truncated to the first two")
	_check(" | ".join(w6).find("extra items") >= 0, "third name reported as ignored")

func _test_fixed_arrays() -> void:
	var w: Array[String] = []
	var hs := HighScores.from_dict({"get": [{"score": 1}, {"score": 2}, {"score": 3},
			{"score": 4}, {"score": 5}, {"score": 6}, {"score": 7}, {"score": 8},
			{"score": 9}, {"score": 10}, {"score": 11}, {"score": 12}]}, w)
	_check(hs.get_table.size() == 10, "longer table truncated to 10")
	_check(hs.get_table[9].score == 10, "tenth entry read")
	_check(" | ".join(w).find("extra items") >= 0, "extra items reported")

	var w2: Array[String] = []
	var hs2 := HighScores.from_dict({"war": [{"score": 100}, "bad", {"score": "x"}]}, w2)
	_check(hs2.war_table[0].score == 100 and hs2.war_table[0].name == "5",
			"entry 0 merged onto default (name kept)")
	_check(hs2.war_table[1].score == 1251 and hs2.war_table[2].score == 1227,
			"bad entries keep the default at their index")

	var w3: Array[String] = []
	var cfg := GameConfig.from_dict({"players": [{"thrust": {"keys": [{"keycode": KEY_K}]}},
			{"thrust": {"keys": [{"keycode": KEY_L}]}}, {"thrust": {"keys": [{"keycode": KEY_M}]}}]}, w3)
	_check(cfg.players.size() == 2, "three players truncated to 2")
	_check(cfg.players[0].thrust.keys[0].keycode == KEY_K
			and cfg.players[1].thrust.keys[0].keycode == KEY_L, "both players read")
	_check(" | ".join(w3).find("extra items") >= 0, "third player reported as ignored")

func _test_forced_fields() -> void:
	var w: Array[String] = []
	var cfg := GameConfig.from_dict({"dual_head": true, "music_enabled": true}, w)
	_check(not cfg.dual_head and not cfg.music_enabled, "dual_head/music forced false")
	var joined := " | ".join(w)
	_check(joined.find("dual_head") >= 0 and joined.find("music_enabled") >= 0,
			"forced fields reported: %s" % joined)
	_check(cfg.validate().is_empty(), "forced model is valid")
	_check(cfg.to_dict()["dual_head"] == false, "saved value is false")
	var bad := GameConfig.defaults()
	bad.dual_head = true
	_check(not bad.validate().is_empty(), "validate() rejects dual_head true")

func _test_validate_after_from_dict() -> void:
	var samples: Array = [
		{},
		{"version": 99},
		{"split": "horizontal", "player_count": 1},
		{"players": [{"gun": {"keys": []}}, {"special": {"keys": [{}]}}]},
		{"high_scores": {"get": [], "war": null}},
		{"high_scores": {"get": "x"}},
		{"player_names": ["X"]},
	]
	for sample in samples:
		var w: Array[String] = []
		var cfg := GameConfig.from_dict(sample, w)
		_check(cfg.validate().is_empty(), "validate() empty after from_dict(%s)" % JSON.stringify(sample))

func _test_json_floats() -> void:
	var text := JSON.stringify(GameConfig.defaults().to_dict())
	var parsed = JSON.parse_string(text)
	_check(parsed is Dictionary, "JSON round trip parses")
	var w: Array[String] = []
	var cfg := GameConfig.from_dict(parsed, w)
	_check(w.is_empty(), "parsing JSON text (float numbers) is clean: %s" % str(w))
	_check(cfg.players[0].left.keys[0].keycode == KEY_A, "keycode read from float")
	_check(cfg.players[0].left.keys[0].keycode is int, "keycode is stored as int")
	_check(cfg.player_count == 2 and cfg.version == 1, "ints stored as int")
	_check(cfg.high_scores.get_table[0].score == 1300, "score read from float")

	var w2: Array[String] = []
	var cfg2 := GameConfig.from_dict({"player_count": 1.5, "version": 1.0, "players": [{"left": {"keys": [{"keycode": 65.0}]}}]}, w2)
	_check(cfg2.player_count == 2, "1.5 is not an integer -> default")
	_check(cfg2.players[0].left.keys[0].keycode == KEY_A, "65.0 is an integer")
	var w3: Array[String] = []
	var cfg3 := GameConfig.from_dict({"player_count": true}, w3)
	_check(cfg3.player_count == 2, "bool is not an int")
