extends SceneTree

## Builds the Level 09 "Fractal Frenzy" assets from the decoded generator:
##   assets/standard/environment/levelm09.png  logical codes (L8)
##   assets/standard/environment/level09.png   visual map (RGB, frame palette)
## It also prints the platform/spawn data to put into level_metadata.json.
##
## This is a build-time tool. The decoded generator consumes ~2.6M PRNG draws
## and takes under a second under GDScript.

const OUTPUT_DIR := "res://assets/standard/environment"

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var generator := FractalLevelGenerator.new(PrngService.DEFAULT_SEED)
	generator.generate()
	print("level 09: %dx%d stats=%s" % [generator.width, generator.height, generator.stats])
	print("logic_sha=", _sha(generator.logic))
	print("visual_sha=", _sha(generator.visual))
	print("platforms=", generator.platforms)
	print("spawns=", generator.spawn_points())

	var map_image := Image.create_from_data(generator.width, generator.height,
			false, Image.FORMAT_L8, generator.logic)
	var err := map_image.save_png(OUTPUT_DIR + "/levelm09.png")
	print("write levelm09.png: ", error_string(err))

	var visual_image := generator.build_visual_image()
	err = visual_image.save_png(OUTPUT_DIR + "/level09.png")
	print("write level09.png: ", error_string(err))

	# Metadata fragment: platform runs (64 wide, 5 rows) and their spawns.
	var platforms := generator.build_level_map().find_platforms()
	print("metadata_platforms=", JSON.stringify(platforms))
	quit(0)

func _sha(data: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(data)
	return ctx.finish().hex_encode()
