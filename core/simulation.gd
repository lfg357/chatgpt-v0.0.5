class_name Simulation
extends RefCounted

const SimulationStateScript = preload("res://core/simulation_state.gd")
const ContentRegistryScript = preload("res://content/content_registry.gd")
const PlayerCommandScript = preload("res://core/player_command.gd")
const TICKS_PER_SECOND := 10
var state: Variant
var command_log: Array = []

func _init(seed: int = 1) -> void: state = SimulationStateScript.new(seed)

func add_organ(definition_id: String, position: Vector2i) -> int:
	var d: Dictionary = ContentRegistryScript.organ_by_id(definition_id)
	if d.is_empty(): return 0
	var id: int = state.allocate_id()
	state.organs.append({"id":id,"definition_id":definition_id,"position":[position.x - position.x % 8,position.y - position.y % 8],"capacity":int(d.capacity),"load":0,"heat":0,"toxin":0,"durability":100,"queue":[],"created_tick":state.tick})
	return id

func _organ(id: int) -> Dictionary:
	for organ in state.organs:
		if int(organ.id) == id: return organ
	return {}

func _batch(id: int) -> Dictionary:
	for batch in state.batches:
		if int(batch.id) == id: return batch
	return {}

func _port(organ: Dictionary, port_id: String) -> Dictionary:
	var definition: Dictionary = ContentRegistryScript.organ_by_id(str(organ.definition_id))
	for port in definition.get("ports", []):
		if port.id == port_id: return port
	return {}

func _organ_load(organ: Dictionary) -> int:
	var total := 0
	for batch_id in organ.queue:
		var batch := _batch(int(batch_id))
		if not batch.is_empty(): total += int(batch.mass)
	return total

func _tube_load(tube: Dictionary) -> int:
	var total := 0
	for cargo in tube.queue:
		var batch := _batch(int(cargo.batch_id))
		if not batch.is_empty(): total += int(batch.mass)
	return total

func _input_is_occupied(target_id: int, target_port_id: String) -> bool:
	for tube in state.tubes:
		if int(tube.target_id) == target_id and str(tube.target_port_id) == target_port_id: return true
	return false

func add_tube(source_id: int, target_id: int, length: int = 96) -> int:
	return add_tube_ports(source_id, "output", target_id, "input", length)

func add_tube_ports(source_id: int, source_port_id: String, target_id: int, target_port_id: String, length: int = 96) -> int:
	var source := _organ(source_id); var target := _organ(target_id)
	if source.is_empty() or target.is_empty(): return 0
	var source_port := _port(source, source_port_id); var target_port := _port(target, target_port_id)
	if source_port.is_empty() or target_port.is_empty() or source_port.direction != "output" or target_port.direction != "input" or _input_is_occupied(target_id, target_port_id): return 0
	var id: int = state.allocate_id()
	state.tubes.append({"id":id,"source_id":source_id,"source_port_id":source_port_id,"target_id":target_id,"target_port_id":target_port_id,"logic_length":length,"delay_ticks":maxi(1,ceili(float(length)/96.0)),"capacity":12,"throughput":mini(4, mini(int(source_port.throughput), int(target_port.throughput))),"queue":[]})
	return id

func queue_command(command) -> void: command_log.append(command)

# 1. Commands.
func _apply_commands() -> void:
	for command in PlayerCommandScript.stable_sort(command_log):
		if command.issued_tick != state.tick: continue
		if command.type == "connect_ports":
			var tube_id := add_tube_ports(int(command.payload.get("source_id",-1)),str(command.payload.get("source_port_id","")),int(command.payload.get("target_id",-1)),str(command.payload.get("target_port_id","")),int(command.payload.get("length",96)))
			if tube_id == 0: state.emit("command_rejected",0,[],{"reason":"invalid_port_connection","command_id":command.command_id})
			else: state.emit("batch_moved",tube_id,[],{"reason":"ports_connected","tube_id":tube_id})
		elif command.type == "squeeze_organ":
			if _organ(int(command.payload.get("organ_id",-1))).is_empty(): state.emit("command_rejected",0,[],{"reason":"unknown_organ","command_id":command.command_id})
			else: state.emit("batch_moved",int(command.payload.organ_id),[],{"reason":"squeeze_accepted","command_id":command.command_id})
		else: state.emit("command_rejected",0,[],{"reason":"unsupported_command","command_id":command.command_id,"type":command.type})

# 2. Fixed P0 food script.
func _spawn_food() -> void:
	if state.tick % 30 != 0: return
	var intake := _organ(1); if intake.is_empty(): return
	var food: Dictionary = ContentRegistryScript.food_by_id("food_soft_clean")
	if _organ_load(intake) + int(food.mass) > int(intake.capacity):
		state.emit("transfer_blocked",int(intake.id),[],{"reason":"intake_capacity","before_load":_organ_load(intake),"after_load":_organ_load(intake),"capacity":intake.capacity})
		return
	var id: int = state.allocate_id()
	state.batches.append({"id":id,"definition_id":food.id,"mass":int(food.mass),"nutrient_potential":int(food.nutrient_potential),"contamination":int(food.contamination),"residue":int(food.residue),"tags":food.tags.duplicate(),"processed_organs":[],"loop_count":0,"created_tick":state.tick,"last_arrival_tick":-1})
	intake.queue.append(id); intake.load = _organ_load(intake)
	state.emit("batch_spawned",id,[intake.id],{"definition_id":food.id,"mass":food.mass})

