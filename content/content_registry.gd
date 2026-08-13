class_name ContentRegistry
extends RefCounted

const ORGANS := [
	{"id":"organ_intake", "loc_name_key":"LOC_ORGAN_INTAKE_NAME", "loc_desc_key":"LOC_ORGAN_INTAKE_DESC", "stage_id":"stage_gut", "footprint":[128,96], "build_cost":8, "capacity":24, "ports":[{"id":"output","direction":"output","accepted_tags":[],"throughput":4}], "process_rule_id":"intake", "process_period_ticks":30, "allowed_sidegrade_ids":[], "content_version":1},
	{"id":"organ_grinder", "loc_name_key":"LOC_ORGAN_GRINDER_NAME", "loc_desc_key":"LOC_ORGAN_GRINDER_DESC", "stage_id":"stage_gut", "footprint":[128,96], "build_cost":12, "capacity":20, "ports":[{"id":"input","direction":"input","accepted_tags":[],"throughput":4},{"id":"output","direction":"output","accepted_tags":[],"throughput":4}], "process_rule_id":"grinder", "process_period_ticks":5, "allowed_sidegrade_ids":["sidegrade_grinder_flywheel"], "content_version":1},
	{"id":"organ_flora", "loc_name_key":"LOC_ORGAN_FLORA_NAME", "loc_desc_key":"LOC_ORGAN_FLORA_DESC", "stage_id":"stage_gut", "footprint":[128,96], "build_cost":14, "capacity":24, "ports":[{"id":"input","direction":"input","accepted_tags":[],"throughput":4},{"id":"output","direction":"output","accepted_tags":[],"throughput":4}], "process_rule_id":"flora", "process_period_ticks":10, "allowed_sidegrade_ids":["sidegrade_flora_cold_culture", "sidegrade_flora_toxic_symbiont"], "content_version":1},
	{"id":"organ_absorber", "loc_name_key":"LOC_ORGAN_ABSORBER_NAME", "loc_desc_key":"LOC_ORGAN_ABSORBER_DESC", "stage_id":"stage_gut", "footprint":[128,96], "build_cost":12, "capacity":16, "ports":[{"id":"input","direction":"input","accepted_tags":[],"throughput":4},{"id":"output","direction":"output","accepted_tags":[],"throughput":4}], "process_rule_id":"absorber", "process_period_ticks":5, "allowed_sidegrade_ids":[], "content_version":1},
	{"id":"organ_rumination", "loc_name_key":"LOC_ORGAN_RUMINATION_NAME", "loc_desc_key":"LOC_ORGAN_RUMINATION_DESC", "stage_id":"stage_gut", "footprint":[128,96], "build_cost":10, "capacity":12, "ports":[{"id":"input","direction":"input","accepted_tags":[],"throughput":4},{"id":"return","direction":"output","accepted_tags":[],"throughput":4},{"id":"exit","direction":"output","accepted_tags":[],"throughput":4}], "process_rule_id":"rumination", "process_period_ticks":1, "allowed_sidegrade_ids":[], "content_version":1},
	{"id":"organ_waste_bud", "loc_name_key":"LOC_ORGAN_WASTE_BUD_NAME", "loc_desc_key":"LOC_ORGAN_WASTE_BUD_DESC", "stage_id":"stage_gut", "footprint":[128,96], "build_cost":10, "capacity":24, "ports":[{"id":"input","direction":"input","accepted_tags":[],"throughput":6}], "process_rule_id":"waste_bud", "process_period_ticks":5, "allowed_sidegrade_ids":[], "content_version":1}
]

const FOODS := [
	{"id":"food_soft_clean", "loc_name_key":"LOC_FOOD_SOFT_CLEAN_NAME", "mass":8, "nutrient_potential":12, "contamination":0, "residue":2, "tags":["tag_clean","tag_fermentable","tag_soft"], "candidate_sidegrade_id":"", "content_version":1},
	{"id":"food_hard_clean", "loc_name_key":"LOC_FOOD_HARD_CLEAN_NAME", "mass":12, "nutrient_potential":16, "contamination":0, "residue":5, "tags":["tag_clean","tag_hard","tag_inert"], "candidate_sidegrade_id":"", "content_version":1},
	{"id":"food_soft_toxic", "loc_name_key":"LOC_FOOD_SOFT_TOXIC_NAME", "mass":10, "nutrient_potential":14, "contamination":8, "residue":3, "tags":["tag_fermentable","tag_soft","tag_toxic"], "candidate_sidegrade_id":"sidegrade_flora_toxic_symbiont", "content_version":1},
	{"id":"food_hard_toxic", "loc_name_key":"LOC_FOOD_HARD_TOXIC_NAME", "mass":14, "nutrient_potential":20, "contamination":10, "residue":8, "tags":["tag_hard","tag_inert","tag_metallic","tag_toxic"], "candidate_sidegrade_id":"", "content_version":1}
]

