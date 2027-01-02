extends Node
class_name NightlineWorldDirector

const RouteGraph = preload("res://scripts/world/world_route_graph.gd")

@export var streamer_path: NodePath = NodePath("../CityStream")
@export var climate_path: NodePath = NodePath("../ClimateController")
var _graph: Dictionary = {}
var _streamer: Node
var _climate: Node
var _active_city := "LOC-MET"
var _last_route: Array[String] = []

func _ready() -> void:
	_streamer = get_node_or_null(streamer_path)
	_climate = get_node_or_null(climate_path)
	_graph = RouteGraph.load_graph()
	var errors := RouteGraph.validate_graph(_graph)
	if not errors.is_empty():
		push_error("[NIGHTLINE][WORLD] Invalid regional graph: %s" % str(errors))
		return
	print("[NIGHTLINE][WORLD] director ready cities=%d corridors=%d" % [_graph.cities.size(), _graph.corridors.size()])

func get_city_route(from_city: String, to_city: String) -> Array[String]:
	return [] if _graph.is_empty() else RouteGraph.find_city_path(_graph, from_city, to_city)

func get_corridor_route(from_city: String, to_city: String) -> Array[Dictionary]:
	return [] if _graph.is_empty() else RouteGraph.find_corridor_path(_graph, from_city, to_city)

func travel_to_city(next_city_id: String) -> bool:
	if _graph.is_empty():
		return false
	var path := get_city_route(_active_city, next_city_id)
	if path.is_empty():
		return false
	if _streamer != null and not bool(_streamer.call("set_city_profile", next_city_id)):
		return false
	if _climate != null:
		_climate.call("set_city_weather", next_city_id, 30.0)
	var previous := _active_city
	_active_city = next_city_id
	_last_route = path
	print("[NIGHTLINE][WORLD] travel from=%s to=%s path=%s" % [previous, next_city_id, "->".join(path)])
	return true

func get_active_city_id() -> String:
	return _active_city

func get_last_route() -> Array[String]:
	return _last_route.duplicate()
