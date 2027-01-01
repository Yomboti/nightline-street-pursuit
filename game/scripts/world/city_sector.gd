extends Node3D
class_name NightlineCitySector

@export var sector_index: int = 0
@export var sector_length: float = 64.0
@export var road_width: float = 8.0
@export var world_seed: int = 9137

func _ready() -> void:
	_build_road()
	_build_buildings()
	_build_lamps()
	_build_lane_markings()

func _build_road() -> void:
	var road := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(road_width, 0.22, sector_length)
	road.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.045, 0.05, 0.075)
	material.roughness = 0.78
	material.metallic = 0.08
	road.material_override = material
	road.position = Vector3(0.0, -0.12, sector_length * 0.5)
	add_child(road)

	var sidewalk_material := StandardMaterial3D.new()
	sidewalk_material.albedo_color = Color(0.12, 0.13, 0.17)
	sidewalk_material.roughness = 0.9
	for side in [-1.0, 1.0]:
		var sidewalk := MeshInstance3D.new()
		var sidewalk_mesh := BoxMesh.new()
		sidewalk_mesh.size = Vector3(1.5, 0.28, sector_length)
		sidewalk.mesh = sidewalk_mesh
		sidewalk.material_override = sidewalk_material
		sidewalk.position = Vector3(side * (road_width * 0.5 + 0.75), -0.03, sector_length * 0.5)
		add_child(sidewalk)

func _build_buildings() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + sector_index * 7919
	var building_mesh := BoxMesh.new()
	building_mesh.size = Vector3.ONE
	var building_material := StandardMaterial3D.new()
	building_material.albedo_color = Color(0.035, 0.04, 0.075)
	building_material.roughness = 0.86
	building_material.metallic = 0.12

	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = building_mesh
	multi.instance_count = 18
	for i in range(multi.instance_count):
		var side := -1.0 if i % 2 == 0 else 1.0
		var width := rng.randf_range(3.5, 6.5)
		var height := rng.randf_range(5.0, 17.0)
		var depth := rng.randf_range(5.0, 10.0)
		var x := side * (road_width * 0.5 + rng.randf_range(4.0, 8.0))
		var z := rng.randf_range(2.0, sector_length - 2.0)
		var basis := Basis().scaled(Vector3(width, height, depth))
		multi.set_instance_transform(i, Transform3D(basis, Vector3(x, height * 0.5, z)))
	var buildings := MultiMeshInstance3D.new()
	buildings.multimesh = multi
	buildings.material_override = building_material
	add_child(buildings)

	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.05, 0.75, 0.95)
	window_material.emission_enabled = true
	window_material.emission = Color(0.02, 0.42, 0.85)
	window_material.emission_energy_multiplier = 1.1
	for side in [-1.0, 1.0]:
		for row in range(5):
			for column in range(3):
				if rng.randf() < 0.22:
					continue
				var window := MeshInstance3D.new()
				var window_mesh := BoxMesh.new()
				window_mesh.size = Vector3(0.48, 0.62, 0.07)
				window.mesh = window_mesh
				window.material_override = window_material
				window.position = Vector3(
					side * (road_width * 0.5 + 5.0 + float(column) * 1.2),
					1.8 + float(row) * 1.45,
					5.0 + float(row * 7 + column * 3) + float(sector_index % 2) * 2.0
				)
				add_child(window)

func _build_lamps() -> void:
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.12, 0.14, 0.2)
	var glow_material := StandardMaterial3D.new()
	glow_material.albedo_color = Color(1.0, 0.68, 0.32)
	glow_material.emission_enabled = true
	glow_material.emission = Color(1.0, 0.42, 0.12)
	glow_material.emission_energy_multiplier = 2.2
	for z in [12.0, 44.0]:
		for side in [-1.0, 1.0]:
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.055
			pole_mesh.bottom_radius = 0.08
			pole_mesh.height = 4.2
			pole.mesh = pole_mesh
			pole.material_override = pole_material
			pole.position = Vector3(side * (road_width * 0.5 + 1.2), 2.1, z)
			add_child(pole)
			var glow := MeshInstance3D.new()
			var glow_mesh := SphereMesh.new()
			glow_mesh.radius = 0.16
			glow_mesh.height = 0.32
			glow.mesh = glow_mesh
			glow.material_override = glow_material
			glow.position = Vector3(side * (road_width * 0.5 + 1.2), 4.15, z)
			add_child(glow)

func _build_lane_markings() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.58, 0.68, 0.78)
	material.emission_enabled = true
	material.emission = Color(0.12, 0.18, 0.28)
	material.emission_energy_multiplier = 0.3
	for z in range(3, int(sector_length), 6):
		var dash := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.075, 0.025, 1.7)
		dash.mesh = mesh
		dash.material_override = material
		dash.position = Vector3(0.0, 0.015, float(z))
		add_child(dash)
