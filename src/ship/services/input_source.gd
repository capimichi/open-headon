class_name InputSource
extends RefCounted

## Base class of the per-ship input providers. ShipController reads its
## controls through `is_down(control)` once per simulation step; offline the
## source is a LocalInputSource, on the host the guest's ship uses a
## RemoteInputSource fed by the network.

func is_down(_control: String) -> bool:
	return false

## Current control state as a ShipInput bit mask.
func current_mask() -> int:
	return 0

## Advances the source by one physics tick and returns the mask for it. The
## local source has nothing to advance; the remote source pops its FIFO.
func sample_tick() -> int:
	return current_mask()