const SIDEGRADES := [
	{"id":"sidegrade_grinder_flywheel", "loc_name_key":"LOC_SIDEGRADE_GRINDER_FLYWHEEL_NAME", "host_organ_id":"organ_grinder", "replacement_rule_id":"grinder_flywheel", "mutual_exclusion_group":"grinder", "source_experiment_id":"experiment_grinder_flywheel", "stage_id":"stage_gut", "content_version":1},
	{"id":"sidegrade_flora_cold_culture", "loc_name_key":"LOC_SIDEGRADE_FLORA_COLD_CULTURE_NAME", "host_organ_id":"organ_flora", "replacement_rule_id":"flora_cold_culture", "mutual_exclusion_group":"flora", "source_experiment_id":"experiment_flora_cold_culture", "stage_id":"stage_gut", "content_version":1},
	{"id":"sidegrade_flora_toxic_symbiont", "loc_name_key":"LOC_SIDEGRADE_FLORA_TOXIC_SYMBIONT_NAME", "host_organ_id":"organ_flora", "replacement_rule_id":"flora_toxic_symbiont", "mutual_exclusion_group":"flora", "source_experiment_id":"experiment_flora_toxic_symbiont", "stage_id":"stage_gut", "content_version":1}
]

static func all_definitions() -> Array:
	return ORGANS + FOODS + SIDEGRADES

static func validate() -> Array:
	var errors: Array = []
	var ids := {}
	var expected_ids := ["organ_intake","organ_grinder","organ_flora","organ_absorber","organ_rumination","organ_waste_bud","food_soft_clean","food_hard_clean","food_soft_toxic","food_hard_toxic","sidegrade_grinder_flywheel","sidegrade_flora_cold_culture","sidegrade_flora_toxic_symbiont"]
	for definition in all_definitions():
		var id: String = definition.get("id", "")
		if id.is_empty() or ids.has(id): errors.append("invalid_or_duplicate_id:" + id)
		ids[id] = true
		for field in ["content_version"]:
			if not definition.get(field, null) is int: errors.append("non_integer:" + id + ":" + field)
		if definition in ORGANS:
			for field in ["loc_name_key","loc_desc_key","stage_id","footprint","build_cost","capacity","ports","process_rule_id","process_period_ticks","allowed_sidegrade_ids"]:
				if not definition.has(field): errors.append("missing_field:" + id + ":" + field)
			for port in definition.get("ports", []):
				if not port.has("id") or not ["input","output"].has(port.get("direction", "")) or not port.get("throughput", null) is int: errors.append("invalid_port:" + id)
			var port_ids := {}
			for port in definition.get("ports", []):
				if port_ids.has(port.id): errors.append("duplicate_port_id:" + id + ":" + port.id)
				port_ids[port.id] = true
		elif definition in FOODS:
			for field in ["loc_name_key","mass","nutrient_potential","contamination","residue","tags","candidate_sidegrade_id"]:
				if not definition.has(field): errors.append("missing_field:" + id + ":" + field)
		elif definition in SIDEGRADES:
			for field in ["loc_name_key","host_organ_id","replacement_rule_id","mutual_exclusion_group","source_experiment_id","stage_id"]:
				if not definition.has(field): errors.append("missing_field:" + id + ":" + field)
	for food in FOODS:
		for field in ["mass", "nutrient_potential", "contamination", "residue"]:
			if not food.get(field, null) is int: errors.append("non_integer:" + food.id + ":" + field)
		var sorted_tags: Array = food.tags.duplicate()
		sorted_tags.sort()
		if food.tags != sorted_tags: errors.append("unsorted_tags:" + food.id)
	for id in expected_ids:
		if not ids.has(id): errors.append("missing_registered_id:" + id)
	return errors

static func food_by_id(id: String) -> Dictionary:
	for food in FOODS:
		if food.id == id: return food.duplicate(true)
	return {}

static func organ_by_id(id: String) -> Dictionary:
	for organ in ORGANS:
		if organ.id == id: return organ.duplicate(true)
	return {}
