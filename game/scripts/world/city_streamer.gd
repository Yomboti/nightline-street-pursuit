extends Node3D
class_name NightlineCityStreamer

@export var player_path: NodePath = NodePath("../Car")
@export_range(32.0, 256.0, 8.0) var sector_length: float = 64.0
@export_range(1, 4, 1) var sectors_behind: int = 2
@export_range(2, 6, 1) var sectors_ahead: int = 3
@export var world_seed: int = 9137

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

func get_stream_stats() -> Dictionary:
	return {
		"center_sector": _last_center,
		"active_sectors": _active_sectors.size(),
		"created_sectors": _created_sector_count,
		"released_sectors": _released_sector_count,
		"peak_active_sectors": _peak_active_sector_count
	}
