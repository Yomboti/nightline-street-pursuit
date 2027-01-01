extends Node3D
class_name NightlineCitySector

const CityIdentity = preload("res://scripts/world/city_identity.gd")

@export var sector_index: int = 0
@export var sector_length: float = 64.0
@export var road_width: float = 8.0
@export var world_seed: int = 9137
@export var city_id: String = "LOC-MET"

var _visual_stats: Dictionary = {}

func _ready() -> void:
	_build_road()
	_build_architecture()
	_build_street_life()
	_visual_stats = {"buildings": 18, "windows": _window_total, "trees": 8, "street_lamps": 8, "street_props": _prop_total, "city_id": city_id, "building_height_max": _building_height_max}
	NightlineLog.info("CITY_ART sector=%d buildings=18 windows=%d trees=8 lamps=8 props=%d" % [sector_index, _window_total, _prop_total])

var _window_total := 0
var _prop_total := 0
var _building_height_max := 0.0

func get_visual_stats() -> Dictionary:
	return _visual_stats.duplicate()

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
	var road := MeshInstance3D.new()
	var asphalt := BoxMesh.new()
	asphalt.size = Vector3(road_width, 0.22, sector_length)
	road.mesh = asphalt
	road.material_override = _mat(road_color,0.32,0.18)
	road.position = Vector3(0,-0.12,sector_length*0.5)
	add_child(road)
	for side in [-1.0,1.0]:
		var walk := MeshInstance3D.new()
		var walk_mesh := BoxMesh.new()
		walk_mesh.size = Vector3(3.4,0.28,sector_length)
		walk.mesh = walk_mesh
		walk.material_override = _mat(sidewalk_color,0.92)
		walk.position = Vector3(side*(road_width*0.5+1.7),-0.015,sector_length*0.5)
		add_child(walk)
		var curb := MeshInstance3D.new()
		var curb_mesh := BoxMesh.new()
		curb_mesh.size = Vector3(0.22,0.34,sector_length)
		curb.mesh = curb_mesh
		curb.material_override = _mat(Color(0.34,0.36,0.39),0.88)
		curb.position = Vector3(side*(road_width*0.5+0.08),0.02,sector_length*0.5)
		add_child(curb)
	var dash_mesh := BoxMesh.new()
	dash_mesh.size = Vector3(0.10,0.026,2.3)
	var dashes: Array[Transform3D] = []
	for z in range(2,int(sector_length),7):
		dashes.append(_xf(Vector3(0,0.012,float(z))))
	_batch("Lane_Dashes",dash_mesh,_mat(Color(0.78,0.82,0.84),0.72,0,Color(0.18,0.2,0.22),0.22),dashes)
	var edge_mesh := BoxMesh.new()
	edge_mesh.size = Vector3(0.075,0.024,sector_length)
	for side in [-1.0,1.0]:
		var edge := MeshInstance3D.new()
		edge.mesh = edge_mesh
		edge.material_override = _mat(Color(0.95,0.62,0.12),0.62,0,Color(0.42,0.18,0.015),0.32)
		edge.position = Vector3(side*(road_width*0.5-0.32),0.014,sector_length*0.5)
		add_child(edge)

func _build_architecture() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + sector_index*7919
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
		masses.append(_xf(Vector3(x,h*0.5-0.02,z),Vector3(w,h,d),rng.randf_range(-0.025,0.025)))
		colors.append(palette[rng.randi_range(0,palette.size()-1)])
		var floors := maxi(2,int((h-2.0)/2.7))
		var face := side*(road_width*0.5+gap+0.06)
		for f in range(floors):
			for c in range(2):
				var p := Vector3(face,1.65+float(f)*2.55,z+(float(c)-0.5)*d*0.42)
				if rng.randf()<0.58: lit.append(_xf(p))
				else: dark.append(_xf(p))
				_window_total += 1
			for c in [-1.0,1.0]:
				trim.append(_xf(Vector3(face+side*0.07,1.65+float(f)*2.55,z+c*d*0.34)))
		if rng.randf()<0.68:
			signs.append(_xf(Vector3(face+side*0.12,minf(h-1.0,4.4),z)))
		roof.append(_xf(Vector3(x,h+0.38,z),Vector3.ONE,rng.randf_range(-0.12,0.12)))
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
			bollards.append(_xf(Vector3(side*(road_width*0.5+0.28),0.55,z)))
			poles.append(_xf(Vector3(side*5.35,2.9,z+1.0)))
			heads.append(_xf(Vector3(side*5.35,5.75,z+1.45)))
			trunks.append(_xf(Vector3(side*7.35,1.1,z+5.0)))
			crowns.append(_xf(Vector3(side*7.35,3.25,z+5.0),Vector3(1.65,1.8,1.65)))
			if int(z/16.0)%2==1: bins.append(_xf(Vector3(side*6.0,0.55,z+2.0)))
			else: benches.append(_xf(Vector3(side*6.1,0.42,z+2.0),Vector3.ONE,PI*0.5))
	_batch("Street_Bollards",bollard_mesh,_mat(Color(0.18,0.22,0.27),0.42,0.72),bollards)
	_batch("Street_Bins",bin_mesh,_mat(Color(0.035,0.12,0.15),0.58,0.35),bins)
	_batch("Street_Benches",bench_mesh,_mat(Color(0.22,0.13,0.075),0.76,0.08),benches)
	_batch("Streetlight_Poles",pole_mesh,_mat(Color(0.11,0.14,0.19),0.38,0.72),poles)
	_batch("Streetlight_Heads",head_mesh,_mat(Color(1.0,0.68,0.32),0.24,0.1,Color(1.0,0.42,0.12),3.0),heads)
	_batch("Street_Tree_Trunks",trunk_mesh,_mat(Color(0.19,0.105,0.055),0.96),trunks)
	_batch("Street_Tree_Crowns",crown_mesh,_mat(Color(0.035,0.16,0.105),0.92),crowns)
	_prop_total=bollards.size()+bins.size()+benches.size()
