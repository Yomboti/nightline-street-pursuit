extends Node3D
class_name NightlineCityStreamer

const CityIdentity = preload("res://scripts/world/city_identity.gd")

@export var player_path: NodePath = NodePath("../Car")
@export_range(32.0, 256.0, 8.0) var sector_length: float = 64.0
@export_range(1, 4, 1) var sectors_behind: int = 2
@export_range(2, 6, 1) var sectors_ahead: int = 3
@export var world_seed: int = 9137
@export_enum("LOC-MET", "LOC-COS", "LOC-IND", "LOC-SIE", "LOC-VAL", "LOC-ANT") var city_id: String = "LOC-MET"

var _player: Node3D
var _active_sectors: Dictionary = {}
var _last_center: int = 2147483647
var _created_sector_count: int = 0
var _released_sector_count: int = 0
var _peak_active_sector_count: int = 0

func _ready() -> void:
	_player = get_node_or_null(player_path) as Node3D
	if _player == null:
		push_error("[NIGHTLINE][WORLD] City streamer could not find player node")
		NightlineLog.error("CITY_STREAM missing player node")
		return
	_update_stream(true)

func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var center := int(floor(_player.global_position.z / sector_length))
	if center != _last_center:
		_update_stream(false)

func _update_stream(force: bool) -> void:
	var center := int(floor(_player.global_position.z / sector_length))
	if not force and center == _last_center:
		return
	_last_center = center
	var wanted: Dictionary = {}
	for index in range(center - sectors_behind, center + sectors_ahead + 1):
		wanted[index] = true
		if not _active_sectors.has(index):
			var sector := Node3D.new()
			sector.set_script(load("res://scripts/world/city_sector.gd"))
			sector.set("sector_index", index)
			sector.set("sector_length", sector_length)
			sector.set("world_seed", world_seed)
			sector.set("city_id", city_id)
			sector.name = "CitySector_%05d" % index
			sector.position.z = float(index) * sector_length
			add_child(sector)
			_active_sectors[index] = sector
			_created_sector_count += 1
	for key in _active_sectors.keys():
		if not wanted.has(key):
			var old_sector: Node3D = _active_sectors[key]
			_active_sectors.erase(key)
			_released_sector_count += 1
			old_sector.queue_free()
	_peak_active_sector_count = maxi(_peak_active_sector_count, _active_sectors.size())
	NightlineLog.info("CITY_STREAM center=%d active=%d created=%d released=%d peak=%d" % [center, _active_sectors.size(), _created_sector_count, _released_sector_count, _peak_active_sector_count])
	var visual := get_world_visual_stats()
	NightlineLog.info("CITY_VISUAL sectors=%d buildings=%d windows=%d trees=%d lamps=%d props=%d" % [int(visual.sectors), int(visual.buildings), int(visual.windows), int(visual.trees), int(visual.street_lamps), int(visual.street_props)])

func set_city_profile(next_city_id: String) -> bool:
	# The narrative/world director can switch the active city without hardcoding
	# global coordinates or inter-city distances while §21 remains unresolved.
	if not CityIdentity.get_city_ids().has(next_city_id):
		return false
	if city_id == next_city_id:
		return true
	city_id = next_city_id
	var indices: Array = _active_sectors.keys()
	for sector_value in _active_sectors.values():
		var old_sector := sector_value as Node3D
		if old_sector != null:
			old_sector.queue_free()
	_active_sectors.clear()
	for index_value in indices:
		var index := int(index_value)
		var sector := Node3D.new()
		sector.set_script(load("res://scripts/world/city_sector.gd"))
		sector.set("sector_index", index)
		sector.set("sector_length", sector_length)
		sector.set("world_seed", world_seed)
		sector.set("city_id", city_id)
		sector.name = "CitySector_%05d" % index
		sector.position.z = float(index) * sector_length
		add_child(sector)
		_active_sectors[index] = sector
	_created_sector_count += 1
	_peak_active_sector_count = maxi(_peak_active_sector_count, _active_sectors.size())
	NightlineLog.info("CITY_PROFILE changed=%s sectors=%d" % [city_id, _active_sectors.size()])
	return true

func get_world_visual_stats() -> Dictionary:
	var totals := {"sectors": _active_sectors.size(), "buildings": 0, "windows": 0, "trees": 0, "street_lamps": 0, "street_props": 0, "landmark_elements": 0}
	for sector_value in _active_sectors.values():
		var sector := sector_value as Node
		if sector == null or not sector.has_method("get_visual_stats"):
			continue
		var stats: Dictionary = sector.call("get_visual_stats")
		for key in ["buildings", "windows", "trees", "street_lamps", "street_props", "landmark_elements"]:
			totals[key] = int(totals[key]) + int(stats.get(key, 0))
	return totals

