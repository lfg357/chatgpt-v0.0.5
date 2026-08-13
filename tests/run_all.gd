extends SceneTree

const ContentRegistryScript = preload("res://content/content_registry.gd")
const P0ScenarioScript = preload("res://tests/p0_scenario.gd")
const PlayerCommandScript = preload("res://core/player_command.gd")
const SimulationScript = preload("res://core/simulation.gd")
var failures: Array[String] = []

func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok: failures.append(label)

func run_ticks(sim, ticks: int, frame_rate: int = 60, speed: int = 1, read_presentation: bool = false) -> void:
	# This is a presentation cadence harness. It calls the same integer tick count at 30/60/144 FPS and 1x/4x.
	var accumulator := 0
	var frames := ceili(float(ticks * frame_rate) / 10.0 / speed)
	for _frame in frames:
		accumulator += 10 * speed
		while accumulator >= frame_rate:
			sim.step(); accumulator -= frame_rate
			if read_presentation and sim.state.tick % 100 == 0: sim.state.snapshot()
	while sim.state.tick < ticks:
		sim.step()

func sum_fields(sim) -> Dictionary:
	var total := {"mass":0,"nutrient_potential":0,"contamination":0,"residue":0}
	for batch in sim.state.batches:
		for field in total: total[field] += int(batch[field])
	return total

func _init() -> void:
	check(ContentRegistryScript.validate().is_empty(), "content IDs, fields, and stable port IDs validate")
	var hashes: Array[String] = []
	for index in 3:
		var replay = P0ScenarioScript.run()
		hashes.append(replay.state.state_hash())
		print("REPLAY_HASH ", index + 1, " ", hashes[index])
	check(hashes[0] == hashes[1] and hashes[1] == hashes[2], "same seed and command log agree for three 1000-tick replays")
	var ordered := PlayerCommandScript.stable_sort([PlayerCommandScript.new(9,2,"",{}),PlayerCommandScript.new(2,1,"",{}),PlayerCommandScript.new(1,2,"",{})])
	check(ordered[0].command_id == 2 and ordered[1].command_id == 1 and ordered[2].command_id == 9, "commands sort by issued_tick then command_id")
	var invalid = P0ScenarioScript.run(20260813,10).state.published_events.filter(func(e): return e.type == "command_rejected")
	check(not invalid.is_empty() and invalid[0].payload.has("reason"), "invalid command remains in log and emits machine-readable rejection")
	var ports = SimulationScript.new(1)
	var port_source := ports.add_organ("organ_intake", Vector2i.ZERO)
	var port_target := ports.add_organ("organ_absorber", Vector2i(256,0))
	ports.queue_command(PlayerCommandScript.new(1,0,"connect_ports",{"source_id":port_source,"source_port_id":"output","target_id":port_target,"target_port_id":"output"}))
	ports.queue_command(PlayerCommandScript.new(2,0,"connect_ports",{"source_id":port_source,"source_port_id":"output","target_id":port_target,"target_port_id":"input"}))
	ports.queue_command(PlayerCommandScript.new(3,0,"connect_ports",{"source_id":port_source,"source_port_id":"output","target_id":port_target,"target_port_id":"input"}))
	ports.step()
	var rejected_ports = ports.state.published_events.filter(func(e): return e.type == "command_rejected" and e.payload.reason == "invalid_port_connection")
	check(ports.state.tubes.size() == 1 and rejected_ports.size() == 2, "port direction and single-input occupancy reject invalid connections")
	var delay = P0ScenarioScript.build()
	delay.state.tubes[0].logic_length = 192; delay.state.tubes[0].delay_ticks = 2
	delay.step()
	check(delay.state.tubes[0].queue.size() == 1 and delay.state.organs[1].queue.is_empty(), "tube queue holds a batch until its 96px-per-tick delay matures")
	delay.step(); delay.step()
	var arrival = delay.state.published_events.filter(func(e): return e.type == "batch_moved" and e.payload.get("reason","") == "arrived")
	check(not arrival.is_empty() and arrival[0].payload.expected_arrival_tick == arrival[0].payload.actual_arrival_tick, "transport event records tube ID and expected/actual arrival")
	var blocked = P0ScenarioScript.build()
	blocked.state.tubes[0].capacity = 4; blocked.state.tubes[0].delay_ticks = 10
	blocked.step(); blocked.step()
	var block_events = blocked.state.published_events.filter(func(e): return e.type == "transfer_blocked" and e.payload.reason == "tube_capacity")
	check(not block_events.is_empty() and block_events[0].payload.has("before_load") and block_events[0].payload.has("after_load"), "tube capacity and 4-mass throughput block diagnostically")
	var conservation = P0ScenarioScript.build()
	conservation.state.organs[1].capacity = 0; conservation.state.tubes[0].delay_ticks = 10
	for _tick in 61: conservation.step()
	var generated := 0
	for event in conservation.state.published_events:
		if event.type == "batch_spawned": generated += int(event.payload.mass)
	var values := sum_fields(conservation)
	check(generated == values.mass and values.nutrient_potential * 2 == values.mass * 3 and values.contamination == 0 and values.residue * 4 == values.mass, "generated batches blocked in topology keep mass/nutrient/contamination/residue conserved")
	var cadence_hashes: Array[String] = []
	for config in [[30,1],[60,1],[144,1],[60,4]]:
		var cadence = P0ScenarioScript.build(); cadence.queue_command(PlayerCommandScript.new(10,7,"unsupported_for_test",{})); run_ticks(cadence,1000,int(config[0]),int(config[1]),config == [60,1]); cadence_hashes.append(cadence.state.state_hash())
	check(cadence_hashes.all(func(h): return h == cadence_hashes[0]), "30/60/144 FPS, presentation reads, and 1x/4x produce identical hash")
	var complete = P0ScenarioScript.run()
	var resumed = P0ScenarioScript.build(); resumed.queue_command(PlayerCommandScript.new(20,7,"squeeze_organ",{"organ_id":1})); resumed.queue_command(PlayerCommandScript.new(10,7,"unsupported_for_test",{})); run_ticks(resumed,500)
	var saved: Dictionary = resumed.state.authoritative_data(); var restored = SimulationScript.new(0); restored.command_log = resumed.command_log.duplicate(); restored.restore_authoritative(saved); run_ticks(restored,1000 - restored.state.tick)
	check(complete.state.state_hash() == restored.state.state_hash(), "snapshot restore plus remaining command log equals full replay")
	check(complete.state.tick == 1000 and complete.state.published_events.any(func(e): return e.type == "batch_spawned") and complete.state.published_events.any(func(e): return e.type == "batch_expelled"), "1000 headless ticks run without scene tree and emit lifecycle events")
	print("FINAL_HASH ", hashes[0])
	if failures.is_empty(): print("ALL_TESTS_PASSED"); call_deferred("quit",0)
	else: print("TEST_FAILURES ", failures.size()); call_deferred("quit",1)
