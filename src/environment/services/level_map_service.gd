class_name LevelMapService
extends RefCounted

## Logical level map (the original game's collision/water/foreground source).
##
## The original binary samples the ship's 24x24 sprite mask against `levelmNN.bear`
## (see FUN_0040b820). Codes:
##   0x00 empty, 0x01 water, 0x40 foreground, 0x41 water/waterfall,
##   0x80 solid, 0x81-0x83 platform, 0x84 reactive, 0xf0/0xf1 ship markers.
##
## The decoded PNGs use an identity grayscale palette, so an L8 conversion
## preserves the original byte codes exactly.

const CODE_EMPTY: int = 0x00
const CODE_WATER: int = 0x01
const CODE_FOREGROUND: int = 0x40
const CODE_WATERFALL: int = 0x41
const CODE_SOLID: int = 0x80
const CODE_PLATFORM_A: int = 0x81
const CODE_PLATFORM_B: int = 0x82
const CODE_PLATFORM_C: int = 0x83
const CODE_REACTIVE: int = 0x84
const CODE_SHIP_MARKER_1: int = 0xf0
const CODE_SHIP_MARKER_2: int = 0xf1

## FUN_00405ab0 tests "0x32 < counter" after an increment, so the blast fires
## on the 51st bullet that hits 0x84 material.
const REACTIVE_HITS_TO_EXPLODE: int = 51

var level_id: int = 0
var width: int = 0
var height: int = 0
var codes: PackedByteArray = PackedByteArray()

## Global counter, as in the original (DAT_00468700): 50 hits anywhere on
## reactive material trigger one explosion.
var reactive_hits: int = 0

static func load_for_level(new_level_id: int) -> LevelMapService:
	var path := "res://assets/standard/environment/levelm%02d.png" % new_level_id
	if not ResourceLoader.exists(path):
		push_error("LevelMapService: missing map " + path)
		return null

	var texture := load(path) as Texture2D
	if texture == null:
		push_error("LevelMapService: cannot load " + path)
		return null

	var image := texture.get_image()
	if image == null:
		push_error("LevelMapService: no image in " + path)
		return null
	image.convert(Image.FORMAT_L8)

	var map := LevelMapService.new()
	map.level_id = new_level_id
	map.width = image.get_width()
	map.height = image.get_height()
	map.codes = image.get_data()
	return map

