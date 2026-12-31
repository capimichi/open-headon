extends SceneTree

## Builds assets/standard/ui/onlineFrame.png: the blank frame shared by the
## online screens (online menu, room code entry, lobby). Only the static art
## lives here (the HEAD-ON logo and the bottom strip of the original menu art,
## plus a sober inner border); all text is drawn at runtime with BitmapText,
## never baked in.
##
## Run with `godot --headless --path . --script res://tools/generate_ui_frame.gd`.

const SOURCE := "res://assets/standard/ui/levelsMenu.png"
const OUTPUT := "res://assets/standard/ui/onlineFrame.png"
## The "CHOOSE LEVEL" title and the "MAIN MENU" entry of levelsMenu.png are
## text, so their areas are cleared back to the blank background.
const TITLE_TOP := 115
const TITLE_BOTTOM := 150
const TITLE_CLEAR := Rect2i(190, 120, 260, 35)
const MAIN_MENU_CLEAR := Rect2i(220, 395, 200, 32)
## Inner border of the content area (outline + light inner line, like the
## two-tone ink of the menu labels). The card sits under the logo and above
## the bottom strip (flag, copyright, Headstrong logo start at y ~ 435), so
## status lines inside the frame never overlap the baked bottom art.
const BORDER_RECT := Rect2i(22, 118, 596, 310)
const BORDER_INK := Color8(0, 0, 0)
const BORDER_LIGHT := Color8(159, 159, 159)

func _initialize() -> void:
	var source := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	if source == null:
		printerr("cannot load %s" % SOURCE)
		quit(1)
		return
	source.convert(Image.FORMAT_RGBA8)
	var frame := Image.create_empty(640, 480, false, Image.FORMAT_RGBA8)
	frame.fill(Color(1, 1, 1, 1))
	# Logo and bottom strip (flag, copyright line, Headstrong logo) copied from
	# the original menu art; the middle band becomes the blank content area.
	frame.blit_rect(source, Rect2i(0, 0, 640, TITLE_TOP), Vector2i(0, 0))
	frame.blit_rect(source, Rect2i(0, TITLE_BOTTOM, 640, 480 - TITLE_BOTTOM),
			Vector2i(0, TITLE_BOTTOM))
	_clear(frame, TITLE_CLEAR)
	_clear(frame, MAIN_MENU_CLEAR)
	# Outline + light inner line.
	_draw_outline(frame, BORDER_RECT.grow(1), BORDER_LIGHT)
	_draw_outline(frame, BORDER_RECT, BORDER_INK)
	var err := frame.save_png(ProjectSettings.globalize_path(OUTPUT))
	if err != OK:
		printerr("cannot write %s (%d)" % [OUTPUT, err])
		quit(1)
		return
	print("wrote %s" % OUTPUT)
	quit(0)

func _clear(image: Image, rect: Rect2i) -> void:
	image.fill_rect(rect, Color(1, 1, 1, 1))

func _draw_outline(image: Image, rect: Rect2i, color: Color) -> void:
	var x0 := rect.position.x
	var y0 := rect.position.y
	var x1 := rect.position.x + rect.size.x - 1
	var y1 := rect.position.y + rect.size.y - 1
	for x in range(x0, x1 + 1):
		image.set_pixel(x, y0, color)
		image.set_pixel(x, y1, color)
	for y in range(y0, y1 + 1):
		image.set_pixel(x0, y, color)
		image.set_pixel(x1, y, color)
