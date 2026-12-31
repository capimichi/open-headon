class_name ShipInput
extends RefCounted

## Per-ship control mask shared by the local and remote input sources.
## Bit layout is part of the wire protocol (INPUT opcode payload, 1 byte):
## the host's RemoteInputSource and the guest's LocalInputSource must agree.

const THRUST: int = 1 << 0
const LEFT: int = 1 << 1
const RIGHT: int = 1 << 2
const GUN: int = 1 << 3
const SPECIAL: int = 1 << 4
const ALL_BITS: int = THRUST | LEFT | RIGHT | GUN | SPECIAL

## Control names, indexed by the controls list of ControlsService.
const CONTROLS: Array[String] = ["thrust", "left", "right", "gun", "special"]
const BITS: Dictionary = {
	"thrust": THRUST,
	"left": LEFT,
	"right": RIGHT,
	"gun": GUN,
	"special": SPECIAL,
}

static func bit_for(control: String) -> int:
	return int(BITS.get(control, 0))

static func has(mask: int, control: String) -> bool:
	return (mask & bit_for(control)) != 0

static func with(mask: int, control: String) -> int:
	return mask | bit_for(control)

static func without(mask: int, control: String) -> int:
	return mask & ~bit_for(control)