func code_at(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= width or y >= height:
		return CODE_SOLID
	return codes[y * width + x]

func code_at_pos(pos: Vector2) -> int:
	return code_at(int(floor(pos.x)), int(floor(pos.y)))

static func is_solid_code(code: int) -> bool:
	return code >= CODE_SOLID and code <= CODE_REACTIVE

static func is_platform_code(code: int) -> bool:
	return code >= CODE_PLATFORM_A and code <= CODE_PLATFORM_C

static func is_water_code(code: int) -> bool:
	return code == CODE_WATER or code == CODE_WATERFALL

static func is_foreground_code(code: int) -> bool:
	return code == CODE_FOREGROUND

static func is_reactive_code(code: int) -> bool:
	return code == CODE_REACTIVE

func is_solid_at(x: int, y: int) -> bool:
	return is_solid_code(code_at(x, y))

func is_solid_at_pos(pos: Vector2) -> bool:
	return is_solid_at(int(floor(pos.x)), int(floor(pos.y)))

func is_water_at_pos(pos: Vector2) -> bool:
	return is_water_code(code_at_pos(pos))

func is_platform_at(x: int, y: int) -> bool:
	return is_platform_code(code_at(x, y))

## Finds platform clusters from the 0x81-0x83 runs, as the original does.
## Returns dictionaries with x_start/x_end of the top landing row, y, height.
func find_platforms() -> Array:
	var runs_by_row: Dictionary = {}
	for y in range(height):
		var x := 0
		while x < width:
			if is_platform_code(code_at(x, y)):
				var x0 := x
				while x < width and is_platform_code(code_at(x, y)):
					x += 1
				if x - x0 >= 6:
					if not runs_by_row.has(y):
						runs_by_row[y] = []
					runs_by_row[y].append(Vector2i(x0, x - 1))
			else:
				x += 1

	var groups: Array = []
	for y in runs_by_row.keys():
		for run in runs_by_row[y]:
			var matched := -1
			for i in range(groups.size()):
				var g: Dictionary = groups[i]
				if y - int(g["y_end"]) > 2:
					continue
				if int(run.x) <= int(g["x_end"]) + 1 and int(run.y) >= int(g["x_start"]) - 1:
					matched = i
					break
			if matched >= 0:
				var g: Dictionary = groups[matched]
				g["y_end"] = y
				g["x_start"] = mini(int(g["x_start"]), int(run.x))
				g["x_end"] = maxi(int(g["x_end"]), int(run.y))
			else:
				groups.append({
					"y_start": y,
					"y_end": y,
					"x_start": int(run.x),
					"x_end": int(run.y),
					"top_x_start": int(run.x),
					"top_x_end": int(run.y),
				})

	# Use the top landing row for docking bounds, per the original scan.
	for g in groups:
		var top_y := int(g["y_start"])
		var top_run: Variant = _first_platform_run(top_y, int(g["x_start"]), int(g["x_end"]))
		if top_run != null:
			g["x_start"] = int(top_run.x)
			g["x_end"] = int(top_run.y)
		g["y"] = top_y
		g["height"] = int(g["y_end"]) - top_y + 1
		g.erase("top_x_start")
		g.erase("top_x_end")

	return groups

func _first_platform_run(y: int, from_x: int, to_x: int) -> Variant:
	var x := maxi(0, from_x)
	while x <= mini(width - 1, to_x):
		if is_platform_at(x, y):
			var x0 := x
			while x <= mini(width - 1, to_x) and is_platform_at(x, y):
				x += 1
			return Vector2i(x0, x - 1)
		x += 1
	return null

## Returns the top row of the platform under (x, y), or -1 if none.
func platform_top_below(x: int, y: int, max_depth: int = 14) -> int:
	for dy in range(0, max_depth + 1):
		if is_platform_at(x, y + dy):
			var top := y + dy
			while is_platform_at(x, top - 1):
				top -= 1
			return top
	return -1

func is_free_rect(x: int, y: int, w: int, h: int) -> bool:
	if x < 0 or y < 0 or x + w > width or y + h > height:
		return false
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if code_at(xx, yy) != CODE_EMPTY:
				return false
	return true

## Picks a free rectangle of the requested size, or null if none was found.
func find_free_spot(w: int, h: int, attempts: int = 400) -> Variant:
	for _i in range(attempts):
		var x := randi_range(0, maxi(0, width - w))
		var y := randi_range(0, maxi(0, height - h))
		if is_free_rect(x, y, w, h):
			return Vector2(x + w * 0.5, y + h * 0.5)
	return null

## Registers one bullet impact on 0x84 material. Returns true on the 50th hit.
func register_reactive_hit(_pos: Vector2) -> bool:
	reactive_hits += 1
	if reactive_hits >= REACTIVE_HITS_TO_EXPLODE:
		reactive_hits = 0
		return true
	return false

## Builds a foreground sprite image: the visual level art is kept only where
## the logical map marks 0x40 (foreground), so it can be drawn over the ships.
func create_foreground_texture(visual_path: String) -> Texture2D:
	var texture := load(visual_path) as Texture2D
	if texture == null:
		return null
	var visual := texture.get_image()
	if visual == null:
		return null
	visual.convert(Image.FORMAT_RGBA8)
	if visual.get_width() != width or visual.get_height() != height:
		push_warning("LevelMapService: visual/map size mismatch for " + visual_path)
		return null

	var mask_bytes := PackedByteArray()
	mask_bytes.resize(codes.size() * 2)
	for i in range(codes.size()):
		# LA8: luminance + alpha. blit_rect_mask uses the alpha channel, so a
		# plain L8 mask (which always reports alpha 1.0) would copy every pixel.
		mask_bytes[i * 2] = 255
		mask_bytes[i * 2 + 1] = 255 if codes[i] == CODE_FOREGROUND else 0

	var mask := Image.create_from_data(width, height, false, Image.FORMAT_LA8, mask_bytes)
	var foreground := Image.create(width, height, false, Image.FORMAT_RGBA8)
	foreground.fill(Color(0, 0, 0, 0))
	foreground.blit_rect_mask(visual, mask, Rect2i(0, 0, width, height), Vector2i.ZERO)
	return ImageTexture.create_from_image(foreground)

