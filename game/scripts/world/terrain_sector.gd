extends Node3D
class_name NightlineTerrainSector

@export var city_id := "LOC-MET"
@export var sector_index := 0
@export var sector_length := 64.0
@export var world_seed := 9137
@export var half_width := 72.0
@export var grid_step := 8.0
@export var transition_enabled := false
@export var transition_from_city := "LOC-MET"
@export var transition_to_city := "LOC-COS"
@export var transition_start_z := 0.0
@export var transition_end_z := 64.0

var _min_height := 0.0
var _max_height := 0.0
var _sample_count := 0

func _ready() -> void:
	_build_surface()

func get_height_at(x: float, local_z: float) -> float:
	if transition_enabled:
		return get_transition_height_at(x, local_z, transition_from_city, transition_to_city, transition_start_z, transition_end_z)
	return _height_for_profile(city_id, x, local_z)

func get_transition_height_at(x: float, local_z: float, from_city: String, to_city: String, blend_start_z: float, blend_end_z: float) -> float:
	var start := minf(blend_start_z, blend_end_z)
	var finish := maxf(blend_start_z, blend_end_z)
	var span := maxf(0.001, finish - start)
	var blend_t := clampf((local_z - start) / span, 0.0, 1.0)
	var smooth_blend := blend_t * blend_t * (3.0 - 2.0 * blend_t)
	var from_height := _height_for_profile(from_city, x, local_z)
	var to_height := _height_for_profile(to_city, x, local_z)
	return lerpf(from_height, to_height, smooth_blend)

func get_transition_blend(local_z: float, blend_start_z: float, blend_end_z: float) -> float:
	var start := minf(blend_start_z, blend_end_z)
	var finish := maxf(blend_start_z, blend_end_z)
	var span := maxf(0.001, finish - start)
	var t := clampf((local_z - start) / span, 0.0, 1.0)
	var blend := t * t * (3.0 - 2.0 * t)
	return 1.0 - blend if blend_end_z < blend_start_z else blend

func _height_for_profile(profile_city_id: String, x: float, local_z: float) -> float:
	var global_z := float(sector_index) * sector_length + local_z
	var profile := _relief_profile_for(profile_city_id)
	var amplitude := float(profile.get("amplitude", 1.0))
	var frequency := float(profile.get("frequency", 0.035))
	var phase := float(posmod(world_seed + absi(profile_city_id.hash()), 997)) * 0.013
	var broad := sin(global_z * frequency + phase) * amplitude
	var secondary := sin(global_z * frequency * 2.17 + phase * 0.7) * amplitude * 0.28
	var cross := cos(x * 0.045 + phase) * amplitude * 0.16
	var raw := float(profile.get("base", 0.0)) + broad + secondary + cross
	match profile_city_id:
		"LOC-SIE":
			var ridge := pow(1.0 - absf(sin(global_z * frequency * 0.72 + phase * 1.4)), 2.0)
			raw += ridge * amplitude * 0.72
		"LOC-VAL":
			var dune_wave := sin(global_z * frequency * 0.62 + x * 0.072 + phase)
			var cross_dune := sin(x * 0.095 + phase * 1.7)
			raw += (dune_wave * 0.58 + cross_dune * 0.42) * amplitude * 0.7
		"LOC-COS":
			var cliff_t := clampf((x - 18.0) / 34.0, 0.0, 1.0)
			var cliff_blend := cliff_t * cliff_t * (3.0 - 2.0 * cliff_t)
			raw -= cliff_blend * amplitude * 1.25
	var blend_t := clampf((absf(x) - 5.5) / (19.0 - 5.5), 0.0, 1.0)
	var blend := blend_t * blend_t * (3.0 - 2.0 * blend_t)
	var center_raw := float(profile.get("base", 0.0)) + broad + secondary + cos(phase) * amplitude * 0.16
	return lerpf(center_raw, raw, blend)

func get_terrain_stats() -> Dictionary:
	return {"city_id":city_id,"min_height":_min_height,"max_height":_max_height,"height_range":_max_height-_min_height,"samples":_sample_count,"collision_created":get_node_or_null("TerrainCollision/TerrainShape") != null}

func _relief_profile() -> Dictionary:
	return _relief_profile_for(city_id)

func _relief_profile_for(profile_city_id: String) -> Dictionary:
	match profile_city_id:
		"LOC-SIE": return {"base":18.0,"amplitude":10.0,"frequency":0.026}
		"LOC-VAL": return {"base":4.0,"amplitude":2.8,"frequency":0.019}
		"LOC-COS": return {"base":1.2,"amplitude":1.5,"frequency":0.031}
		"LOC-IND": return {"base":0.5,"amplitude":1.8,"frequency":0.038}
		"LOC-ANT": return {"base":1.0,"amplitude":1.2,"frequency":0.029}
		_: return {"base":0.8,"amplitude":2.0,"frequency":0.034}

func _build_surface() -> void:
	var profile := _relief_profile()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#31483c") if city_id != "LOC-VAL" else Color("#8a6949")
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.98
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var x_steps := int(ceil(half_width * 2.0 / grid_step))
	var z_steps := int(ceil(sector_length / grid_step))
	var width_count := x_steps + 1
	for zi in range(z_steps + 1):
		var z := minf(float(zi) * grid_step, sector_length)
		for xi in range(width_count):
			var x := -half_width + float(xi) * grid_step
			var y := get_height_at(x, z)
			_min_height = minf(_min_height, y) if _sample_count > 0 else y
			_max_height = maxf(_max_height, y) if _sample_count > 0 else y
			_sample_count += 1
			vertices.append(Vector3(x, y - 0.12, z))
			var biome_color := _biome_color(city_id)
			if transition_enabled:
				biome_color = _biome_color(transition_from_city).lerp(_biome_color(transition_to_city), get_transition_blend(z, transition_start_z, transition_end_z))
			colors.append(biome_color)
			var left_height := get_height_at(x - grid_step, z)
			var right_height := get_height_at(x + grid_step, z)
			var back_height := get_height_at(x, z - grid_step)
			var forward_height := get_height_at(x, z + grid_step)
			var normal := Vector3(left_height - right_height, 2.0 * grid_step, back_height - forward_height).normalized()
			normals.append(normal)
	for zi in range(z_steps):
		for xi in range(x_steps):
			var a := zi * width_count + xi
			var b := a + 1
			var c := a + width_count
			var d := c + 1
			indices.append_array(PackedInt32Array([a,c,b,b,c,d]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var surface := MeshInstance3D.new()
	surface.name = "TerrainSurface"
	surface.mesh = mesh
	surface.material_override = material
	add_child(surface)
	var body := StaticBody3D.new()
	body.name = "TerrainCollision"
	var shape := CollisionShape3D.new()
	shape.name = "TerrainShape"
	shape.shape = mesh.create_trimesh_shape()
	body.add_child(shape)
	add_child(body)

func _biome_color(profile_city_id: String) -> Color:
	match profile_city_id:
		"LOC-COS": return Color("#77716a")
		"LOC-IND": return Color("#55534d")
		"LOC-SIE": return Color("#53665a")
		"LOC-VAL": return Color("#8a6949")
		"LOC-ANT": return Color("#716553")
		_: return Color("#31483c")
