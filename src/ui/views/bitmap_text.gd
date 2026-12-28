class_name BitmapText
extends Node2D

## Original bitmap font renderer (FUN_0040a540).
##
## The glyphs live in gameData/gfx/sprites.bear (192x320, here
## assets/standard/combat/sprites.png): uppercase at y=195, lowercase at y=204, digits
## at y=214, punctuation at y=222. The glyph table is at 0x420170 in
## Head-On.exe: four bytes per ASCII code (srcX, srcY, width-1, height-1).
##
## FUN_0040a540 skips sheet pixels equal to the first byte (the transparent
## key), replaces the sheet's 0xcc pixels with param_5 and its 0xcd pixels
## with param_6, then blits each source pixel as a scale x scale block with
## `spacing` pixels between glyphs. Arena calls use scale 1, spacing 1 and
## colours 200/192, i.e. frames640.bear palette entries #eeb300 and #00382f.
## In the port sheet those two font entries are (48,48,255) and (52,52,255).

const SHEET: Texture2D = preload("res://assets/standard/combat/sprites.png")

## Sheet colours standing for the original palette entries 0xcc / 0xcd.
const GLYPH_PRIMARY_SOURCE: Color = Color8(48, 48, 255)
const GLYPH_SECONDARY_SOURCE: Color = Color8(52, 52, 255)

const FIRST_CODE: int = 32
const LAST_CODE: int = 126
## Fallback entry used by the original table for unsupported characters: an
## 11x11 transparent block at (150,195), so the character draws nothing.
const BLOCK_GLYPH: Rect2i = Rect2i(150, 195, 11, 11)

## Glyph table at 0x420170, indexed by char code minus FIRST_CODE.
const GLYPHS: Array[Rect2i] = [
	Rect2i(149, 195, 4, 10),  # space
	Rect2i(46, 222, 2, 8),  # !
	Rect2i(40, 222, 4, 3),  # "
	Rect2i(150, 195, 11, 11),  # #
	Rect2i(150, 195, 11, 11),  # $
	Rect2i(150, 195, 11, 11),  # %
	Rect2i(150, 195, 11, 11),  # &
	Rect2i(44, 222, 2, 3),  # '
	Rect2i(16, 222, 3, 8),  # (
	Rect2i(19, 222, 3, 8),  # )
	Rect2i(150, 195, 11, 11),  # *
	Rect2i(28, 222, 4, 7),  # +
	Rect2i(22, 222, 2, 9),  # ,
	Rect2i(32, 222, 4, 6),  # -
	Rect2i(24, 222, 2, 8),  # .
	Rect2i(53, 222, 4, 8),  # /
	Rect2i(0, 214, 4, 8),  # 0
	Rect2i(4, 214, 4, 8),  # 1
	Rect2i(8, 214, 4, 8),  # 2
	Rect2i(12, 214, 4, 8),  # 3
	Rect2i(16, 214, 4, 8),  # 4
	Rect2i(20, 214, 4, 8),  # 5
	Rect2i(24, 214, 4, 8),  # 6
	Rect2i(28, 214, 4, 8),  # 7
	Rect2i(32, 214, 4, 8),  # 8
	Rect2i(36, 214, 4, 8),  # 9
	Rect2i(26, 222, 2, 7),  # :
	Rect2i(150, 195, 11, 11),  # ;
	Rect2i(150, 195, 11, 11),  # <
	Rect2i(36, 222, 4, 7),  # =
	Rect2i(150, 195, 11, 11),  # >
	Rect2i(48, 222, 5, 8),  # ?
	Rect2i(8, 222, 8, 8),  # @
	Rect2i(0, 195, 5, 8),  # A
	Rect2i(5, 195, 6, 8),  # B
	Rect2i(11, 195, 4, 8),  # C
	Rect2i(15, 195, 6, 8),  # D
	Rect2i(21, 195, 5, 8),  # E
	Rect2i(26, 195, 4, 8),  # F
	Rect2i(30, 195, 5, 8),  # G
	Rect2i(35, 195, 5, 8),  # H
	Rect2i(40, 195, 4, 8),  # I
	Rect2i(44, 195, 5, 8),  # J
	Rect2i(49, 195, 5, 8),  # K
	Rect2i(54, 195, 4, 8),  # L
	Rect2i(58, 195, 6, 8),  # M
	Rect2i(64, 195, 5, 8),  # N
	Rect2i(69, 195, 5, 8),  # O
	Rect2i(74, 195, 5, 8),  # P
	Rect2i(79, 195, 6, 9),  # Q
	Rect2i(85, 195, 5, 8),  # R
	Rect2i(90, 195, 5, 8),  # S
	Rect2i(95, 195, 4, 8),  # T
	Rect2i(99, 195, 5, 8),  # U
	Rect2i(104, 195, 5, 8),  # V
	Rect2i(109, 195, 6, 8),  # W
	Rect2i(115, 195, 6, 8),  # X
	Rect2i(121, 195, 5, 8),  # Y
	Rect2i(126, 195, 5, 8),  # Z
	Rect2i(16, 222, 3, 8),  # [
	Rect2i(150, 195, 11, 11),  # backslash
	Rect2i(19, 222, 3, 8),  # ]
	Rect2i(57, 222, 8, 8),  # ^
	Rect2i(150, 195, 11, 11),  # _
	Rect2i(150, 195, 11, 11),  # `
	Rect2i(0, 204, 4, 8),  # a
	Rect2i(4, 204, 4, 8),  # b
	Rect2i(8, 204, 3, 8),  # c
	Rect2i(11, 204, 4, 8),  # d
	Rect2i(15, 204, 4, 8),  # e
	Rect2i(19, 204, 3, 8),  # f
	Rect2i(22, 204, 4, 10),  # g
	Rect2i(26, 204, 4, 8),  # h
	Rect2i(30, 204, 2, 8),  # i
	Rect2i(32, 204, 3, 9),  # j
	Rect2i(35, 204, 5, 8),  # k
	Rect2i(40, 204, 2, 8),  # l
	Rect2i(42, 204, 6, 8),  # m
	Rect2i(48, 204, 4, 8),  # n
	Rect2i(52, 204, 4, 8),  # o
	Rect2i(56, 204, 4, 10),  # p
	Rect2i(60, 204, 5, 10),  # q
	Rect2i(65, 204, 3, 8),  # r
	Rect2i(68, 204, 3, 8),  # s
	Rect2i(71, 204, 3, 8),  # t
	Rect2i(74, 204, 4, 8),  # u
	Rect2i(78, 204, 4, 8),  # v
	Rect2i(82, 204, 6, 8),  # w
	Rect2i(88, 204, 4, 8),  # x
	Rect2i(92, 204, 4, 10),  # y
	Rect2i(96, 204, 5, 8),  # z
	Rect2i(150, 195, 11, 11),  # {
	Rect2i(150, 195, 11, 11),  # |
	Rect2i(150, 195, 11, 11),  # }
	Rect2i(150, 195, 11, 11),  # ~
]