func get_sector_road_stats() -> Dictionary:
	var totals := {"sectors_with_road": 0, "road_meshes": 0, "road_length_local": 0.0, "road_collisions": 0}
	for sector_value in _active_sectors.values():
		var sector := sector_value as Node
		if sector == null or not sector.has_method("get_visual_stats"):
			continue
		var stats: Dictionary = sector.call("get_visual_stats")
		if int(stats.get("road_meshes", 0)) > 0:
			totals["sectors_with_road"] = int(totals["sectors_with_road"]) + 1
		totals["road_meshes"] = int(totals["road_meshes"]) + int(stats.get("road_meshes", 0))
		totals["road_length_local"] = float(totals["road_length_local"]) + float(stats.get("road_length_local", 0.0))
		if bool(stats.get("road_collision", false)):
			totals["road_collisions"] = int(totals["road_collisions"]) + 1
	return totals


func get_road_continuity_stats() -> Dictionary:
	var indices: Array = _active_sectors.keys()
	indices.sort()
	var stats := {"adjacent_pairs": 0, "misaligned_pairs": 0, "max_gap_m": 0.0, "road_width_mismatches": 0, "elevation_mismatches": 0, "max_elevation_gap_m": 0.0, "terrain_edge_samples": 0, "terrain_edge_mismatches": 0, "max_terrain_edge_gap_m": 0.0, "sectors_checked": 0}
	for index_value in indices:
		var sector := _active_sectors[index_value] as Node3D
		if sector == null or not sector.has_method("get_visual_stats"):
			continue
		var sector_stats: Dictionary = sector.call("get_visual_stats")
		if int(sector_stats.get("road_meshes", 0)) <= 0:
			continue
		stats["sectors_checked"] = int(stats["sectors_checked"]) + 1
	for pair_index in range(indices.size() - 1):
		var current_index := int(indices[pair_index])
		var next_index := int(indices[pair_index + 1])
		if next_index != current_index + 1:
			continue
		var current_sector := _active_sectors[current_index] as Node3D
		var next_sector := _active_sectors[next_index] as Node3D
		if current_sector == null or next_sector == null:
			continue
		var current_stats: Dictionary = current_sector.call("get_visual_stats")
		var next_stats: Dictionary = next_sector.call("get_visual_stats")
		if int(current_stats.get("road_meshes", 0)) <= 0 or int(next_stats.get("road_meshes", 0)) <= 0:
			continue
		var current_end := current_sector.global_position.z + float(current_stats.get("road_end_local_z", sector_length))
		var next_start := next_sector.global_position.z + float(next_stats.get("road_start_local_z", 0.0))
		var gap := absf(next_start - current_end)
		stats["adjacent_pairs"] = int(stats["adjacent_pairs"]) + 1
		stats["max_gap_m"] = maxf(float(stats["max_gap_m"]), gap)
		if gap > 0.01:
			stats["misaligned_pairs"] = int(stats["misaligned_pairs"]) + 1
		if absf(float(current_stats.get("road_width", 0.0)) - float(next_stats.get("road_width", 0.0))) > 0.001:
			stats["road_width_mismatches"] = int(stats["road_width_mismatches"]) + 1
		var current_terrain := current_sector.get_node_or_null("Terrain")
		var next_terrain := next_sector.get_node_or_null("Terrain")
		if current_terrain != null and next_terrain != null:
			var current_height := float(current_terrain.call("get_height_at", 0.0, sector_length))
			var next_height := float(next_terrain.call("get_height_at", 0.0, 0.0))
			var elevation_gap := absf(current_height - next_height)
			stats["max_elevation_gap_m"] = maxf(float(stats["max_elevation_gap_m"]), elevation_gap)
			if elevation_gap > 0.01:
				stats["elevation_mismatches"] = int(stats["elevation_mismatches"]) + 1
			# Compare the complete terrain edge, not only the road centerline.
			var edge_half_width := minf(float(current_terrain.get("half_width")), float(next_terrain.get("half_width")))
			for edge_sample in range(9):
				var sample_x := lerpf(-edge_half_width, edge_half_width, float(edge_sample) / 8.0)
				var current_edge_height := float(current_terrain.call("get_height_at", sample_x, sector_length))
				var next_edge_height := float(next_terrain.call("get_height_at", sample_x, 0.0))
				var edge_gap := absf(current_edge_height - next_edge_height)
				stats["terrain_edge_samples"] = int(stats["terrain_edge_samples"]) + 1
				stats["max_terrain_edge_gap_m"] = maxf(float(stats["max_terrain_edge_gap_m"]), edge_gap)
				if edge_gap > 0.01:
					stats["terrain_edge_mismatches"] = int(stats["terrain_edge_mismatches"]) + 1
	return stats

func get_active_city_id() -> String:
	return city_id

func get_stream_stats() -> Dictionary:
	return {
		"center_sector": _last_center,
		"active_sectors": _active_sectors.size(),
		"created_sectors": _created_sector_count,
		"released_sectors": _released_sector_count,
		"peak_active_sectors": _peak_active_sector_count
	}
