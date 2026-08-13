class_name SimulationEvent
extends RefCounted

var event_id: int
var tick: int
var type: String
var subject_id: int
var cause_ids: Array
var payload: Dictionary

func _init(p_event_id: int, p_tick: int, p_type: String, p_subject_id: int = 0, p_cause_ids: Array = [], p_payload: Dictionary = {}) -> void:
	event_id=p_event_id; tick=p_tick; type=p_type; subject_id=p_subject_id; cause_ids=p_cause_ids.duplicate(); payload=p_payload.duplicate(true)

func to_dict() -> Dictionary:
	return {"event_id":event_id,"tick":tick,"type":type,"subject_id":subject_id,"cause_ids":cause_ids,"payload":payload}

