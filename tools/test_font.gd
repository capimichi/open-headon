extends Node

## Headless regression for the original bitmap font (FUN_0040a540).
##
## The glyph table lives at 0x420170 in Head-On.exe: four bytes per ASCII code
## (srcX, srcY, width-1, height-1). The blitter skips pixels equal to the
## sheet's first byte and replaces 0xcc/0xcd with the two caller colours; the
## port sheet keeps those two entries as (48,48,255) and (52,52,255). Arena
## text uses scale 1, spacing 1 and colours 200/192 (#eeb300 / #00382f).

var failures := 0

func _ready() -> void:
	await get_tree().process_frame
	await _run()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		print("  FAIL: " + message)
		failures += 1

func _run() -> void:
	print("Bitmap font")
	_check(BitmapText.GLYPHS.size() == BitmapText.LAST_CODE - BitmapText.FIRST_CODE + 1,
		"glyph table covers ASCII 32..126")
	_check(BitmapText.GLYPHS["A".unicode_at(0) - BitmapText.FIRST_CODE] == Rect2i(0, 195, 5, 8),
		"'A' is 5x8 at (0,195)")
	_check(BitmapText.GLYPHS["0".unicode_at(0) - BitmapText.FIRST_CODE] == Rect2i(0, 214, 4, 8),
		"'0' is 4x8 at (0,214)")
	_check(BitmapText.GLYPHS[" ".unicode_at(0) - BitmapText.FIRST_CODE] == Rect2i(149, 195, 4, 10),
		"space is 4x10 at (149,195)")
	_check(BitmapText.GLYPHS["!".unicode_at(0) - BitmapText.FIRST_CODE] == Rect2i(46, 222, 2, 8),
		"'!' is 2x8 at (46,222)")
	_check(BitmapText.GLYPHS["#".unicode_at(0) - BitmapText.FIRST_CODE] == BitmapText.BLOCK_GLYPH,
		"unsupported characters fall back to the transparent block glyph")

	# G5 E5 T4 space4 M6 E5 !2 = 31 px, plus six 1 px gaps.
	_check(BitmapText.measure_text_width("GET ME!", 1, 1) == 37,
		"GET ME! measures 37 px at scale 1 / spacing 1")
	_check(BitmapText.measure_text_width("GET ME!", 2, 2) == 74,
		"scale and spacing are per glyph")
	_check(BitmapText.measure_text_height("GET", 1) == 8, "uppercase glyphs are 8 px tall")
	_check(BitmapText.measure_text_height("A B", 1) == 10, "the space glyph is 10 rows tall")

	# The recoloured atlas keeps the sheet's alpha; font pixels become the
	# caller's two colours.
	BitmapText.clear_atlas_cache()
	var primary := Color8(0xee, 0xb3, 0x00)
	var secondary := Color8(0x00, 0x38, 0x2f)
	var atlas := BitmapText.get_atlas(primary, secondary)
	var image := atlas.get_image()
	image.convert(Image.FORMAT_RGBA8)
	_check(image.get_pixel(32, 195) == primary, "0xcc font pixels become the primary colour")
	_check(image.get_pixel(47, 223) == secondary, "0xcd font pixels become the secondary colour")
	_check(image.get_pixel(149, 195).a8 == 0, "background pixels stay transparent")
	var again := BitmapText.get_atlas(primary, secondary)
	_check(again == atlas, "atlas is cached per colour pair")
	_check(BitmapText.get_atlas(Color8(255, 255, 255), Color8(0, 0, 0)) != atlas,
		"a different colour pair builds a new atlas")

	var label := BitmapText.new()
	label.text = "GET ME!"
	label.spacing = 1
	add_child(label)
	await get_tree().process_frame
	_check(label.glyph_rect("M".unicode_at(0)) == Rect2i(58, 195, 6, 8), "instance lookup matches the table")
	_check(label.glyph_rect(0x7f) == BitmapText.BLOCK_GLYPH, "codes outside the table use the block glyph")
	label.free()
