extends SceneTree

## Fractal seed entry (F11 on the level select): decimal editing, the original
## 32-bit overflow wrap, and the zero-seed fallback.

var failures := 0

func _init() -> void:
	_run()

func _check(condition: bool, message: String) -> void:
	if not condition:
		print("  FAIL: " + message)
		failures += 1

func _run() -> void:
	FractalSeedService.reset()
	_check(FractalSeedService.typed_seed == 0, "seed starts at zero")
	_check(not FractalSeedService.entry_active, "entry starts inactive")
	_check(FractalSeedService.effective_seed() == PrngService.DEFAULT_SEED,
			"zero seed uses the default")

	for digit in [1, 2, 3, 4, 5]:
		FractalSeedService.input_digit(digit)
	_check(FractalSeedService.typed_seed == 12345, "digits append left to right")

	FractalSeedService.backspace()
	_check(FractalSeedService.typed_seed == 1234, "backspace drops one digit")

	FractalSeedService.input_digit(0)
	_check(FractalSeedService.typed_seed == 12340, "zero appends")

	# 0x19999999 * 10 + 9 wraps in 32 bits, exactly like the original LEA.
	FractalSeedService.reset()
	FractalSeedService.typed_seed = 0x19999999
	FractalSeedService.input_digit(9)
	_check(FractalSeedService.typed_seed == 0x00000003,
			"overflow wraps through 32-bit arithmetic")

	# Once above the guard no further digit is accepted.
	FractalSeedService.typed_seed = 0x20000000
	FractalSeedService.input_digit(7)
	_check(FractalSeedService.typed_seed == 0x20000000,
			"digits are ignored above 0x19999999")

	FractalSeedService.reset()
	FractalSeedService.typed_seed = 0
	FractalSeedService.toggle_entry()
	_check(FractalSeedService.entry_active, "F11 toggles the override on")
	_check(FractalSeedService.effective_seed() == PrngService.DEFAULT_SEED,
			"active but zero still uses the default")
	FractalSeedService.toggle_entry()
	_check(not FractalSeedService.entry_active, "F11 toggles the override off")

	FractalSeedService.reset()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)
