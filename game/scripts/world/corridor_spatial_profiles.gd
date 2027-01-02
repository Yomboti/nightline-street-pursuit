extends RefCounted
class_name NightlineCorridorSpatialProfiles

# Base profiles are authored in corridor-local metres.
# Runtime registration maps their horizontal trace and reconciles elevation between shared city anchors.
const PROFILES := {
	"RTE-01": {"points":[Vector3(0,0,0),Vector3(110,8,520),Vector3(240,18,1120),Vector3(180,22,1680),Vector3(-40,19,2250),Vector3(-260,15,2840),Vector3(-320,10,3420),Vector3(-180,4,4050),Vector3(0,0,4650)],"transition_start":0.25,"transition_end":0.75,"structure_start":0.34,"structure_end":0.46,"structure_type":"tunnel","banking":0.045,"design_note":"Coastal sweep; tunnel is a defined local subspan."},
	"RTE-02": {"points":[Vector3(0,0,0),Vector3(90,3,430),Vector3(260,7,920),Vector3(420,9,1480),Vector3(390,8,2050),Vector3(210,5,2600),Vector3(0,0,3220)],"transition_start":0.2,"transition_end":0.8,"structure_start":0.25,"structure_end":0.72,"structure_type":"bridge","banking":0.025,"design_note":"Freight viaduct local alignment."},
	"RTE-03": {"points":[Vector3(0,0,0),Vector3(-130,4,510),Vector3(-260,9,1040),Vector3(-180,12,1580),Vector3(40,10,2140),Vector3(240,7,2700),Vector3(180,2,3730),Vector3(0,0,4393)],"transition_start":0.25,"transition_end":0.78,"structure_start":0.58,"structure_end":0.72,"structure_type":"tunnel","banking":0.035,"design_note":"Dry-valley approach and stone tunnel subspan."},
	"RTE-04": {"points":[Vector3(0,0,0),Vector3(-100,42,520),Vector3(-260,88,1080),Vector3(-180,132,1640),Vector3(80,178,2220),Vector3(300,224,2780),Vector3(220,268,3340),Vector3(0,310,3920),Vector3(-180,352,4520),Vector3(-80,390,5120)],"transition_start":0.2,"transition_end":0.82,"structure_start":0.48,"structure_end":0.61,"structure_type":"bridge","secondary_structure_type":"tunnel","secondary_structure_start":0.84,"secondary_structure_end":0.95,"banking":0.055,"design_note":"Mountain ascent; primary viaduct followed by the authored rock-tunnel subspan."},
	"RTE-05": {"points":[Vector3(0,0,0),Vector3(180,2,480),Vector3(420,4,980),Vector3(680,5,1500),Vector3(820,4,2040),Vector3(640,2,2580),Vector3(360,0,3120),Vector3(0,0,3640)],"transition_start":0.3,"transition_end":0.7,"structure_start":0.18,"structure_end":0.82,"structure_type":"bridge","banking":0.02,"design_note":"Bay crossing; bridge occupies central local span."},
	"RTE-06": {"points":[Vector3(0,0,0),Vector3(-180,18,520),Vector3(-340,38,1080),Vector3(-280,62,1640),Vector3(-40,88,2200),Vector3(220,116,2760),Vector3(340,144,3320),Vector3(180,172,4268),Vector3(0,198,4884)],"transition_start":0.22,"transition_end":0.82,"structure_start":0.0,"structure_end":0.0,"structure_type":"none","banking":0.05,"design_note":"Quarry-to-forest climb; natural pass, no artificial structure."},
	"RTE-07": {"points":[Vector3(0,0,0),Vector3(180,-48,520),Vector3(360,-98,1080),Vector3(260,-148,1640),Vector3(0,-198,2200),Vector3(-260,-248,2760),Vector3(-340,-298,4150),Vector3(-160,-348,4850),Vector3(0,-398,5550)],"transition_start":0.18,"transition_end":0.85,"structure_start":0.0,"structure_end":0.0,"structure_type":"none","banking":0.06,"design_note":"Plateau descent through curved natural gorge."},
	"RTE-08": {"points":[Vector3(0,0,0),Vector3(-160,-8,520),Vector3(-300,-18,1080),Vector3(-220,-28,1640),Vector3(20,-38,2200),Vector3(260,-48,2760),Vector3(300,-58,3984),Vector3(120,-68,4656),Vector3(0,-78,5328)],"transition_start":0.25,"transition_end":0.76,"structure_start":0.43,"structure_end":0.57,"structure_type":"tunnel","banking":0.04,"design_note":"Canyon highway; border tunnel local subspan."}
}

static func get_profile(corridor_id: String) -> Dictionary:
	if not PROFILES.has(corridor_id):
		return {}
	return PROFILES[corridor_id].duplicate(true)


