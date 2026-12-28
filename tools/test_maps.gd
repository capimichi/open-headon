extends SceneTree

## Headless verification of LevelMapService: loads every logical map, checks
## platform detection against level_metadata.json, and reports map statistics.

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures := 0
	for level_id in range(10):
		var map := LevelMapService.load_for_level(level_id)
		if map == null:
			print("LEVEL %02d: MAP LOAD FAILED" % level_id)
			failures += 1
			continue

		var meta := LevelLoaderService.get_level_data(level_id)
		var platforms := map.find_platforms()
		print("LEVEL %02d %s: %dx%d platforms=%d metadata=%d" % [
			level_id, str(meta.get("name", "?")), map.width, map.height,
			platforms.size(), (meta.get("platforms", []) as Array).size()
		])
		for plat in platforms:
			var x0 := int(plat["x_start"])
			var x1 := int(plat["x_end"])
			var top := int(plat["y"])
			var h := int(plat["height"])
			print("  platform x=%d..%d y=%d h=%d" % [x0, x1, top, h])
			if not map.is_platform_at(x0, top) or not map.is_platform_at(x1, top):
				print("  FAIL: top row bounds are not platform pixels")
				failures += 1
			if h <= 0:
				print("  FAIL: non-positive height")
				failures += 1

		var foreground := map.create_foreground_texture(str(meta.get("map_texture", "")))
		if foreground == null:
			print("  FAIL: foreground texture not built")
			failures += 1
		else:
			print("  foreground %s" % foreground.get_size())
			# Regression: the mask must use an alpha channel (LA8). With L8,
			# blit_rect_mask copies every pixel and the layer hides ships/stars.
			var fg_image := foreground.get_image()
			var fg_checked := 0
			var empty_checked := 0
			for y in range(map.height):
				for x in range(map.width):
					var code := map.code_at(x, y)
					if code == LevelMapService.CODE_FOREGROUND and fg_checked < 50:
						if fg_image.get_pixel(x, y).a < 0.99:
							print("  FAIL: foreground pixel (%d,%d) is transparent" % [x, y])
							failures += 1
						fg_checked += 1
					elif code == LevelMapService.CODE_EMPTY and empty_checked < 50:
						if fg_image.get_pixel(x, y).a > 0.01:
							print("  FAIL: empty pixel (%d,%d) is covered" % [x, y])
							failures += 1
						empty_checked += 1
				if fg_checked >= 50 and empty_checked >= 50:
					break

		# The ship spawn must be clear of solid terrain.
		for spawn in meta.get("spawns", []):
			var p := Vector2(float(spawn["x"]), float(spawn["y"]))
			if map.is_solid_at_pos(p):
				print("  FAIL: spawn %s inside solid" % p)
				failures += 1

	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)
