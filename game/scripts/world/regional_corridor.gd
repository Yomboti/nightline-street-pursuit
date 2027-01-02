extends Node3D
class_name NightlineRegionalCorridor

const CityIdentity = preload("res://scripts/world/city_identity.gd")
const PhysicalCorridor = preload("res://scripts/world/physical_corridor.gd")

@export var corridor_id := "RTE-01"
@export_enum("LOC-MET", "LOC-COS", "LOC-IND", "LOC-SIE", "LOC-VAL", "LOC-ANT") var from_city := "LOC-MET"
@export_enum("LOC-MET", "LOC-COS", "LOC-IND", "LOC-SIE", "LOC-VAL", "LOC-ANT") var to_city := "LOC-COS"
@export_range(5.0, 18.0, 0.5) var road_width := 9.0
@export var points := PackedVector3Array()
@export var alternate_route_id := ""
@export var transition_type := "road"
@export var transition_label := ""

var _build_stats: Dictionary = {}
var _physical_road: Node3D

func _ready() -> void:
	if points.size() >= 2:
		build_corridor()

func build_corridor() -> bool:
	if not CityIdentity.get_city_ids().has(from_city) or not CityIdentity.get_city_ids().has(to_city) or from_city == to_city:
		push_error("[NIGHTLINE][REGIONAL_ROAD] Invalid city endpoints for %s" % corridor_id)
		return false
	if points.size() < 2:
		push_warning("[NIGHTLINE][REGIONAL_ROAD] %s has no authored spatial control points; route graph metadata alone is not geometry" % corridor_id)
		return false
	for point_index in range(points.size()):
		var point: Vector3 = points[point_index]
		if not point.is_finite():
			push_warning("[NIGHTLINE][REGIONAL_ROAD] %s contains a non-finite control point at index %d" % [corridor_id, point_index])
			return false
		if point_index > 0 and point.distance_to(points[point_index - 1]) < 0.01:
			push_warning("[NIGHTLINE][REGIONAL_ROAD] %s contains duplicate/near-duplicate consecutive control points at index %d" % [corridor_id, point_index])
			return false
	if _physical_road != null and is_instance_valid(_physical_road):
		_physical_road.queue_free()
	_physical_road = null
	var road := PhysicalCorridor.new()
	road.name = "PhysicalCorridor_%s" % corridor_id
	road.corridor_id = corridor_id
	road.road_width = road_width
	road.shoulder_width = 1.5
	road.guardrails_enabled = true
	road.centerline_enabled = true
	road.chevrons_enabled = true
	road.banking_per_meter = 0.055 if from_city == "LOC-SIE" or to_city == "LOC-SIE" or from_city == "LOC-VAL" or to_city == "LOC-VAL" else 0.025
	road.build_collision = true
	road.points = points
	add_child(road)
	_physical_road = road
	_build_stats = road.call("get_build_stats")
	_build_stats["from_city"] = from_city
	_build_stats["to_city"] = to_city
	_build_stats["alternate_route_id"] = alternate_route_id
	_build_stats["transition_type"] = transition_type
	_build_stats["transition_label"] = transition_label
	_build_stats["spatial_points_authored"] = points.size()
	_build_stats["ready"] = bool(_build_stats.get("collision_created", false)) and int(_build_stats.get("mesh_count", 0)) >= 4
	return bool(_build_stats.ready)

func get_corridor_stats() -> Dictionary:
	return _build_stats.duplicate(true)