static func get_world_registered_points(corridor_id: String) -> PackedVector3Array:
	var local_profile := get_profile(corridor_id)
	var local_points: PackedVector3Array = local_profile.get("points", PackedVector3Array())
	if local_points.size() < 2:
		return local_points
	var geography_file := FileAccess.open("res://data/world/world_geography_layout.json", FileAccess.READ)
	if geography_file == null:
		return local_points
	var geography_value: Variant = JSON.parse_string(geography_file.get_as_text())
	geography_file.close()
	if not geography_value is Dictionary:
		return local_points
	var geography: Dictionary = geography_value
	var routes: Array = geography.get("corridors", [])
	for route_value in routes:
		if not route_value is Dictionary:
			continue
		var route: Dictionary = route_value
		if str(route.get("id", "")) != corridor_id:
			continue
		var path_values: Array = route.get("primary_path_km", [])
		if path_values.size() < 2:
			return local_points
		var world_path := PackedVector3Array()
		for value in path_values:
			if not value is Array:
				return local_points
			var coordinate: Array = value
			if coordinate.size() != 2:
				return local_points
			# Map X=east and Z=north; JSON stores both axes in kilometres.
			world_path.append(Vector3(float(coordinate[0]) * 1000.0, 0.0, float(coordinate[1]) * 1000.0))
		var cumulative := PackedFloat32Array([0.0])
		var world_length := 0.0
		for index in range(world_path.size() - 1):
			world_length += world_path[index].distance_to(world_path[index + 1])
			cumulative.append(world_length)
		if world_length <= 1.0:
			return local_points
		var local_cumulative := PackedFloat32Array([0.0])
		var local_horizontal_length := 0.0
		for index in range(local_points.size() - 1):
			var local_delta := Vector2(local_points[index + 1].x - local_points[index].x, local_points[index + 1].z - local_points[index].z)
			local_horizontal_length += local_delta.length()
			local_cumulative.append(local_horizontal_length)
		var from_city := str(route.get("from", ""))
		var to_city := str(route.get("to", ""))
		var start_elevation := _get_city_elevation(geography, from_city, local_points[0].y)
		var end_elevation := _get_city_elevation(geography, to_city, local_points[local_points.size() - 1].y)
		var start_elevation_adjustment := start_elevation - local_points[0].y
		var end_elevation_adjustment := end_elevation - local_points[local_points.size() - 1].y
		var registered := PackedVector3Array()
		for index in range(local_points.size()):
			var fraction := local_cumulative[index] / maxf(local_horizontal_length, 0.001)
			var world_point := _world_point_at_distance(world_path, cumulative, world_length * fraction)
			var elevation_adjustment := lerpf(start_elevation_adjustment, end_elevation_adjustment, fraction)
			registered.append(Vector3(world_point.x, local_points[index].y + elevation_adjustment, world_point.z))
		return registered
	return local_points

static func _get_city_elevation(geography: Dictionary, city_id: String, fallback: float) -> float:
	var cities: Array = geography.get("cities", [])
	for city_value in cities:
		if not city_value is Dictionary:
			continue
		var city: Dictionary = city_value
		if str(city.get("id", "")) == city_id:
			return float(city.get("elevation_m", fallback))
	return fallback

static func _world_point_at_distance(path: PackedVector3Array, cumulative: PackedFloat32Array, distance_value: float) -> Vector3:
	for index in range(path.size() - 1):
		if distance_value <= cumulative[index + 1]:
			var segment_length := maxf(0.001, cumulative[index + 1] - cumulative[index])
			return path[index].lerp(path[index + 1], clampf((distance_value - cumulative[index]) / segment_length, 0.0, 1.0))
	return path[path.size() - 1]

static func get_corridor_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for key in PROFILES.keys():
		ids.append(str(key))
	ids.sort()
	return ids

static func sample_subpath(points: PackedVector3Array, start_fraction: float, end_fraction: float) -> PackedVector3Array:
	var result := PackedVector3Array()
	if points.size() < 2 or start_fraction < 0.0 or end_fraction > 1.0 or end_fraction <= start_fraction:
		return result
	var cumulative := PackedFloat32Array([0.0])
	var total := 0.0
	for i in range(points.size() - 1):
		total += points[i].distance_to(points[i + 1])
		cumulative.append(total)
	if total <= 0.01:
		return result
	var start_distance := total * start_fraction
	var end_distance := total * end_fraction
	result.append(_point_at_distance(points, cumulative, start_distance))
	for i in range(1, points.size() - 1):
		if cumulative[i] > start_distance and cumulative[i] < end_distance:
			result.append(points[i])
	result.append(_point_at_distance(points, cumulative, end_distance))
	return result

static func _point_at_distance(points: PackedVector3Array, cumulative: PackedFloat32Array, distance_value: float) -> Vector3:
	for i in range(points.size() - 1):
		if distance_value <= cumulative[i + 1]:
			var span := maxf(0.001, cumulative[i + 1] - cumulative[i])
			return points[i].lerp(points[i + 1], clampf((distance_value - cumulative[i]) / span, 0.0, 1.0))
	return points[points.size() - 1]
