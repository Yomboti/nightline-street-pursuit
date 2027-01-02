extends Node3D
class_name NightlineCitySector

const CityIdentity = preload("res://scripts/world/city_identity.gd")
const PhysicalCorridor = preload("res://scripts/world/physical_corridor.gd")
const TerrainSector = preload("res://scripts/world/terrain_sector.gd")

@export var sector_index: int = 0
@export var sector_length: float = 64.0
@export var road_width: float = 8.0
@export var world_seed: int = 9137
@export var city_id: String = "LOC-MET"

var _visual_stats: Dictionary = {}
var _layout_seed: int = 0

var _terrain: Node

func _ready() -> void:
	_terrain = TerrainSector.new()
	_terrain.name = "Terrain"
	_terrain.set("city_id", city_id)
	_terrain.set("sector_index", sector_index)
	_terrain.set("sector_length", sector_length)
	_terrain.set("world_seed", world_seed)
	add_child(_terrain)
	_build_road()
	_build_architecture()
	_build_street_life()
	_build_city_landmark()
	_visual_stats = {"buildings": 18, "windows": _window_total, "trees": 8, "street_lamps": 8, "street_props": _prop_total, "landmark_elements": _landmark_total, "facade_band_instances": _facade_band_total, "balcony_instances": _balcony_total, "balcony_rail_instances": _balcony_rail_total, "industrial_pipe_instances": _industrial_pipe_total, "city_id": city_id, "building_height_max": _building_height_max, "road_meshes": _road_mesh_count, "road_length_local": _road_length_local, "road_collision": _road_collision_created, "road_corridor_id": _road_corridor_id, "road_width": road_width, "road_start_local_z": 0.0, "road_end_local_z": sector_length, "terrain_height_range": float(_terrain.call("get_terrain_stats").get("height_range", 0.0)), "terrain_collision": _terrain.get_node_or_null("TerrainCollision/TerrainShape") != null}
	NightlineLog.info("CITY_ART sector=%d buildings=18 windows=%d trees=8 lamps=8 props=%d" % [sector_index, _window_total, _prop_total])

var _road_mesh_count := 0
var _road_length_local := 0.0
var _road_collision_created := false
var _road_corridor_id := ""
var _window_total := 0
var _prop_total := 0
var _building_height_max := 0.0
var _facade_band_total := 0
var _balcony_total := 0
var _balcony_rail_total := 0
var _industrial_pipe_total := 0

func get_visual_stats() -> Dictionary:
	return _visual_stats.duplicate()

func get_layout_seed() -> int:
	return _layout_seed

