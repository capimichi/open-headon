extends Node

## Renders the three arena layouts and saves screenshots for visual checks.

func _ready() -> void:
	await get_tree().process_frame
	var scene := load("res://src/environment/views/game_arena.tscn").instantiate() as ArenaController
	scene.current_level_id = 8
	scene.player_count = 2
	scene.layout = "vertical"
	get_tree().root.add_child(scene)
	await _settle()
	await _save("res://tools/shot_vertical.png")
	scene.set_layout("single")
	await _settle()
	await _save("res://tools/shot_single.png")
	scene.set_layout("horizontal")
	await _settle()
	await _save("res://tools/shot_horizontal.png")
	scene.set_layout("single")
	scene.load_level(0)
	await _settle()
	await _save("res://tools/shot_level00_single.png")
	get_tree().quit(0)

func _settle() -> void:
	for _i in range(6):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _save(path: String) -> void:
	var image := get_viewport().get_texture().get_image()
	image.save_png(path)
	print("saved ", path, " ", image.get_size())
