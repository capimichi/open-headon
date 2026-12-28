extends SceneTree

## Level 09 "Fractal Frenzy" regression test.
##
## Fast checks load the committed generated assets and verify their structure
## against the decoded algorithm. Pass `-- --verify-generation` to also run the
## full generator (~0.8 s) and compare it with the committed maps.

const LOGIC_SHA := "db88215a9a822798b4cc75a8c6b97f5e8b6666726cdd989479f718be95667dd3"
const VISUAL_SHA := "8f546a5093ea95b30001ee2c67689af48ed3df2eeb2438a9a80ff1dd240c08bd"
## find_platforms()/metadata order (x-sorted).
const EXPECTED_PLATFORMS := [
	Vector2i(385, 494),
	Vector2i(679, 608),
	Vector2i(952, 612),
]
## Generator placement order (PRNG order).
const EXPECTED_GENERATED_PLATFORMS := [
	Vector2i(385, 494),
	Vector2i(952, 612),
	Vector2i(679, 608),
]

var failures := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_assets()
	_test_metadata()
	if "--verify-generation" in OS.get_cmdline_user_args():
		_test_generation()
	if failures == 0:
		print("LEVEL 09: ALL CHECKS PASSED")
	else:
		print("LEVEL 09: %d FAILURE(S)" % failures)
	quit(0 if failures == 0 else 1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		print("  FAIL: " + message)
		failures += 1

func _test_assets() -> void:
	var map := LevelMapService.load_for_level(9)
	_check(map != null, "levelm09.png loads")
	if map == null:
		return
	print("level 09 map: %dx%d" % [map.width, map.height])
	_check(map.width == 1342 and map.height == 699, "generated size 1342x699")
	var digest := _sha(map.codes)
	print("  logic sha: ", digest)
	_check(digest == LOGIC_SHA, "logical map matches the generator output")

	var solid := 0
	var water := 0
	var platform := 0
	for code in map.codes:
		if code == LevelMapService.CODE_SOLID:
			solid += 1
		elif code == LevelMapService.CODE_WATER:
			water += 1
		elif code == LevelMapService.CODE_PLATFORM_A:
			platform += 1
	print("  solid=%d water=%d platform=%d" % [solid, water, platform])
	# The flood skips flat index 0 (0 < idx < W*H), so the cell at (0,0)
	# survives as the only water cell.
	_check(water == 1, "one remaining water cell")
	_check(map.code_at(0, 0) == LevelMapService.CODE_WATER, "water cell is at (0,0)")
	_check(platform == 3 * 64 * 5, "three 64x5 platform blocks")
	_check(solid == 259501, "solid count with platform supports")

	var platforms := map.find_platforms()
	_check(platforms.size() == 3, "find_platforms detects three platforms")
	for i in range(mini(platforms.size(), EXPECTED_PLATFORMS.size())):
		var p: Dictionary = platforms[i]
		var expected: Vector2i = EXPECTED_PLATFORMS[i]
		_check(int(p["x_start"]) == expected.x and int(p["y"]) == expected.y,
				"platform %d origin %s" % [i, expected])
		_check(int(p["height"]) == 5, "platform %d has five rows" % i)

	var texture := load("res://assets/standard/environment/level09.png") as Texture2D
	_check(texture != null, "level09.png loads")
	if texture != null:
		var image := texture.get_image()
		_check(image.get_width() == 1342 and image.get_height() == 699,
				"visual size matches the logical map")
		# (0,0) is the lone surviving water cell, drawn black; sample the
		# 10-px border instead.
		_check(image.get_pixel(5, 300).is_equal_approx(Color8(0xa7, 0x66, 0x00)),
				"border is palette 0xF9 #a76600")
		_check(image.get_pixel(0, 0).is_equal_approx(Color8(0x00, 0x00, 0x00)),
				"(0,0) water cell is drawn as air (0xCD)")
		# Platform tops are painted 0xE3..#E7; check the last one from metadata.
		var origin: Vector2i = EXPECTED_PLATFORMS[0]
		_check(image.get_pixel(origin.x + 32, origin.y).is_equal_approx(Color8(0xd7, 0xd7, 0xd7)),
				"platform row is palette 0xE3 #d7d7d7")

func _test_metadata() -> void:
	var data := LevelLoaderService.get_level_data(9)
	_check(not data.is_empty(), "metadata entry 9 exists")
	if data.is_empty():
		return
	_check(str(data["name"]) == "Fractal Frenzy", "name")
	_check(int(data["width"]) == 1342 and int(data["height"]) == 699, "metadata size")
	_check(ResourceLoader.exists(str(data["map_texture"])), "map texture exists")
	_check(ResourceLoader.exists(str(data["thumbnail"])), "thumbnail exists")
	var spawns: Array = data["spawns"]
	_check(spawns.size() == 3, "three spawn points")
	for i in range(mini(spawns.size(), EXPECTED_PLATFORMS.size())):
		var spawn: Dictionary = spawns[i]
		var origin: Vector2i = EXPECTED_PLATFORMS[i]
		_check(int(spawn["x"]) == origin.x + 32, "spawn %d centred on its platform" % i)
		_check(int(spawn["y"]) == origin.y - 8, "spawn %d 8 px above platform top" % i)

func _test_generation() -> void:
	print("regenerating level 09 from seed 0x%08x..." % PrngService.DEFAULT_SEED)
	var generator := FractalLevelGenerator.new(PrngService.DEFAULT_SEED)
	generator.generate()
	print("  stats: ", generator.stats)
	_check(_sha(generator.logic) == LOGIC_SHA, "regenerated logic matches the asset")
	_check(_sha(generator.visual) == VISUAL_SHA, "regenerated visual matches the asset")
	_check(generator.platforms.size() == 3, "regenerated three platforms")
	for i in range(mini(generator.platforms.size(), EXPECTED_GENERATED_PLATFORMS.size())):
		_check(generator.platforms[i] == EXPECTED_GENERATED_PLATFORMS[i],
				"regenerated platform %d position" % i)

func _sha(data: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(data)
	return ctx.finish().hex_encode()