func _split_batch(batch: Dictionary, mass: int) -> Dictionary:
	if mass == int(batch.mass): return batch
	var total := int(batch.mass)
	var split := batch.duplicate(true); split.id = state.allocate_id(); split.mass = mass
	for field in ["nutrient_potential","contamination","residue"]:
		var portion := int(batch[field]) * mass / total
		split[field] = portion; batch[field] -= portion
	batch.mass -= mass; state.batches.append(split)
	return split

func _enter_tube(source: Dictionary, tube: Dictionary) -> void:
	if source.queue.is_empty(): return
	var original := _batch(int(source.queue[0])); if original.is_empty(): source.queue.pop_front(); return
	if int(original.last_arrival_tick) == state.tick: return
	if source.definition_id == "organ_absorber" and int(original.nutrient_potential) > 0: return
	var free_mass := int(tube.capacity) - _tube_load(tube)
	var moved_mass := mini(int(tube.throughput), free_mass)
	if moved_mass <= 0:
		state.emit("transfer_blocked",int(original.id),[source.id,tube.id],{"reason":"tube_capacity","tube_id":tube.id,"before_load":_tube_load(tube),"after_load":_tube_load(tube),"capacity":tube.capacity})
		return
	var moving := _split_batch(original, mini(moved_mass,int(original.mass)))
	if moving == original: source.queue.pop_front()
	source.load = _organ_load(source)
	var expected: int = state.tick + int(tube.delay_ticks)
	tube.queue.append({"batch_id":moving.id,"entered_tick":state.tick,"ready_tick":expected})
	state.emit("batch_moved",int(moving.id),[source.id,tube.id],{"reason":"entered_tube","source_id":source.id,"target_id":tube.target_id,"tube_id":tube.id,"expected_arrival_tick":expected,"mass":moving.mass})

# 3. Queue delivery, then at most 4 mass/tick enters each tube.
func _transport() -> void:
	for tube in state.sorted_by_id(state.tubes):
		var source := _organ(int(tube.source_id)); var target := _organ(int(tube.target_id))
		if source.is_empty() or target.is_empty(): continue
		if not tube.queue.is_empty() and int(tube.queue[0].ready_tick) <= state.tick:
			var cargo: Dictionary = tube.queue[0]; var arriving := _batch(int(cargo.batch_id))
			if arriving.is_empty(): tube.queue.pop_front()
			elif _organ_load(target) + int(arriving.mass) > int(target.capacity):
				state.emit("transfer_blocked",int(arriving.id),[source.id,target.id,tube.id],{"reason":"target_capacity","tube_id":tube.id,"before_load":_organ_load(target),"after_load":_organ_load(target),"capacity":target.capacity,"expected_arrival_tick":cargo.ready_tick,"actual_arrival_tick":state.tick})
			else:
				tube.queue.pop_front(); target.queue.append(arriving.id); arriving.last_arrival_tick=state.tick; target.load=_organ_load(target)
				state.emit("batch_moved",int(arriving.id),[source.id,target.id,tube.id],{"reason":"arrived","source_id":source.id,"target_id":target.id,"tube_id":tube.id,"expected_arrival_tick":cargo.ready_tick,"actual_arrival_tick":state.tick,"mass":arriving.mass})
		_enter_tube(source,tube)

# 4. P0 processing.
func _process_organs() -> void:
	for organ in state.sorted_by_id(state.organs):
		if organ.queue.is_empty(): continue
		if organ.definition_id == "organ_absorber" and state.tick % 5 == 0:
			var batch := _batch(int(organ.queue[0])); if batch.is_empty(): continue
			var absorbed := mini(4,int(batch.nutrient_potential)); batch.nutrient_potential-=absorbed; state.nutrient+=absorbed
			state.emit("batch_absorbed",int(batch.id),[organ.id],{"amount":absorbed,"remaining":batch.nutrient_potential})
		elif organ.definition_id == "organ_waste_bud" and state.tick % 5 == 0:
			var batch_id := int(organ.queue.pop_front()); var expelled := _batch(batch_id)
			if not expelled.is_empty(): state.batches.erase(expelled)
			state.emit("batch_expelled",batch_id,[organ.id],{"reason":"waste_bud_exit"})
		organ.load=_organ_load(organ)

# 5. Bad state. 6. Accounting.
func _bad_state() -> void:
	if state.tick % 10 == 0:
		for organ in state.sorted_by_id(state.organs): organ.heat=maxi(0,int(organ.heat)-2)
func _account() -> void: pass

# 7. Publish.
func step() -> void:
	state.events=[]; _apply_commands(); _spawn_food(); _transport(); _process_organs(); _bad_state(); _account(); state.publish_events(); state.tick+=1

func restore_authoritative(data: Dictionary) -> void: state=SimulationStateScript.from_authoritative(data)
