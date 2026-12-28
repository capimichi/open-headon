class_name FractalLevelGenerator
extends RefCounted

## Level 09 "Fractal Frenzy" map generator, ported from the original binary.
##
## Original entry points:
##   FUN_00410cf0  growLevel: border seeds, 145 growth rounds, flood fill,
##                 visual conversion.
##   FUN_004118a0  fractal detail dots (250000 iterations).
##   FUN_004108b0  makeminiLevel (128x128 region grid used to place platforms).
##   FUN_00410ab0  mini-grid flood fill.
##   FUN_00411110  placePlatforms (3 platforms).
##   FUN_00411560  platform support painter.
##
## PRNG: FUN_004086f0 (seed -= ror32(seed, 7), masked), and FUN_0040b580 for
## inclusive ranges (mask + rejection). Both are reproduced locally because the
## growth loop runs ~2.6 million draws and method-call overhead matters.
##
## The collision/visual bytes use the global palette loaded with the bezel
## frame at index 0xC0 (frames640/framev640/frameh640):
##   0xCD black (air), 0xF9 brown (solid), 0xDF dark blue (detail dots),
##   0xE3..0xE7 light greys (platform rows), 0xE4..0xEE greys (supports).

const ITERATIONS: int = 145
const MAX_SEEDS: int = 200000
## FUN_004117a0 aborts when its 1M-entry queue overflows.
const MAX_FLOOD_STACK: int = 1000000
const DETAIL_ITERATIONS: int = 250000

const CODE_WATER: int = 0x01
const CODE_SOLID: int = 0x80
const CODE_PLATFORM: int = 0x81
const CODE_EMPTY: int = 0x00

const VISUAL_AIR: int = 0xCD
const VISUAL_SOLID: int = 0xF9
const VISUAL_DETAIL: int = 0xDF
const VISUAL_PLATFORM_BASE: int = 0xE3

## Palette of the bezel frames, indices 0xC0..0xFF, as 0xRRGGBB.
const FRAME_RGB: Array[int] = [
	0x00382f, 0x00c0a0, 0x006050, 0x00ff00,
	0x93ff00, 0xb8ff00, 0xeeff00, 0xeed900,
	0xeeb300, 0xee8a00, 0xee6000, 0xff0000,
	0xffffff, 0x000000, 0x000000, 0x000000,
	0x0000ff, 0x0000f5, 0x0000eb, 0x0000e1,
	0x0000d7, 0x0000cd, 0x0000c3, 0x0000b9,
	0x0000af, 0x0000a5, 0x00009b, 0x000091,
	0x000087, 0x00007d, 0x000073, 0x000069,
	0xffffff, 0xf2f2f2, 0xe4e4e4, 0xd7d7d7,
	0xcacaca, 0xbcbcbc, 0xafafaf, 0xa2a2a2,
	0x949494, 0x878787, 0x7a7a7a, 0x6c6c6c,
	0x5f5f5f, 0x525252, 0x444444, 0x373737,
	0xffff00, 0xf5ee00, 0xecdd00, 0xe2cc00,
	0xd8bb00, 0xceaa00, 0xc59900, 0xbb8800,
	0xb17700, 0xa76600, 0x9e5500, 0x944400,
	0x8a3300, 0x802200, 0x771100, 0x6d0000,
]

var seed_value: int = PrngService.DEFAULT_SEED
var width: int = 0
var height: int = 0
## Logic codes: 0 empty, 1 water, 0x80 solid, 0x81 platform.
var logic: PackedByteArray = PackedByteArray()
## Visual palette indices (0xCD / 0xF9 / 0xDF / 0xE3..).
var visual: PackedByteArray = PackedByteArray()
## Placement origins (top-left of each 64x5 platform block), in PRNG order.
var platforms: Array[Vector2i] = []
## Number of growth/flood/detail statistics, handy for tests.
var stats: Dictionary = {}

var _state: int = PrngService.DEFAULT_SEED
var _generated: bool = false

func _init(p_seed: int = PrngService.DEFAULT_SEED) -> void:
	seed_value = PrngService.DEFAULT_SEED if p_seed == 0 else p_seed
	_state = seed_value

