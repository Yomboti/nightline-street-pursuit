extends Node3D
class_name NightlineRegionalCorridor

const CityIdentity = preload("res://scripts/world/city_identity.gd")
const PhysicalCorridor = preload("res://scripts/world/physical_corridor.gd")
const SpatialProfiles = preload("res://scripts/world/corridor_spatial_profiles.gd")

@export var corridor_id := "RTE-01"
@export_enum("LOC-MET", "LOC-COS", "LOC-IND", "LOC-SIE", "LOC-VAL", "LOC-ANT") var from_city := "LOC-MET"
@export_enum("LOC-MET", "LOC-COS", "LOC-IND", "LOC-SIE", "LOC-VAL", "LOC-ANT") var to_city := "LOC-COS"
@export_range(5.0, 18.0, 0.5) var road_width := 9.0
@export var points := PackedVector3Array()
@export var alternate_route_id := ""
@export var transition_type := "road"
@export var transition_label := ""
@export_range(0.0, 1.0, 0.01) var biome_transition_start_fraction := 0.2
@export_range(0.0, 1.0, 0.01) var biome_transition_end_fraction := 0.8
@export_enum("none", "bridge", "tunnel") var structure_type := "none"
@export_range(0.0, 1.0, 0.01) var structure_start_fraction := 0.0
@export_range(0.0, 1.0, 0.01) var structure_end_fraction := 1.0
@export_enum("none", "bridge", "tunnel") var secondary_structure_type := "none"
@export_range(0.0, 1.0, 0.01) var secondary_structure_start_fraction := 0.0
@export_range(0.0, 1.0, 0.01) var secondary_structure_end_fraction := 0.0
@export_range(4.0, 12.0, 0.5) var structure_clearance_height := 6.0
@export_range(12.0, 40.0, 2.0) var structure_support_spacing := 24.0
@export_range(0.01, 0.12, 0.005) var max_design_grade := 0.12
@export_range(0.01, 0.12, 0.005) var max_design_banking := 0.12

var _build_stats: Dictionary = {}
var _physical_road: Node3D
var _structure: Node3D
var _secondary_structure: Node3D

func _ready() -> void:
	if points.size() < 2:
		var authored: Dictionary = SpatialProfiles.get_profile(corridor_id)
		if not authored.is_empty():
			points = SpatialProfiles.get_world_registered_points(corridor_id)
			structure_type = str(authored.get("structure_type", structure_type))
			structure_start_fraction = float(authored.get("structure_start", structure_start_fraction))
			structure_end_fraction = float(authored.get("structure_end", structure_end_fraction))
			if authored.has("secondary_structure_type"):
				set("secondary_structure_type", str(authored.secondary_structure_type))
				set("secondary_structure_start_fraction", float(authored.get("secondary_structure_start", 0.0)))
				set("secondary_structure_end_fraction", float(authored.get("secondary_structure_end", 0.0)))
			biome_transition_start_fraction = float(authored.get("transition_start", biome_transition_start_fraction))
			biome_transition_end_fraction = float(authored.get("transition_end", biome_transition_end_fraction))
			var authored_banking := float(authored.get("banking", 0.025))
			if authored_banking > 0.0:
				max_design_banking = minf(0.12, max_design_banking)
	if points.size() >= 2:
		build_corridor()

