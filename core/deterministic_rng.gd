class_name DeterministicRng
extends RefCounted

static func value(seed: int, tick: int, subsystem_id: String, call_index: int) -> int:
	var h: int = seed & 0x7fffffff
	for c in (str(tick) + ":" + subsystem_id + ":" + str(call_index)).unicode_at(0):
		h = int((h * 1103515245 + c + 12345) & 0x7fffffff)
	return h

static func range_i(seed: int, tick: int, subsystem_id: String, call_index: int, minimum: int, maximum: int) -> int:
	return minimum + (value(seed, tick, subsystem_id, call_index) % (maximum - minimum + 1))