func _mat(color: Color, rough: float = 0.8, metal: float = 0.0, glow: Color = Color.BLACK, power: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if power > 0.0:
		m.emission_enabled = true
		m.emission = glow
		m.emission_energy_multiplier = power
	return m

func _xf(pos: Vector3, scale: Vector3 = Vector3.ONE, yaw: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(scale), pos)

func _batch(label: String, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = mm
	node.material_override = material
	add_child(node)

func _build_road() -> void:
	var profile := CityIdentity.get_profile(city_id)
	var road_color: Color = profile.get("road", Color("#111821"))
	var sidewalk_color: Color = profile.get("sidewalk", Color("#30313a"))
	var accent: Color = profile.get("accent", Color("#36a9c4"))
	# R38: physical corridor integrated per streamed sector (local straight profile only;
	# no global coordinates/distances invented). Guardrails stay off inside city sectors
	# (sidewalks/curbs instead); centerline + trimesh collision come from the generator.
	_road_corridor_id = "SECTOR-%s-%d" % [city_id, sector_index]
	var corridor := PhysicalCorridor.new()
	corridor.name = "PhysicalRoad_%s" % _road_corridor_id
	corridor.corridor_id = _road_corridor_id
	corridor.road_width = road_width
	corridor.shoulder_width = 1.2
	corridor.asphalt_color = road_color.lightened(0.22)
	corridor.shoulder_color = sidewalk_color
	corridor.edge_line_color = accent.lightened(0.35)
	corridor.centerline_enabled = true
	corridor.guardrails_enabled = false
	corridor.banking_per_meter = 0.045 if city_id in ["LOC-SIE", "LOC-VAL"] else 0.02
	corridor.chevrons_enabled = city_id in ["LOC-SIE", "LOC-VAL", "LOC-IND"]
	corridor.build_collision = true
	var road_points := PackedVector3Array()
	for sample in range(9):
		var z := sector_length * float(sample) / 8.0
		road_points.append(Vector3(0.0, float(_terrain.call("get_height_at", 0.0, z)) + 0.06, z))
	corridor.points = road_points
	add_child(corridor)
	var road_stats: Dictionary = corridor.call("get_build_stats")
	_road_mesh_count = int(road_stats.get("mesh_count", 0))
	_road_length_local = float(road_stats.get("road_length_local", 0.0))
	_road_collision_created = bool(road_stats.get("collision_created", false))
	for side in [-1.0,1.0]:
		var walk := MeshInstance3D.new()
		var walk_mesh := BoxMesh.new()
		walk_mesh.size = Vector3(3.4,0.28,sector_length)
		walk.mesh = walk_mesh
		walk.material_override = _mat(sidewalk_color,0.92)
		var walk_x: float = float(side)*(road_width*0.5+1.7)
		walk.position = Vector3(walk_x,float(_terrain.call("get_height_at",walk_x,sector_length*0.5))+0.10,sector_length*0.5)
		add_child(walk)
		var curb := MeshInstance3D.new()
		var curb_mesh := BoxMesh.new()
		curb_mesh.size = Vector3(0.22,0.34,sector_length)
		curb.mesh = curb_mesh
		curb.material_override = _mat(Color(0.34,0.36,0.39),0.88)
		var curb_x: float = float(side)*(road_width*0.5+0.08)
		curb.position = Vector3(curb_x,float(_terrain.call("get_height_at",curb_x,sector_length*0.5))+0.17,sector_length*0.5)
		add_child(curb)

func _build_architecture() -> void:
	var rng := RandomNumberGenerator.new()
	_layout_seed = world_seed + sector_index * 7919 + absi(city_id.hash())
	rng.seed = _layout_seed
	var profile := CityIdentity.get_profile(city_id)
	var palette: Array = profile.get("palette", [Color(0.20,0.23,0.29),Color(0.30,0.25,0.22),Color(0.18,0.27,0.31)])
	var mass_mesh := BoxMesh.new()
	mass_mesh.size = Vector3.ONE
	var masses: Array[Transform3D] = []
	var colors: Array[Color] = []
	var lit: Array[Transform3D] = []
	var dark: Array[Transform3D] = []
	var trim: Array[Transform3D] = []
	var roof: Array[Transform3D] = []
	var signs: Array[Transform3D] = []
	var facade_bands: Array[Transform3D] = []
	var balcony_slabs: Array[Transform3D] = []
	var balcony_rails: Array[Transform3D] = []
	var industrial_pipes: Array[Transform3D] = []
	var window_mesh := BoxMesh.new()
	window_mesh.size = Vector3(0.11,0.78,0.82)
	var trim_mesh := BoxMesh.new()
	trim_mesh.size = Vector3(0.13,1.0,0.13)
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.1,0.7,1.3)
	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3(0.14,0.62,2.7)
	for i in range(18):
		var side := -1.0 if i%2==0 else 1.0
		var row := int(i/2)
		var w := rng.randf_range(float(profile.get("width_min",4.8)),float(profile.get("width_max",7.2)))
		var h := rng.randf_range(float(profile.get("height_min",9.0)),float(profile.get("height_max",27.0)))
		_building_height_max = maxf(_building_height_max, h)
		var d := rng.randf_range(5.6,7.0)
		var gap := rng.randf_range(3.2,5.0)
		var z := 3.0+float(row)*7.0+rng.randf_range(-0.7,0.7)
		var x := side*(road_width*0.5+gap+w*0.5)
		var ground_y := float(_terrain.call("get_height_at",x,z))
		masses.append(_xf(Vector3(x,ground_y+h*0.5-0.02,z),Vector3(w,h,d),rng.randf_range(-0.025,0.025)))
		colors.append(palette[rng.randi_range(0,palette.size()-1)])
		var floors := maxi(2,int((h-2.0)/2.7))
		var face := side*(road_width*0.5+gap+0.06)
		for f in range(floors):
			var floor_y := ground_y+1.65+float(f)*2.55
			for c in range(2):
				var p := Vector3(face,floor_y,z+(float(c)-0.5)*d*0.42)
				if rng.randf()<0.58: lit.append(_xf(p))
				else: dark.append(_xf(p))
				_window_total += 1
			for c in [-1.0,1.0]:
				trim.append(_xf(Vector3(face+side*0.07,floor_y,z+c*d*0.34)))
			# R43: low-cost facade articulation, selected by the established city identity.
			if f > 0 and f % 2 == 0 and rng.randf() < 0.72:
				facade_bands.append(_xf(Vector3(face+side*0.09,floor_y-1.18,z),Vector3(1.0,1.0,d*0.88)))
			if city_id in ["LOC-COS","LOC-ANT"] and f > 0 and f % 2 == 0 and rng.randf() < 0.48:
				balcony_slabs.append(_xf(Vector3(face+side*0.48,floor_y-0.48,z),Vector3.ONE))
				balcony_rails.append(_xf(Vector3(face+side*0.92,floor_y+0.12,z),Vector3.ONE))
		if city_id == "LOC-IND":
			industrial_pipes.append(_xf(Vector3(face+side*0.18, ground_y+h*0.5, z-d*0.38),Vector3(1.0,h,1.0)))
		if rng.randf()<0.68:
			signs.append(_xf(Vector3(face+side*0.12,ground_y+minf(h-1.0,4.4),z)))
		roof.append(_xf(Vector3(x,ground_y+h+0.38,z),Vector3.ONE,rng.randf_range(-0.12,0.12)))
	var building_node := MultiMeshInstance3D.new()
	var building_mm := MultiMesh.new()
	building_mm.transform_format = MultiMesh.TRANSFORM_3D
	building_mm.use_colors = true
	building_mm.mesh = mass_mesh
	building_mm.instance_count = masses.size()
	for i in range(masses.size()):
		building_mm.set_instance_transform(i,masses[i])
		building_mm.set_instance_color(i,colors[i])
	building_node.name = "Building_Massings"
	building_node.multimesh = building_mm
	building_node.material_override = _mat(Color.WHITE,0.84,0.1)
	add_child(building_node)
	var window_color: Color = profile.get("window", Color(0.12,0.48,0.95))
	_batch("Window_Glow",window_mesh,_mat(window_color,0.28,0.15,window_color,1.7),lit)
	_batch("Window_Dark",window_mesh,_mat(Color(0.025,0.045,0.065),0.2,0.32),dark)
	_batch("Facade_Pilasters",trim_mesh,_mat(Color(0.48,0.49,0.52),0.62,0.3),trim)
	_batch("Rooftop_Equipment",roof_mesh,_mat(Color(0.12,0.14,0.17),0.75,0.28),roof)
	var accent: Color = profile.get("accent", Color(0.0,0.72,0.92))
	var sign_colors: Array[Color] = [accent,Color(0.95,0.20,0.34),Color(0.95,0.58,0.12),Color(0.45,0.28,1.0)]
	for k in range(sign_colors.size()):
		var group: Array[Transform3D] = []
		for i in range(signs.size()):
			if i%sign_colors.size()==k: group.append(signs[i])
		_batch("Storefront_Sign_%d"%k,sign_mesh,_mat(sign_colors[k],0.3,0.15,sign_colors[k],2.4),group)
	var band_mesh := BoxMesh.new()
	band_mesh.size = Vector3(0.16,0.12,1.0)
	_batch("Facade_Horizontal_Bands",band_mesh,_mat(Color(0.13,0.16,0.19),0.62,0.42),facade_bands)
	var balcony_mesh := BoxMesh.new()
	balcony_mesh.size = Vector3(0.72,0.16,2.65)
	_batch("Coastal_Historic_Balconies",balcony_mesh,_mat(Color(0.30,0.32,0.33),0.58,0.52),balcony_slabs)
	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3(0.10,0.72,2.65)
	_batch("Balcony_Rails",rail_mesh,_mat(Color(0.11,0.14,0.17),0.36,0.78),balcony_rails)
	var pipe_mesh := BoxMesh.new()
	pipe_mesh.size = Vector3(0.16,1.0,0.16)
	_batch("Industrial_Facade_Pipes",pipe_mesh,_mat(Color(0.20,0.22,0.23),0.48,0.82),industrial_pipes)
	_facade_band_total = facade_bands.size()
	_balcony_total = balcony_slabs.size()
	_balcony_rail_total = balcony_rails.size()
	_industrial_pipe_total = industrial_pipes.size()

var _landmark_total := 0

func _build_city_landmark() -> void:
	# Each streamed sector gets a small, city-specific landmark cluster.
	# These are visual identity cues, not claims about the unresolved global map layout.
	var landmark := Node3D.new()
	landmark.name = "CityIdentityLandmark"
	landmark.set_meta("city_id", city_id)
	add_child(landmark)
	var side := 1.0 if posmod(sector_index, 2) == 0 else -1.0
	# Keep the landmark in the pedestrian forecourt, visible from the road and clear of traffic.
	var x := side * 7.2
	var z := sector_length * 0.5
	landmark.position.y = float(_terrain.call("get_height_at", x, z))
	var stone := _mat(Color("#82796d"),0.82,0.08)
	var dark_metal := _mat(Color("#252d33"),0.38,0.72)
	var accent: Color = CityIdentity.get_profile(city_id).get("accent", Color("#36a9c4"))
	var glow := _mat(accent,0.28,0.18,accent,2.2)
	match city_id:
		"LOC-MET":
			_landmark_box(landmark,"Neon_Pylon_Left",Vector3(0.34,8.0,0.42),Vector3(x-1.8,4.0,z),dark_metal)
			_landmark_box(landmark,"Neon_Pylon_Right",Vector3(0.34,8.0,0.42),Vector3(x+1.8,4.0,z),dark_metal)
			_landmark_box(landmark,"Neon_Crown",Vector3(4.0,0.24,0.5),Vector3(x,7.8,z),glow)
			_landmark_box(landmark,"Digital_Sign",Vector3(2.8,1.1,0.12),Vector3(x,6.5,z+0.28),_mat(Color("#102c3c"),0.25,0.3,accent,1.5))
		"LOC-COS":
			var tower := CylinderMesh.new()
			tower.top_radius = 0.48
			tower.bottom_radius = 0.72
			tower.height = 7.0
			_landmark_cylinder(landmark,"Harbor_Lighthouse",tower,Vector3(x,3.5,z),stone)
			var lantern := CylinderMesh.new()
			lantern.top_radius = 0.58
			lantern.bottom_radius = 0.58
			lantern.height = 0.85
			_landmark_cylinder(landmark,"Lighthouse_Lantern",lantern,Vector3(x,7.25,z),glow)
			_landmark_box(landmark,"Harbor_Container",Vector3(3.0,1.5,1.5),Vector3(x+2.8,0.8,z+1.0),_mat(Color("#315c67"),0.72,0.36))
		"LOC-IND":
			var tank := CylinderMesh.new()
			tank.top_radius = 1.25
			tank.bottom_radius = 1.25
			tank.height = 3.8
			_landmark_cylinder(landmark,"Process_Tank",tank,Vector3(x,1.9,z),dark_metal)
			_landmark_cylinder(landmark,"Tank_Rim",_cylinder_mesh(1.34,1.34,0.18),Vector3(x,3.75,z),glow)
			_landmark_box(landmark,"Pipe_Rack",Vector3(4.5,0.18,0.18),Vector3(x+2.3,2.4,z),dark_metal)
			_landmark_box(landmark,"Pipe_Support",Vector3(0.18,2.6,0.18),Vector3(x+0.5,1.3,z),dark_metal)
		"LOC-SIE":
			_landmark_sphere(landmark,"Granite_Outcrop_A",Vector3(x,0.8,z),Vector3(2.3,1.5,1.8),_mat(Color("#626d73"),0.98))
			_landmark_sphere(landmark,"Granite_Outcrop_B",Vector3(x+1.7,0.65,z+1.1),Vector3(1.6,1.2,1.4),_mat(Color("#7b8589"),0.98))
			_landmark_box(landmark,"Pass_Guardrail",Vector3(4.8,0.18,0.22),Vector3(x,1.25,z-1.5),dark_metal)
		"LOC-VAL":
			_landmark_sphere(landmark,"Sand_Dune_A",Vector3(x,0.28,z),Vector3(3.2,0.52,2.2),_mat(Color("#b78b5e"),1.0))
			_landmark_sphere(landmark,"Sand_Dune_B",Vector3(x+2.2,0.22,z+1.1),Vector3(2.3,0.40,1.7),_mat(Color("#d0a36b"),1.0))
			_landmark_box(landmark,"Shade_Canopy",Vector3(4.2,0.12,2.5),Vector3(x,3.0,z),_mat(Color("#74543c"),0.88))
			_landmark_box(landmark,"Canopy_Post",Vector3(0.12,3.0,0.12),Vector3(x-1.8,1.5,z),dark_metal)
		"LOC-ANT":
			_landmark_box(landmark,"Stone_Arch_Left",Vector3(0.65,4.2,0.75),Vector3(x-1.8,2.1,z),stone)
			_landmark_box(landmark,"Stone_Arch_Right",Vector3(0.65,4.2,0.75),Vector3(x+1.8,2.1,z),stone)
			_landmark_box(landmark,"Stone_Arch_Lintel",Vector3(4.2,0.75,0.85),Vector3(x,4.15,z),stone)
			_landmark_cylinder(landmark,"Old_Fountain",_cylinder_mesh(1.0,0.78,0.55),Vector3(x,0.28,z+2.1),_mat(Color("#777d7b"),0.35,0.48))
	_landmark_total = landmark.get_child_count()

func _cylinder_mesh(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	return mesh

func _landmark_box(parent: Node3D, label: String, size: Vector3, position: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = position
	node.material_override = material
	parent.add_child(node)

func _landmark_cylinder(parent: Node3D, label: String, mesh: CylinderMesh, position: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = position
	node.material_override = material
	parent.add_child(node)

func _landmark_sphere(parent: Node3D, label: String, position: Vector3, scale: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	node.mesh = mesh
	node.position = position
	node.scale = scale
	node.material_override = material
	parent.add_child(node)

func _build_street_life() -> void:
	var bollard_mesh := CylinderMesh.new()
	bollard_mesh.top_radius=0.07
	bollard_mesh.bottom_radius=0.09
	bollard_mesh.height=0.85
	var bollards: Array[Transform3D] = []
	var bin_mesh := BoxMesh.new()
	bin_mesh.size=Vector3(0.48,0.82,0.48)
	var bins: Array[Transform3D] = []
	var bench_mesh := BoxMesh.new()
	bench_mesh.size=Vector3(1.6,0.18,0.48)
	var benches: Array[Transform3D] = []
	var poles: Array[Transform3D] = []
	var heads: Array[Transform3D] = []
	var trunks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius=0.055
	pole_mesh.bottom_radius=0.085
	pole_mesh.height=5.8
	var head_mesh := BoxMesh.new()
	head_mesh.size=Vector3(0.34,0.16,1.0)
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius=0.16
	trunk_mesh.bottom_radius=0.22
	trunk_mesh.height=2.2
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius=1.0
	crown_mesh.height=2.0
	for side in [-1.0,1.0]:
		for z in [7.0,23.0,39.0,55.0]:
			var bollard_x: float = float(side)*(road_width*0.5+0.28)
			var bollard_y: float = float(_terrain.call("get_height_at",bollard_x,float(z)))
			bollards.append(_xf(Vector3(bollard_x,bollard_y+0.55,z)))
			var pole_x: float = float(side)*5.35
			var pole_z: float = float(z)+1.0
			var pole_y: float = float(_terrain.call("get_height_at",pole_x,pole_z))
			poles.append(_xf(Vector3(pole_x,pole_y+2.9,pole_z)))
			heads.append(_xf(Vector3(pole_x,pole_y+5.75,pole_z+0.45)))
			var tree_x: float = float(side)*7.35
			var tree_z: float = float(z)+5.0
			var tree_y: float = float(_terrain.call("get_height_at",tree_x,tree_z))
			trunks.append(_xf(Vector3(tree_x,tree_y+1.1,tree_z)))
			crowns.append(_xf(Vector3(tree_x,tree_y+3.25,tree_z),Vector3(1.65,1.8,1.65)))
			var furniture_x: float = float(side)*6.0
			var furniture_z: float = float(z)+2.0
			var furniture_y: float = float(_terrain.call("get_height_at",furniture_x,furniture_z))
			if int(z/16.0)%2==1: bins.append(_xf(Vector3(furniture_x,furniture_y+0.55,furniture_z)))
			else: benches.append(_xf(Vector3(furniture_x,furniture_y+0.42,furniture_z),Vector3.ONE,PI*0.5))
	_batch("Street_Bollards",bollard_mesh,_mat(Color(0.18,0.22,0.27),0.42,0.72),bollards)
	_batch("Street_Bins",bin_mesh,_mat(Color(0.035,0.12,0.15),0.58,0.35),bins)
	_batch("Street_Benches",bench_mesh,_mat(Color(0.22,0.13,0.075),0.76,0.08),benches)
	_batch("Streetlight_Poles",pole_mesh,_mat(Color(0.11,0.14,0.19),0.38,0.72),poles)
	_batch("Streetlight_Heads",head_mesh,_mat(Color(1.0,0.68,0.32),0.24,0.1,Color(1.0,0.42,0.12),3.0),heads)
	_batch("Street_Tree_Trunks",trunk_mesh,_mat(Color(0.19,0.105,0.055),0.96),trunks)
	_batch("Street_Tree_Crowns",crown_mesh,_mat(Color(0.035,0.16,0.105),0.92),crowns)
	_prop_total=bollards.size()+bins.size()+benches.size()