static var _atlas_cache: Dictionary = {}

@export var text: String = "":
	set(value):
		text = value
		queue_redraw()

## FUN_0040a540 param_5: replaces sheet colour 0xcc (arena: palette 200).
@export var primary_color: Color = Color8(0xee, 0xb3, 0x00):
	set(value):
		primary_color = value
		queue_redraw()

## FUN_0040a540 param_6: replaces sheet colour 0xcd (arena: palette 192).
@export var secondary_color: Color = Color8(0x00, 0x38, 0x2f):
	set(value):
		secondary_color = value
		queue_redraw()

## FUN_0040a540 param_3: each source pixel becomes scale x scale pixels.
@export_range(1, 8) var pixel_scale: int = 1:
	set(value):
		pixel_scale = maxi(1, value)
		queue_redraw()

## FUN_0040a540 param_4: blank columns after each glyph.
@export_range(0, 16) var spacing: int = 1:
	set(value):
		spacing = maxi(0, value)
		queue_redraw()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	var atlas := get_atlas(primary_color, secondary_color)
	var pen := Vector2.ZERO
	for i in range(text.length()):
		var glyph := glyph_rect(text.unicode_at(i))
		var size := Vector2(glyph.size) * pixel_scale
		draw_texture_rect_region(atlas, Rect2(pen, size), Rect2(glyph))
		pen.x += size.x + spacing

func glyph_rect(code: int) -> Rect2i:
	if code < FIRST_CODE or code > LAST_CODE:
		return BLOCK_GLYPH
	return GLYPHS[code - FIRST_CODE]

## Visual width in pixels, excluding the trailing inter-glyph spacing that the
## original blitter still adds to the pen.
static func measure_text_width(value: String, scale: int = 1, gap: int = 1) -> int:
	var total := 0
	for i in range(value.length()):
		total += _glyph_for(value.unicode_at(i)).size.x * scale
	if value.length() > 1:
		total += gap * (value.length() - 1)
	return total

static func measure_text_height(value: String, scale: int = 1) -> int:
	var tallest := 0
	for i in range(value.length()):
		tallest = maxi(tallest, _glyph_for(value.unicode_at(i)).size.y)
	return tallest * scale

static func _glyph_for(code: int) -> Rect2i:
	if code < FIRST_CODE or code > LAST_CODE:
		return BLOCK_GLYPH
	return GLYPHS[code - FIRST_CODE]

## Recoloured copy of the sheet, cached per colour pair: the original blitter
## substitutes the two font palette entries while copying, so every glyph keeps
## its two-tone look (main colour + shadow/outline).
static func get_atlas(primary: Color, secondary: Color) -> Texture2D:
	var key := "%s|%s" % [primary.to_html(), secondary.to_html()]
	if _atlas_cache.has(key):
		return _atlas_cache[key]

	var image := SHEET.get_image()
	if image == null:
		return SHEET
	image = image.duplicate()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)

	var primary_source := GLYPH_PRIMARY_SOURCE
	var secondary_source := GLYPH_SECONDARY_SOURCE
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var pixel := image.get_pixel(x, y)
			if pixel.a8 == 0:
				continue
			if pixel.r8 == primary_source.r8 and pixel.g8 == primary_source.g8 \
					and pixel.b8 == primary_source.b8:
				image.set_pixel(x, y, primary)
			elif pixel.r8 == secondary_source.r8 and pixel.g8 == secondary_source.g8 \
					and pixel.b8 == secondary_source.b8:
				image.set_pixel(x, y, secondary)

	var texture := ImageTexture.create_from_image(image)
	_atlas_cache[key] = texture
	return texture

## Test helper: drop the cached atlases (they depend on the sheet image).
static func clear_atlas_cache() -> void:
	_atlas_cache.clear()
