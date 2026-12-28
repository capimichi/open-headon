extends Node

## Captures the level select (state 3) on level 03 with the cursor on the list.

func _ready() -> void:
	await get_tree().process_frame
	var scene := load("res://src/ui/views/level_select.tscn").instantiate() as LevelSelectController
	get_tree().root.add_child(scene)
	scene.selected_index = 2
	scene.show_thumbnail()
	for _i in range(6):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tools/shot_level_select.png")
	print("saved shot_level_select.png")
	get_tree().quit(0)
