extends SceneTree

## Rebuilds assets/standard/ui/mainMenu2.png from the original BEAR3 sheet.
##
## mainMenu2.bear has no palette of its own (type 2): the menu engine loads it
## into the surfaces already carrying mainMenu.bear's palette, so the two
## PLAYER/MODE value strips must be rasterised with that palette. This tool
## decodes both files with the loader rules of FUN_004079b0 and also verifies
## that the committed mainMenu.png still matches mainMenu.bear.
##
## Usage (game data is not part of the repo):
##   godot --headless --path . --script res://tools/extract_menu_sheet.gd -- \
##       "$HOME/Downloads/Telegram Desktop/headon - Copia/gameData/Gfx"

const OUTPUT_PATH := "res://assets/standard/ui/mainMenu2.png"
const VERIFY_PATH := "res://assets/standard/ui/mainMenu.png"

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("usage: extract_menu_sheet.gd -- <gameData/Gfx directory>")
		quit(2)
		return

	var dir: String = args[0]
	var menu := _load_bear(dir.path_join("mainMenu.bear"))
	if menu.is_empty():
		quit(1)
		return
	# mainMenu2 shares mainMenu's palette (loaded with offset 0 and no CLUT).
	var values := _load_bear(dir.path_join("mainMenu2.bear"), menu["palette"])
	if values.is_empty():
		quit(1)
		return

	_verify_main_menu(menu, dir.path_join("mainMenu.bear"))

	var image := _to_image(values)
	var err := image.save_png(OUTPUT_PATH)
	if err != OK:
		printerr("cannot write %s: %s" % [OUTPUT_PATH, error_string(err)])
		quit(1)
		return
	print("wrote %s (%dx%d)" % [OUTPUT_PATH, image.get_width(), image.get_height()])

	# The selection marker fades through mainMenu palette entries 88..127.
	var palette: Array = menu["palette"]
	var ramp := PackedByteArray()
	for i in range(88, 128):
		ramp.append((palette[i] as Color).r8)
	print("blink ramp 88..127: ", ramp)
	quit(0)

## FUN_004079b0: 9-byte "BEAR3zzzz" magic, type, padding, width/height
## (little-endian 16-bit), colour count minus one. Type 1 carries a 3-byte RGB
## palette; type 2 indexes the palette already in the CLUT. Pixels are RLE:
## a byte below ncolors is a literal index, otherwise it repeats the previous
## pixel (byte - ncolors) times.
func _load_bear(path: String, fallback_palette: Array = []) -> Dictionary:
	if not FileAccess.file_exists(path):
		printerr("missing file: ", path)
		return {}
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() < 16:
		printerr("short file: ", path)
		return {}
	if bytes.slice(0, 5).get_string_from_ascii() != "BEAR3":
		printerr("not a BEAR3 file: ", path)
		return {}

	var kind := bytes[9]
	var width := bytes[11] | (bytes[12] << 8)
	var height := bytes[13] | (bytes[14] << 8)
	var colors := bytes[15] + 1
	var pos := 16
	var palette: Array = []
	if kind == 1:
		for i in range(colors):
			palette.append(Color8(bytes[pos], bytes[pos + 1], bytes[pos + 2]))
			pos += 3
	elif kind == 2:
		palette = fallback_palette
	else:
		printerr("unsupported BEAR3 type %d: %s" % [kind, path])
		return {}

	var pixels := PackedByteArray()
	pixels.resize(width * height)
	var previous := 0
	var run := -1
	var i := pos
	for y in range(height):
		for x in range(width):
			if run < 0:
				if i >= bytes.size():
					printerr("truncated pixel data: ", path)
					return {}
				var value := bytes[i]
				i += 1
				if value < colors:
					run = 0
					previous = value
				else:
					run = value - colors
			run -= 1
			pixels[y * width + x] = previous

	print("%s: type %d, %dx%d, %d colours" % [path.get_file(), kind, width, height, colors])
	return {"width": width, "height": height, "pixels": pixels, "palette": palette}

func _to_image(bear: Dictionary) -> Image:
	var width: int = bear["width"]
	var height: int = bear["height"]
	var pixels: PackedByteArray = bear["pixels"]
	var palette: Array = bear["palette"]
	var image := Image.create_empty(width, height, false, Image.FORMAT_RGB8)
	for y in range(height):
		for x in range(width):
			var code := pixels[y * width + x]
			image.set_pixel(x, y, palette[code] if code < palette.size() else Color.BLACK)
	return image

func _verify_main_menu(menu: Dictionary, path: String) -> void:
	var texture := load(VERIFY_PATH) as Texture2D
	if texture == null:
		printerr("cannot load ", VERIFY_PATH)
		return
	var committed := texture.get_image()
	if committed.is_compressed():
		committed.decompress()
	committed.convert(Image.FORMAT_RGB8)
	var expected := _to_image(menu)
	if committed.get_size() != expected.get_size():
		printerr("mainMenu.png size drift: %s vs %s" % [committed.get_size(), expected.get_size()])
		return
	var diff := 0
	for y in range(expected.get_height()):
		for x in range(expected.get_width()):
			if committed.get_pixel(x, y) != expected.get_pixel(x, y):
				diff += 1
	if diff == 0:
		print("%s matches %s" % [VERIFY_PATH, path.get_file()])
	else:
		printerr("%s differs from %s in %d pixels" % [VERIFY_PATH, path.get_file(), diff])
