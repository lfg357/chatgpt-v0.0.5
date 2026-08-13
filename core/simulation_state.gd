class_name SimulationState
extends RefCounted

const SimulationEventScript = preload("res://core/simulation_event.gd")
const SimulationStateScript = preload("res://core/simulation_state.gd")

var schema_version := 1
var content_version := 1
var run_seed: int
var tick := 0
var stage_id := "stage_gut"
var nutrient := 72
var structure_buds := 0
var paused := false
var next_instance_id := 1
var next_event_id := 1
var organs: Array = []
var tubes: Array = []
var batches: Array = []
var pending_events: Array = []
var events: Array = [] # Events published by the most recently completed tick.
var published_events: Array = [] # Diagnostic history; deliberately excluded from authority hash.

func _init(seed: int = 1) -> void: run_seed = seed

func allocate_id() -> int:
	var result := next_instance_id; next_instance_id += 1; return result

func emit(type: String, subject_id: int = 0, causes: Array = [], payload: Dictionary = {}) -> void:
	var event = SimulationEventScript.new(next_event_id, tick, type, subject_id, causes, payload)
	pending_events.append(event); next_event_id += 1

func publish_events() -> void:
	pending_events.sort_custom(func(a, b): return a.event_id < b.event_id)
	events = pending_events.duplicate()
	published_events.append_array(events)
	pending_events.clear()

func sorted_by_id(items: Array) -> Array:
	var result := items.duplicate(); result.sort_custom(func(a: Dictionary,b: Dictionary): return int(a.id) < int(b.id)); return result

func state_hash() -> String:
	var canonical := {"schema_version":schema_version,"content_version":content_version,"run_seed":run_seed,"tick":tick,"stage_id":stage_id,"nutrient":nutrient,"structure_buds":structure_buds,"next_instance_id":next_instance_id,"next_event_id":next_event_id,"organs":sorted_by_id(organs),"tubes":sorted_by_id(tubes),"batches":sorted_by_id(batches)}
	var context := HashingContext.new(); context.start(HashingContext.HASH_SHA256); context.update(JSON.stringify(canonical).to_utf8_buffer()); return context.finish().hex_encode()

func authoritative_data() -> Dictionary:
	return {"schema_version":schema_version,"content_version":content_version,"run_seed":run_seed,"tick":tick,"stage_id":stage_id,"nutrient":nutrient,"structure_buds":structure_buds,"paused":paused,"next_instance_id":next_instance_id,"next_event_id":next_event_id,"organs":organs.duplicate(true),"tubes":tubes.duplicate(true),"batches":batches.duplicate(true)}

static func from_authoritative(data: Dictionary):
	var restored = SimulationStateScript.new(int(data.run_seed))
	for key in ["schema_version","content_version","tick","stage_id","nutrient","structure_buds","paused","next_instance_id","next_event_id","organs","tubes","batches"]:
		restored.set(key, data[key])
	return restored

func snapshot() -> Dictionary:
	return {"tick":tick,"seed":run_seed,"paused":paused,"nutrient":nutrient,"hash":state_hash(),"organs":sorted_by_id(organs).duplicate(true),"tubes":sorted_by_id(tubes).duplicate(true),"batches":sorted_by_id(batches).duplicate(true),"events":events.map(func(e): return e.to_dict())}
