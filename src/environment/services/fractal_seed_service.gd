class_name FractalSeedService
extends RefCounted

## Level-09 "Fractal Seed" entry state, decoded from the original WndProc and
## level-select loop.
##
## Globals in the original:
##   0x468714  F11 toggle flag (seed override active), toggled in state 3.
##   0x46870c  typed seed, edited with the number keys / Backspace.
## On match start with the flag set, the PRNG state is loaded from 0x46870c;
## a zero seed is replaced by 0x2dcd74e7 (the default map seed).

## 0x19999999 is the original's overflow guard: seed * 10 + digit must fit.
const MAX_TYPED_SEED: int = 0x19999999

static var typed_seed: int = 0
static var entry_active: bool = false

static func reset() -> void:
	typed_seed = 0
	entry_active = false

static func toggle_entry() -> void:
	entry_active = not entry_active

## Appends a decimal digit. The original stops accepting digits once the
## current value would overflow a 32-bit seed.
static func input_digit(digit: int) -> void:
	if digit < 0 or digit > 9:
		return
	if typed_seed > MAX_TYPED_SEED:
		return
	typed_seed = (digit + typed_seed * 10) & 0xFFFFFFFF

## Backspace / delete: drop the last decimal digit (unsigned division in the
## original, reproduced by the magic-multiply sequence at 0x40e8ea).
static func backspace() -> void:
	typed_seed = typed_seed / 10

## Seed used when the override is active. Zero falls back to the default,
## exactly as in the match-start code.
static func effective_seed() -> int:
	return PrngService.DEFAULT_SEED if typed_seed == 0 else typed_seed
