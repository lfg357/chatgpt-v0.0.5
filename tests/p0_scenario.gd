class_name P0Scenario
extends RefCounted

const SimulationScript = preload("res://core/simulation.gd")
const PlayerCommandScript = preload("res://core/player_command.gd")

static func build(seed: int = 20260813):
	var sim = SimulationScript.new(seed)
	var intake := sim.add_organ("organ_intake", Vector2i(200,450))
	var absorber := sim.add_organ("organ_absorber", Vector2i(780,450))
	var waste := sim.add_organ("organ_waste_bud", Vector2i(1360,450))
	sim.add_tube(intake, absorber); sim.add_tube(absorber, waste)
	return sim

static func run(seed: int = 20260813, ticks: int = 1000, read_presentation: bool = false):
	var sim: Variant = build(seed)
	sim.queue_command(PlayerCommandScript.new(20, 7, "squeeze_organ", {"organ_id":1}))
	sim.queue_command(PlayerCommandScript.new(10, 7, "unsupported_for_test", {}))
	for _i in ticks:
		sim.step()
		if read_presentation: sim.state.snapshot()
	return sim
