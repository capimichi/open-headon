extends Node

## Captures the level select with the F11 fractal seed line on level 09.

func _ready() -> void:
	await get_tree().process_frame
	FractalSeedService.reset()
	FractalSeedService.entry_active = true
	FractalSeedService.typed_seed = 12345678
	var scene := load("res://src/ui/views/level_select.tscn").instantiate() as LevelSelectController
	get_tree().root.add_child(scene)
	scene.selected_index = 9
	scene.show_thumbnail()
	for _i in range(6):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tools/shot_seed_entry.png")
	print("saved shot_seed_entry.png")
	FractalSeedService.reset()
	get_tree().quit(0)
