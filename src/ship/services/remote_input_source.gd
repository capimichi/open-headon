class_name RemoteInputSource
extends InputSource

## Control state of the guest's ship on the host: a short FIFO of masks
## pushed by the network, one consumed per physics tick. Two masks that arrive
## inside the same tick (a gun tap 1 -> 0) stay two ticks apart, so fast taps
## and weapon-selection presses are never lost. When the queue is empty
## (jitter, lost packet) the last mask is repeated: a held key stays held and a
## single missing packet never fakes a release.

const QUEUE_CAP: int = 4

var _queue: Array[int] = []
var _last_mask: int = 0

## Appends one tick state; the oldest entry is dropped when the queue is full
## so latency stays bounded.
func push_mask(mask: int) -> void:
	mask &= ShipInput.ALL_BITS
	if _queue.size() >= QUEUE_CAP:
		_queue.pop_front()
	_queue.append(mask)

## Consumes one tick state (the caller reads it once per physics tick).
func next_mask() -> int:
	if _queue.is_empty():
		_last_mask = _last_mask & ShipInput.ALL_BITS
		return _last_mask
	_last_mask = _queue.pop_front()
	return _last_mask

func sample_tick() -> int:
	return next_mask()

## Peek without consuming, for the per-frame (non-substep) reads.
func current_mask() -> int:
	if not _queue.is_empty():
		return _queue[0]
	return _last_mask

func is_down(control: String) -> bool:
	return ShipInput.has(current_mask(), control)

func queued_count() -> int:
	return _queue.size()

func last_mask() -> int:
	return _last_mask

func clear() -> void:
	_queue.clear()
	_last_mask = 0