func generate() -> void:
	var started := Time.get_ticks_msec()
	_state = seed_value
	# FUN_0040b580(640) + 832 and FUN_0040b580(480) + 624.
	width = _next_inclusive(640) + 832
	height = _next_inclusive(480) + 624
	logic = PackedByteArray()
	logic.resize(width * height)
	visual = PackedByteArray()
	visual.resize(width * height)

	var growth := _grow()
	stats["extra_seeds"] = growth["extra_seeds"]
	stats["initial_seeds"] = growth["initial_seeds"]
	stats["growth_draws"] = growth["draws"]
	stats["components"] = _flood_pass()
	_fill_visual()
	stats["detail_dots"] = _detail_pass()
	_place_platforms(3)
	stats["platforms"] = platforms.size()
	_generated = true
	stats["elapsed_ms"] = Time.get_ticks_msec() - started

func is_generated() -> bool:
	return _generated

# --- PRNG -------------------------------------------------------------------

func _next_u32() -> int:
	var ror := ((_state >> 7) | ((_state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
	_state = (_state - ror) & 0xFFFFFFFF
	return _state

## FUN_0040b580: uniform integer in [0, n] via a bit mask and rejection.
func _next_inclusive(n: int) -> int:
	var mask := 0
	var v := n
	while v != 0:
		mask |= v
		v >>= 1
	while true:
		var r := _next_u32() & mask
		if r <= n:
			return r
	return 0

# --- Growth (FUN_00410cf0) --------------------------------------------------

func _grow() -> Dictionary:
	var w := width
	var h := height
	var map := logic
	var seed_x := PackedInt32Array()
	var seed_y := PackedInt32Array()
	# 10-pixel border: rows x=0..W-1 at y=0..9 and y=H-1..H-10, then the same
	# for columns. The original appends both mirrored entries per iteration.
	for y in range(10):
		var far_y := h - 1 - y
		for x in range(w):
			seed_x.append(x)
			seed_y.append(y)
			seed_x.append(x)
			seed_y.append(far_y)
	for x in range(10):
		var far_x := w - 1 - x
		for y in range(h):
			seed_x.append(x)
			seed_y.append(y)
			seed_x.append(far_x)
			seed_y.append(y)

	# Random extra seeds: FUN_0040b580(W) and FUN_0040b580(H), which may land
	# exactly on W/H; the growth bounds check drops them but they still draw.
	var extra_seeds := _next_inclusive(20) + 20
	for _i in range(extra_seeds):
		var sx := _next_inclusive(w)
		var sy := _next_inclusive(h)
		seed_x.append(sx)
		seed_y.append(sy)

	var count := seed_x.size()
	var initial_seeds := count
	var draws := 0
	var state := _state

	for _iteration in range(ITERATIONS):
		if count <= 0:
			break
		var snapshot := count
		for s in range(snapshot):
			var x := seed_x[s]
			var y := seed_y[s]
			if x >= 0 and x < w and y >= 0 and y < h:
				map[y * w + x] = CODE_WATER

			# 3x3 neighbourhood in (dy, dx) order; every neighbour consumes
			# one draw, and expansion only happens when the byte is > 0xBE.
			var ror := ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and x > 0 and y > 0 and map[(y - 1) * w + x - 1] != CODE_WATER:
				map[(y - 1) * w + x - 1] = CODE_WATER
				seed_x.append(x - 1)
				seed_y.append(y - 1)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and y > 0 and map[(y - 1) * w + x] != CODE_WATER:
				map[(y - 1) * w + x] = CODE_WATER
				seed_x.append(x)
				seed_y.append(y - 1)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and x < w - 1 and y > 0 and map[(y - 1) * w + x + 1] != CODE_WATER:
				map[(y - 1) * w + x + 1] = CODE_WATER
				seed_x.append(x + 1)
				seed_y.append(y - 1)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and x > 0 and map[y * w + x - 1] != CODE_WATER:
				map[y * w + x - 1] = CODE_WATER
				seed_x.append(x - 1)
				seed_y.append(y)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and map[y * w + x] != CODE_WATER:
				map[y * w + x] = CODE_WATER
				seed_x.append(x)
				seed_y.append(y)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and x < w - 1 and map[y * w + x + 1] != CODE_WATER:
				map[y * w + x + 1] = CODE_WATER
				seed_x.append(x + 1)
				seed_y.append(y)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and x > 0 and y < h - 1 and map[(y + 1) * w + x - 1] != CODE_WATER:
				map[(y + 1) * w + x - 1] = CODE_WATER
				seed_x.append(x - 1)
				seed_y.append(y + 1)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and y < h - 1 and map[(y + 1) * w + x] != CODE_WATER:
				map[(y + 1) * w + x] = CODE_WATER
				seed_x.append(x)
				seed_y.append(y + 1)

			ror = ((state >> 7) | ((state << 25) & 0xFFFFFFFF)) & 0xFFFFFFFF
			state = (state - ror) & 0xFFFFFFFF
			draws += 1
			if (state & 0xFF) > 0xBE and x < w - 1 and y < h - 1 and map[(y + 1) * w + x + 1] != CODE_WATER:
				map[(y + 1) * w + x + 1] = CODE_WATER
				seed_x.append(x + 1)
				seed_y.append(y + 1)

			# Processed seeds are tagged and dropped by the compaction.
			seed_x[s] = -1

		count = seed_x.size()
		if count > MAX_SEEDS:
			count = MAX_SEEDS
		var survivors := 0
		for s in range(count):
			var sx := seed_x[s]
			if sx >= 0:
				seed_x[survivors] = sx
				seed_y[survivors] = seed_y[s]
				survivors += 1
		# Original quirk: the new active count is survivors - 1, so the last
		# surviving seed is dropped every round. The C code keeps an explicit
		# count and appends the next round at that index, overwriting the
		# dropped seed; the Packed arrays must be truncated to match, or the
		# stale tail would be counted as live seeds again.
		count = survivors - 1
		if count < 0:
			seed_x.clear()
			seed_y.clear()
			count = 0
		else:
			seed_x.resize(count)
			seed_y.resize(count)

	_state = state
	logic = map
	stats["growth_iterations"] = ITERATIONS
	return {"extra_seeds": extra_seeds, "initial_seeds": initial_seeds, "draws": draws}

# --- Flood fill (FUN_004117a0) ----------------------------------------------

## Converts every 8-connected water component to solid. The flood starts from
## each cell whose logic code is 1; the target is the value read at the start
## cell and only flat indices 0 < idx < W*H are touched, so the cell at (0,0)
## survives. If the component is smaller than 1500 cells the original floods it
## again with 0, erasing it (target is now the freshly written 0x80).
func _flood_pass() -> int:
	var w := width
	var wh := w * height
	var map := logic
	var stack := PackedInt32Array()
	stack.resize(wh)
	var components := 0
	for y in range(height):
		var row := y * w
		for x in range(w):
			if map[row + x] == CODE_WATER:
				components += 1
				var filled := _flood_from(map, stack, w, wh, row + x, CODE_SOLID)
				if filled < 0x5DC:
					_flood_from(map, stack, w, wh, row + x, CODE_EMPTY)
	logic = map
	return components

func _flood_from(map: PackedByteArray, stack: PackedInt32Array, w: int, wh: int,
		start: int, replacement: int) -> int:
	var target := map[start]
	stack[0] = start
	var sp := 1
	var filled := 0
	while sp > 0:
		sp -= 1
		var cell := stack[sp]
		var base := cell - w - 1
		for _row in range(3):
			var idx := base
			for _col in range(3):
				# The original only checks 0 < idx < W*H, with no row-wrap
				# protection; the solid border keeps that from leaking.
				if idx > 0 and idx < wh and map[idx] == target:
					map[idx] = replacement
					stack[sp] = idx
					sp += 1
					filled += 1
				idx += 1
			base += w
		if sp > MAX_FLOOD_STACK:
			return -1
	return filled

# --- Visual conversion and detail pass --------------------------------------

## FUN_00410cf0 final loop: solid cells become 0xF9, everything else 0xCD.
func _fill_visual() -> void:
	for i in range(logic.size()):
		if logic[i] == CODE_SOLID:
			visual[i] = VISUAL_SOLID
		else:
			visual[i] = VISUAL_AIR

## FUN_004118a0: a chaotic map painted as 0xDF dots on empty cells.
## The original keeps A/B in float32 locals and feeds the extended-precision
## results to ftol; we reproduce the float32 stores so the orbit stays close.
const F32_0_001: float = 0.0010000000474974513  # float32 0.001 at 0x420658

func _detail_pass() -> int:
	var rounder := PackedFloat32Array()
	rounder.resize(1)
	var a := _f32(float(_next_inclusive(200000)) * F32_0_001, rounder)
	var b := _f32(float(_next_inclusive(200000)) * F32_0_001, rounder)
	var c := _f32(float(_next_inclusive(200000)) * F32_0_001, rounder)
	var d := _f32(float(_next_inclusive(200000)) * F32_0_001, rounder)
	var e := _f32(float(_next_inclusive(200000)) * F32_0_001, rounder)
	var half_w := width / 2
	var half_h := height / 2
	var w := width
	var h := height
	var map := logic
	var vis := visual
	var dots := 0
	for _i in range(DETAIL_ITERATIONS):
		var mag := sqrt(abs(d * a - e))
		if a < 0.0:
			mag = -mag
		var new_a := b - mag
		var new_b := c - a
		var px := half_w + int(new_a)
		var py := half_h + int(new_b)
		if px > 0 and px < w and py > 0 and py < h and map[py * w + px] == 0:
			vis[py * w + px] = VISUAL_DETAIL
			dots += 1
		a = _f32(new_a, rounder)
		b = _f32(new_b, rounder)
	logic = map
	visual = vis
	return dots

## Rounds a double through a float32 slot, mirroring the original's fstp DWORD.
func _f32(value: float, rounder: PackedFloat32Array) -> float:
	rounder[0] = value
	return rounder[0]

# --- Platform placement (FUN_004108b0 / FUN_00410ab0 / FUN_00411110) ---------

## makeminiLevel: 128x128 grid (column-major, x*128+y) of 23x23 empty blocks,
## flood-filled into regions. Returns the region id of the largest one.
func _make_mini() -> Dictionary:
	var cols := width / 24
	var rows := height / 24
	var grid := PackedByteArray()
	grid.resize(128 * 128)
	for by in range(rows):
		for bx in range(cols):
			var any := false
			for yy in range(23):
				var base := (by * 24 + yy) * width + bx * 24
				for xx in range(23):
					if logic[base + xx] != 0:
						any = true
						break
				if any:
					break
			if any:
				grid[bx * 128 + by] = 0xFF
	for k in range(128):
		grid[k] = 0xFF
		grid[k + cols * 128] = 0xFF
		grid[k * 128] = 0xFF
		grid[k * 128 + rows] = 0xFF

	var best_size := 0
	# The original keeps mini height here if no region exists at all.
	var best_id := rows
	var fill_id := 1
	for y in range(1, rows - 1):
		for x in range(1, cols - 1):
			if grid[x * 128 + y] == 0:
				var size := _mini_flood(grid, x, y, fill_id)
				if best_size < size:
					best_size = size
					best_id = fill_id
				fill_id += 1
	return {"grid": grid, "cols": cols, "rows": rows, "region_id": best_id}

func _mini_flood(grid: PackedByteArray, sx: int, sy: int, fill: int) -> int:
	# Queue on a stack; borders are 0xFF so the fill stays inside.
	var queue: Array[int] = [sx * 128 + sy]
	grid[sx * 128 + sy] = fill
	var size := 1
	while not queue.is_empty():
		var cell: int = queue.pop_back()
		var cx := cell / 128
		var cy := cell % 128
		# Original quirk: the bounds test breaks out of the row loop, so for
		# cx == 1 the nx == cx and cx + 1 neighbours are not examined.
		for dy in range(-1, 2):
			var ny := cy + dy
			var nx := cx - 1
			for _dx in range(3):
				if nx < 1 or ny < 1:
					break
				var idx := nx * 128 + ny
				if grid[idx] == 0:
					grid[idx] = fill
					queue.append(idx)
					size += 1
				nx += 1
	return size

func _place_platforms(count: int) -> void:
	platforms.clear()
	var mini := _make_mini()
	var grid: PackedByteArray = mini["grid"]
	var region_id: int = mini["region_id"]
	var rand_attempts := 0
	var helper_attempts := 0
	var w := width
	var h := height

	while platforms.size() < count:
		var x := 0
		var y := 0
		# Candidate position inside the largest mini region.
		while true:
			x = _next_inclusive(w - 0x72) + 0x32
			y = _next_inclusive(h - 0x72) + 0x32
			rand_attempts += 1
			if rand_attempts > 1000:
				break
			if grid[(y - 32) / 24 + ((x + 32) / 24) * 128] == region_id:
				break

		# Require a completely empty 64x64 square.
		var retry := true
		while retry:
			retry = false
			for dy in range(64):
				var base := (y + dy) * w + x
				for dx in range(64):
					if logic[base + dx] != 0:
						retry = true
						break
				if retry:
					break
			helper_attempts += 1
			if helper_attempts > 3000:
				return
			if retry:
				# Back to candidate selection (LAB_00411177).
				break

		if retry:
			continue

		# Move down to the first row containing solid ground.
		while true:
			var has_solid := false
			var base := y * w + x
			for dx in range(64):
				if logic[base + dx] == CODE_SOLID:
					has_solid = true
					break
			if has_solid:
				break
			y += 1
			helper_attempts += 1
			if helper_attempts > 3000 or y > h - 12:
				return

		# Distance check: only the most recently placed platform counts.
		if not platforms.is_empty():
			var last := platforms[platforms.size() - 1]
			var dxp := x - last.x
			var dyp := y - last.y
			var dist := sqrt(float(dxp * dxp + dyp * dyp))
			if int(dist) < 0x96:
				continue

		_paint_platform(x, y)
		platforms.append(Vector2i(x, y))
		helper_attempts = 0

func _paint_platform(x: int, y: int) -> void:
	var w := width
	var map := logic
	var vis := visual
	for row in range(5):
		var base := (y + row) * w + x
		for c in range(64):
			map[base + c] = CODE_PLATFORM
			vis[base + c] = VISUAL_PLATFORM_BASE + row

	# Count non-empty cells on the row below in three 21-wide strips:
	# left (x..x+20), middle (x+21..x+41), right (x+42..x+62).
	var below := (y + 5) * w + x
	var left := 0
	var middle := 0
	var right := 0
	for i in range(21):
		if map[below + i] != 0:
			left += 1
		if map[below + 21 + i] != 0:
			middle += 1
		if map[below + 42 + i] != 0:
			right += 1

	var row_y := y + 5
	var probe_left := _paint_support(map, vis, w, x + 12, row_y, 0, false)
	var probe_right := _paint_support(map, vis, w, x + 52, row_y, 0, false)
	var probe_left_dir := _paint_support(map, vis, w, x + 32, row_y, -1, false)
	var probe_right_dir := _paint_support(map, vis, w, x + 32, row_y, 1, false)

	if probe_left < 0x20:
		left = _paint_support(map, vis, w, x + 12, row_y, 0, true)
	if probe_right < 0x20:
		right = _paint_support(map, vis, w, x + 52, row_y, 0, true)

	if left == 0 and middle == 0:
		if right != 0 and probe_right_dir < 0x40:
			_paint_support(map, vis, w, x + 32, row_y, 1, true)
	if right == 0 and middle == 0 and left != 0 and probe_left_dir < 0x40:
		_paint_support(map, vis, w, x + 32, row_y, -1, true)

	logic = map
	visual = vis

## FUN_00411560: paints a downward support into empty cells, returning the
## number of rows drawn before the first fully blocked row. Shade starts at
## 0xEE and steps by -2 left of the centre and +2 from the centre onward,
## with the base shade decremented each row (down to 0xEA).
func _paint_support(map: PackedByteArray, vis: PackedByteArray, w: int,
		x: int, y: int, direction: int, paint: bool) -> int:
	var abs_dir: int = -direction if direction < 0 else direction
	var rows := 0
	var shade_base := 4
	while true:
		var shade := shade_base - 0x16
		var found := false
		var step := 0xFE
		var from := x - abs_dir - 2
		var to := x + abs_dir + 3
		for c in range(from, to):
			var idx := y * w + c
			if idx >= 0 and idx < map.size() and map[idx] == 0:
				found = true
				if paint:
					map[idx] = CODE_SOLID
					vis[idx] = shade & 0xFF
			if c >= x:
				step = 2
			shade = (shade + step) & 0xFF
		if shade_base > 0:
			shade_base -= 1
		x += direction
		y += 1
		rows += 1
		if not found:
			break
	return rows

# --- Output helpers ---------------------------------------------------------

func build_level_map(level_id: int = 9) -> LevelMapService:
	var map := LevelMapService.new()
	map.level_id = level_id
	map.width = width
	map.height = height
	map.codes = logic
	return map

func build_visual_image() -> Image:
	var data := PackedByteArray()
	data.resize(width * height * 3)
	var i := 0
	for b in visual:
		var rgb: int = FRAME_RGB[b - 0xC0]
		data[i] = (rgb >> 16) & 0xFF
		data[i + 1] = (rgb >> 8) & 0xFF
		data[i + 2] = rgb & 0xFF
		i += 3
	return Image.create_from_data(width, height, false, Image.FORMAT_RGB8, data)

## Spawn points the original derives from the placed platforms: the centre of
## each 64-wide run, 8 px above its top row (FUN_00411640 stores row - 8).
func spawn_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in platforms:
		out.append(Vector2(float(p.x + 32), float(p.y - 8)))
	return out

static func generate_from_seed(p_seed: int = PrngService.DEFAULT_SEED) -> FractalLevelGenerator:
	var generator := FractalLevelGenerator.new(p_seed)
	generator.generate()
	return generator
