class_name ShipView
extends Node2D

## View layer for the Ship: rendering, orientation, hit flash and the 24x24
## sprite mask used by the original collision code. Thrust exhaust and bubbles
## are 1x1 pixels drawn by the shared ParticlePool, as in the original.

## Original sheet: the hull is white (index 1, replaced by 0xC1) and the
## markings are light grey (index 2, replaced by 0xC2). FUN_00403e10 substitutes
## those two pixels with the per-player colours set up in FUN_0040b660, so the
## ship is entirely two-tone (P1 teal, P2 red).
const SHEET: Texture2D = preload("res://assets/standard/ship/sprites.png")
const PRIMARY_SOURCE := Color8(0xff, 0xff, 0xff)
const SECONDARY_SOURCE := Color8(0xaa, 0xb4, 0xbe)

## Labels above the ship use the arena bitmap font and the same two colours
## as the GET ME! text (sprite palette entries 200 and 192).
const LABEL_PRIMARY := Color8(0xee, 0xb3, 0x00)
const LABEL_SECONDARY := Color8(0x00, 0x38, 0x2f)

@onready var sprite: Sprite2D = $Sprite2D

var primary_color: Color = Color.WHITE
var secondary_color: Color = Color.WHITE
var weapon_label: BitmapText = null
## Guest replica flash: the host owns the 0.15 s hit-flash timer (snapshot
## `hit_flash`), so the replica draws the bright sprite while the flag is set
## instead of running a local tween. The host keeps the original tween.
var flash_active: bool = false
var _flash_locked: bool = false
var _flash_tween: Tween = null

static var _mask_cache: Dictionary = {}
static var _texture_cache: Dictionary = {}

func _ready() -> void:
	weapon_label = BitmapText.new()
	weapon_label.name = "WeaponLabel"
	weapon_label.pixel_scale = 1
	weapon_label.spacing = 1
	weapon_label.primary_color = LABEL_PRIMARY
	weapon_label.secondary_color = LABEL_SECONDARY
	weapon_label.visible = false
	add_child(weapon_label)

## FUN_00403e10 draws "Player%d", "Gun%d" or "Special%d" at
## (cell_top_left + offset, cell_top_left_y - 10); the cell is 24x24 centered
## on the ship, so the label offsets are (-12+dx, -22).
func set_weapon_label(value: String, offset: Vector2) -> void:
	if weapon_label == null:
		return
	weapon_label.visible = not value.is_empty()
	if value.is_empty():
		return
	weapon_label.text = value
	weapon_label.position = offset

func set_player_colors(primary: Color, secondary: Color) -> void:
	primary_color = primary
	secondary_color = secondary
	if sprite:
		sprite.texture = get_player_texture(primary, secondary)

## Recoloured copy of the whole ship sheet, cached per colour pair. Alpha is
## untouched, so get_collision_offsets() keeps returning the same mask.
static func get_player_texture(primary: Color, secondary: Color) -> Texture2D:
	var key := "%s|%s" % [primary.to_html(), secondary.to_html()]
	if _texture_cache.has(key):
		return _texture_cache[key]

	var image: Image = SHEET.get_image().duplicate()
	image.convert(Image.FORMAT_RGBA8)
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a8 == 0:
				continue
			if pixel.r8 == PRIMARY_SOURCE.r8 and pixel.g8 == PRIMARY_SOURCE.g8 \
					and pixel.b8 == PRIMARY_SOURCE.b8:
				image.set_pixel(x, y, primary)
			elif pixel.r8 == SECONDARY_SOURCE.r8 \
					and pixel.g8 == SECONDARY_SOURCE.g8 \
					and pixel.b8 == SECONDARY_SOURCE.b8:
				image.set_pixel(x, y, secondary)

	var texture := ImageTexture.create_from_image(image)
	_texture_cache[key] = texture
	return texture

static func clear_texture_cache() -> void:
	_texture_cache.clear()

## Offsets of the opaque pixels of the current 24x24 sprite frame, relative to
## the ship center. These are the pixels the original samples against the map.
func get_collision_offsets() -> PackedVector2Array:
	var frame := clampi(sprite.frame if sprite else 0, 0, 63)
	if _mask_cache.has(frame):
		return _mask_cache[frame]

	var offsets := PackedVector2Array()
	if sprite == null or sprite.texture == null:
		return offsets

	var image := sprite.texture.get_image()
	if image == null:
		return offsets
	image.convert(Image.FORMAT_RGBA8)

	var frame_x := (frame % 8) * 24
	var frame_y := (frame >> 3) * 24
	for py in range(24):
		for px in range(24):
			if image.get_pixel(frame_x + px, frame_y + py).a > 0.05:
				# Pixel top-left relative to the 24x24 centered frame.
				offsets.append(Vector2(px - 12, py - 12))

	_mask_cache[frame] = offsets
	return offsets

func update_orientation(angle_step_index: int) -> void:
	if sprite:
		# 64 frames: 8 columns x 8 rows in sprites.png
		sprite.frame = clampi(angle_step_index, 0, 63)

func play_hit_effect() -> void:
	if not visible or sprite == null:
		return
	# Flash the sprite only: the weapon label keeps its fixed palette colours.
	if _flash_locked:
		# Replica: the snapshot flag owns the flash, no local tween.
		flash_active = true
		sprite.modulate = Color(2.5, 2.5, 2.5)
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	flash_active = true
	_flash_tween = create_tween()
	sprite.modulate = Color(2.5, 2.5, 2.5) # Flash
	_flash_tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	_flash_tween.tween_callback(func() -> void: flash_active = false)

## Replica mode: the flash follows the host's snapshot hit_flash flag.
func set_flash_locked(locked: bool) -> void:
	_flash_locked = locked
	if locked and _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
		_flash_tween = null

func stop_flash() -> void:
	flash_active = false
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
		_flash_tween = null
	if sprite != null:
		sprite.modulate = Color.WHITE

func play_explosion_effect() -> void:
	visible = false

func reset_view() -> void:
	visible = true
	modulate = Color.WHITE
	flash_active = false
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
		_flash_tween = null
	if sprite:
		sprite.modulate = Color.WHITE