func build_corridor() -> bool:
	if not CityIdentity.get_city_ids().has(from_city) or not CityIdentity.get_city_ids().has(to_city) or from_city == to_city:
		push_error("[NIGHTLINE][REGIONAL_ROAD] Invalid city endpoints for %s" % corridor_id)
		return false
	if points.size() < 2:
		push_warning("[NIGHTLINE][REGIONAL_ROAD] %s has no authored spatial control points" % corridor_id)
		return false
	for point_index in range(points.size()):
		var point: Vector3 = points[point_index]
		if not point.is_finite():
			push_warning("[NIGHTLINE][REGIONAL_ROAD] %s contains a non-finite control point at index %d" % [corridor_id, point_index])
			return false
		if point_index > 0 and point.distance_to(points[point_index - 1]) < 0.01:
			push_warning("[NIGHTLINE][REGIONAL_ROAD] %s contains duplicate/near-duplicate consecutive control points at index %d" % [corridor_id, point_index])
			return false
	if structure_type != "none" and (structure_start_fraction < 0.0 or structure_end_fraction > 1.0 or structure_end_fraction <= structure_start_fraction):
		push_warning("[NIGHTLINE][REGIONAL_ROAD] %s has an invalid structure subspan" % corridor_id)
		return false
	if _physical_road != null and is_instance_valid(_physical_road):
		_physical_road.queue_free()
	_physical_road = null
	if _structure != null and is_instance_valid(_structure):
		_structure.queue_free()
	_structure = null
	if _secondary_structure != null and is_instance_valid(_secondary_structure):
		_secondary_structure.queue_free()
	_secondary_structure = null
	var path_stats := _measure_path()
	if float(path_stats.get("max_grade", 1.0)) > max_design_grade:
		push_warning("[NIGHTLINE][REGIONAL_ROAD] %s exceeds grade limit: %.3f > %.3f" % [corridor_id, float(path_stats.max_grade), max_design_grade])
		return false
	var road := PhysicalCorridor.new()
	road.name = "PhysicalCorridor_%s" % corridor_id
	road.corridor_id = corridor_id
	road.road_width = road_width
	road.shoulder_width = 1.5
	road.guardrails_enabled = true
	road.centerline_enabled = true
	road.chevrons_enabled = true
	road.banking_per_meter = float(path_stats.get("banking_design", 0.025))
	road.build_collision = true
	road.points = points
	add_child(road)
	_physical_road = road
	_build_stats = road.call("get_build_stats")
	var measured_grade := float(_build_stats.get("max_grade", path_stats.get("max_grade", 0.0)))
	if measured_grade > max_design_grade:
		push_warning("[NIGHTLINE][REGIONAL_ROAD] %s baked road exceeds grade limit: %.3f > %.3f" % [corridor_id, measured_grade, max_design_grade])
		return false
	var structure_stats: Dictionary = {}
	if structure_type != "none":
		var subpath := SpatialProfiles.sample_subpath(points, structure_start_fraction, structure_end_fraction)
		if subpath.size() < 2:
			return false
		var structure_script = load("res://scripts/world/corridor_structure.gd")
		var structure := Node3D.new()
		structure.set_script(structure_script)
		structure.name = "CorridorStructure_%s" % structure_type
		structure.set("structure_type", structure_type)
		structure.set("points", subpath)
		structure.set("road_width", road_width)
		structure.set("clearance_height", structure_clearance_height)
		structure.set("support_spacing", structure_support_spacing)
		add_child(structure)
		_structure = structure
		structure_stats = structure.call("get_structure_stats")
		_build_stats["structure_type"] = structure_type
		_build_stats["structure_ready"] = bool(structure_stats.get("ready", false))
		_build_stats["structure_mesh_count"] = int(structure_stats.get("mesh_count", 0))
		_build_stats["structure_support_count"] = int(structure_stats.get("support_count", 0))
	var secondary_stats: Dictionary = {}
	if secondary_structure_type != "none":
		if secondary_structure_start_fraction < 0.0 or secondary_structure_end_fraction > 1.0 or secondary_structure_end_fraction <= secondary_structure_start_fraction or secondary_structure_start_fraction < structure_end_fraction:
			push_warning("[NIGHTLINE][REGIONAL_ROAD] %s has invalid/overlapping secondary structure span" % corridor_id)
			return false
		var secondary_subpath := SpatialProfiles.sample_subpath(points, secondary_structure_start_fraction, secondary_structure_end_fraction)
		if secondary_subpath.size() < 2:
			return false
		var secondary := Node3D.new()
		secondary.set_script(load("res://scripts/world/corridor_structure.gd"))
		secondary.name = "CorridorSecondaryStructure_%s" % secondary_structure_type
		secondary.set("structure_type", secondary_structure_type)
		secondary.set("points", secondary_subpath)
		secondary.set("road_width", road_width)
		secondary.set("clearance_height", structure_clearance_height)
		secondary.set("support_spacing", structure_support_spacing)
		add_child(secondary)
		_secondary_structure = secondary
		secondary_stats = secondary.call("get_structure_stats")
		if not bool(secondary_stats.get("ready", false)):
			return false
	_build_stats["secondary_structure_type"] = secondary_structure_type
	_build_stats["secondary_structure_ready"] = secondary_structure_type == "none" or bool(secondary_stats.get("ready", false))
	_build_stats["secondary_structure_collision_shapes"] = int(secondary_stats.get("collision_shapes", 0))
	_build_stats["secondary_structure_subpath_length_m"] = float(secondary_stats.get("length_local", 0.0))
	_build_stats["secondary_structure_start_fraction"] = secondary_structure_start_fraction
	_build_stats["secondary_structure_end_fraction"] = secondary_structure_end_fraction
	if secondary_structure_type == "tunnel" and int(_build_stats["secondary_structure_collision_shapes"]) < 3:
		return false
	_build_stats["from_city"] = from_city
	_build_stats["to_city"] = to_city
	_build_stats["alternate_route_id"] = alternate_route_id
	_build_stats["transition_type"] = transition_type
	_build_stats["transition_label"] = transition_label
	_build_stats["spatial_points_authored"] = points.size()
	_build_stats["structure_start_fraction"] = structure_start_fraction
	_build_stats["structure_end_fraction"] = structure_end_fraction
	_build_stats["biome_transition_start_fraction"] = biome_transition_start_fraction
	_build_stats["biome_transition_end_fraction"] = biome_transition_end_fraction
	_build_stats["biome_transition_start_distance_m"] = float(_build_stats.get("road_length_local", 0.0)) * biome_transition_start_fraction
	_build_stats["biome_transition_end_distance_m"] = float(_build_stats.get("road_length_local", 0.0)) * biome_transition_end_fraction
	_build_stats["structure_subpath_length_m"] = float(structure_stats.get("length_local", 0.0))
	_build_stats["max_grade"] = measured_grade
	_build_stats["max_grade_percent"] = measured_grade * 100.0
	_build_stats["road_length_local"] = float(_build_stats.get("road_length_local", path_stats.get("length", 0.0)))
	_build_stats["max_banking_design"] = float(path_stats.get("banking_design", 0.0))
	_build_stats["grade_limit_pass"] = float(path_stats.get("max_grade", 1.0)) <= max_design_grade
	_build_stats["structure_collision_shapes"] = int(structure_stats.get("collision_shapes", 0))
	_build_stats["max_bank_angle_degrees"] = float(_build_stats.get("max_bank_angle_degrees", 0.0))
	var structure_pass := structure_type == "none" or bool(_build_stats.get("structure_ready", false))
	if structure_type == "tunnel":
		structure_pass = structure_pass and int(_build_stats.get("structure_collision_shapes", 0)) >= 3
	structure_pass = structure_pass and bool(_build_stats.get("secondary_structure_ready", true))
	_build_stats["ready"] = bool(_build_stats.get("collision_created", false)) and int(_build_stats.get("mesh_count", 0)) >= 4 and structure_pass
	return bool(_build_stats.ready)

func get_corridor_stats() -> Dictionary:
	return _build_stats.duplicate(true)

func _measure_path() -> Dictionary:
	var total := 0.0
	var max_grade := 0.0
	for i in range(points.size() - 1):
		var delta := points[i + 1] - points[i]
		var horizontal := Vector2(delta.x, delta.z).length()
		var grade := absf(delta.y) / maxf(horizontal, 0.01)
		max_grade = maxf(max_grade, grade)
		total += delta.length()
	var authored: Dictionary = SpatialProfiles.get_profile(corridor_id)
	return {"length":total,"max_grade":max_grade,"banking_design":float(authored.get("banking", 0.025))}
