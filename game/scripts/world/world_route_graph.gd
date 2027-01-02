extends RefCounted
class_name NightlineWorldRouteGraph

const GRAPH_PATH := "res://data/world/world_route_graph.json"

static func load_graph() -> Dictionary:
	if not FileAccess.file_exists(GRAPH_PATH):
		push_error("[NIGHTLINE][WORLD] Route graph file is missing: %s" % GRAPH_PATH)
		return {}
	var file := FileAccess.open(GRAPH_PATH, FileAccess.READ)
	if file == null:
		push_error("[NIGHTLINE][WORLD] Could not open route graph: %s" % GRAPH_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		push_error("[NIGHTLINE][WORLD] Route graph root must be a JSON object")
		return {}
	return parsed as Dictionary

static func validate_graph(graph: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var cities: Array = graph.get("cities", [])
	var corridors: Array = graph.get("corridors", [])
	if cities.is_empty():
		errors.append("cities collection is empty")
	if corridors.is_empty():
		errors.append("corridors collection is empty")
	var city_ids := {}
	for city_value in cities:
		if not city_value is Dictionary:
			errors.append("city entry is not an object")
			continue
		var city_id := str(city_value.get("id", ""))
		if city_id.is_empty() or city_ids.has(city_id):
			errors.append("city ID is empty or duplicated: %s" % city_id)
		else:
			city_ids[city_id] = true
	var route_ids := {}
	var adjacency := {}
	for city_id in city_ids.keys():
		adjacency[city_id] = []
	for route_value in corridors:
		if not route_value is Dictionary:
			errors.append("corridor entry is not an object")
			continue
		var route: Dictionary = route_value
		var route_id := str(route.get("id", ""))
		var from_id := str(route.get("from", ""))
		var to_id := str(route.get("to", ""))
		if route_id.is_empty() or route_ids.has(route_id):
			errors.append("corridor ID is empty or duplicated: %s" % route_id)
		else:
			route_ids[route_id] = true
		if not city_ids.has(from_id) or not city_ids.has(to_id) or from_id == to_id:
			errors.append("corridor has invalid endpoints: %s" % route_id)
			continue
		if not bool(route.get("bidirectional", false)):
			errors.append("corridor is not marked bidirectional: %s" % route_id)
		adjacency[from_id].append(to_id)
		adjacency[to_id].append(from_id)
	if not city_ids.has("LOC-MET"):
		errors.append("Metrópolis LOC-MET is missing")
	elif not city_ids.is_empty():
		var visited := {"LOC-MET": true}
		var queue: Array = ["LOC-MET"]
		while not queue.is_empty():
			var current := str(queue.pop_front())
			for neighbor in adjacency.get(current, []):
				if not visited.has(neighbor):
					visited[neighbor] = true
					queue.append(neighbor)
		if visited.size() != city_ids.size():
			errors.append("regional graph is disconnected: %d/%d cities reachable" % [visited.size(), city_ids.size()])
	return errors

static func find_city_path(graph: Dictionary, start_city: String, target_city: String) -> Array[String]:
	var result: Array[String] = []
	if start_city == target_city:
		return [start_city]
	var known := {}
	var adjacency := {}
	for city_value in graph.get("cities", []):
		if city_value is Dictionary:
			var city_id := str(city_value.get("id", ""))
			known[city_id] = true
			adjacency[city_id] = []
	if not known.has(start_city) or not known.has(target_city):
		return result
	for route_value in graph.get("corridors", []):
		if not route_value is Dictionary:
			continue
		var route: Dictionary = route_value
		var from_id := str(route.get("from", ""))
		var to_id := str(route.get("to", ""))
		if not known.has(from_id) or not known.has(to_id):
			continue
		adjacency[from_id].append(to_id)
		if bool(route.get("bidirectional", false)):
			adjacency[to_id].append(from_id)
	var previous := {start_city: ""}
	var queue: Array = [start_city]
	while not queue.is_empty():
		var current := str(queue.pop_front())
		if current == target_city:
			break
		for neighbor in adjacency.get(current, []):
			if not previous.has(neighbor):
				previous[neighbor] = current
				queue.append(neighbor)
	if not previous.has(target_city):
		return result
	var cursor := target_city
	while not cursor.is_empty():
		result.push_front(cursor)
		cursor = str(previous.get(cursor, ""))
	return result
