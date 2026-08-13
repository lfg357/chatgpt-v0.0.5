class_name PlayerCommand
extends RefCounted

var command_id: int
var issued_tick: int
var type: String
var payload: Dictionary

func _init(p_command_id: int = 0, p_issued_tick: int = 0, p_type: String = "", p_payload: Dictionary = {}) -> void:
	command_id = p_command_id; issued_tick = p_issued_tick; type = p_type; payload = p_payload.duplicate(true)

func to_dict() -> Dictionary:
	return {"command_id":command_id, "issued_tick":issued_tick, "type":type, "payload":payload}

static func stable_sort(commands: Array) -> Array:
	var copy := commands.duplicate()
	copy.sort_custom(func(a: PlayerCommand, b: PlayerCommand): return a.issued_tick < b.issued_tick or (a.issued_tick == b.issued_tick and a.command_id < b.command_id))
	return copy

