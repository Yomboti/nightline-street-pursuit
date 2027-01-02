extends RefCounted
class_name NightlineVehicleVisualFactory

# Procedural blockout models follow the canonical silhouette notes in Bible Vol. 7.
# They are original low-poly production proxies, not final art assets.
const SPECS := {
	"CAR-01": {"name":"Kovak M4 Usado","shape":"hatchback_3door","body":Vector3(1.72,0.52,3.65),"cabin":Vector3(1.42,0.50,1.75),"cabin_z":-0.22,"color":Color("#d7d2c4"),"roughness":0.28,"metallic":0.12,"spoiler":0.0,"vents":0,"wheelbase":2.56,"wheel_radius":0.33},
	"CAR-02": {"name":"Vanta R6","shape":"precision_coupe","body":Vector3(1.92,0.42,4.35),"cabin":Vector3(1.52,0.43,1.82),"cabin_z":-0.12,"color":Color("#25272b"),"roughness":0.19,"metallic":0.62,"spoiler":0.12,"vents":0,"wheelbase":2.72,"wheel_radius":0.36},
	"CAR-03": {"name":"Kairo S","shape":"street_drift_coupe","body":Vector3(1.84,0.48,3.92),"cabin":Vector3(1.48,0.46,1.72),"cabin_z":-0.18,"color":Color("#8e3e33"),"roughness":0.14,"metallic":0.28,"spoiler":0.42,"vents":2,"wheelbase":2.58,"wheel_radius":0.35},
	"CAR-04": {"name":"Bastion XR","shape":"industrial_muscle_coupe","body":Vector3(2.02,0.58,4.55),"cabin":Vector3(1.62,0.46,1.88),"cabin_z":-0.18,"color":Color("#45484a"),"roughness":0.18,"metallic":0.58,"spoiler":0.0,"vents":1,"wheelbase":2.88,"wheel_radius":0.37}
}

static func get_spec(vehicle_id: String) -> Dictionary:
	return SPECS.get(vehicle_id, {}).duplicate(true)

static func configure_vehicle(vehicle: Node3D, vehicle_id: String) -> bool:
	if not SPECS.has(vehicle_id):
		return false
	var spec: Dictionary = SPECS[vehicle_id]
	var body := vehicle.get_node_or_null("Body") as MeshInstance3D
	var cabin := vehicle.get_node_or_null("Cabin") as MeshInstance3D
	if body == null or cabin == null:
		return false
	body.mesh = _make_body_shell(spec.body)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = spec.color
	paint.roughness = float(spec.roughness)
	paint.metallic = float(spec.metallic)
	body.material_override = paint
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = spec.cabin
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, float(spec.cabin.y) * 0.5 + float(spec.body.y) * 0.5 - 0.02, float(spec.cabin_z))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("#101a23")
	glass.metallic = 0.72
	glass.roughness = 0.16
	cabin.material_override = glass
	_add_details(vehicle, vehicle_id, spec)
	_add_cabin_glazing(vehicle, spec)
	_add_wheels(vehicle, spec)
	vehicle.set_meta("nightline_vehicle_id", vehicle_id)
	return true

static func _make_body_shell(size: Vector3) -> ArrayMesh:
	# Tapered eight-corner hull replaces the plain rectangular box.
	var half_x := size.x * 0.5
	var half_y := size.y * 0.5
	var half_z := size.z * 0.5
	var blf := Vector3(-half_x,-half_y,half_z)
	var brf := Vector3(half_x,-half_y,half_z)
	var brr := Vector3(half_x,-half_y,-half_z)
	var blr := Vector3(-half_x,-half_y,-half_z)
	var tlf := Vector3(-half_x*0.92,half_y,half_z*0.36)
	var trf := Vector3(half_x*0.92,half_y,half_z*0.36)
	var trr := Vector3(half_x*0.92,half_y,-half_z*0.42)
	var tlr := Vector3(-half_x*0.92,half_y,-half_z*0.42)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_quad(surface,tlf,trf,trr,tlr)
	_add_quad(surface,blr,brr,brf,blf)
	_add_quad(surface,blf,brf,trf,tlf)
	_add_quad(surface,brr,blr,tlr,trr)
	_add_quad(surface,blr,blf,tlf,tlr)
	_add_quad(surface,brf,brr,trr,trf)
	surface.generate_normals()
	return surface.commit()

static func _add_quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)
	surface.add_vertex(a)
	surface.add_vertex(c)
	surface.add_vertex(d)

static func _add_cabin_glazing(vehicle: Node3D, spec: Dictionary) -> void:
	var cabin := vehicle.get_node_or_null("Cabin") as MeshInstance3D
	if cabin == null:
		return
	var glazing := Node3D.new()
	glazing.name = "Cabin_Glazing_And_Trim"
	vehicle.add_child(glazing)
	var glass := _material(Color("#101a23"),0.16,0.68)
	var body_color: Color = spec.color
	var roof := _material(body_color.lightened(0.08),0.24,float(spec.metallic))
	var cabin_width := float(spec.cabin.x)
	var cabin_height := float(spec.cabin.y)
	var cabin_length := float(spec.cabin.z)
	var cabin_y := float(spec.cabin.y) * 0.5 + float(spec.body.y) * 0.5 - 0.02
	var cabin_z := float(spec.cabin_z)
	_add_box(glazing,"Roof_Panel",Vector3(cabin_width*0.88,0.075,cabin_length*0.58),Vector3(0,cabin_y+cabin_height*0.48,cabin_z-0.02),roof)
	for side in [-1.0,1.0]:
		_add_box(glazing,"Side_Glass_Front",Vector3(0.025,cabin_height*0.48,cabin_length*0.34),Vector3(side*(cabin_width*0.5+0.012),cabin_y+0.015,cabin_z+cabin_length*0.22),glass)
		_add_box(glazing,"Side_Glass_Rear",Vector3(0.025,cabin_height*0.40,cabin_length*0.25),Vector3(side*(cabin_width*0.5+0.012),cabin_y-0.015,cabin_z-cabin_length*0.25),glass)
	_add_box(glazing,"Front_Windshield",Vector3(cabin_width*0.82,cabin_height*0.68,0.035),Vector3(0,cabin_y+0.015,cabin_z+cabin_length*0.5+0.012),glass)
	_add_box(glazing,"Rear_Windshield",Vector3(cabin_width*0.78,cabin_height*0.60,0.035),Vector3(0,cabin_y-0.005,cabin_z-cabin_length*0.5-0.012),glass)

static func _add_details(vehicle: Node3D, vehicle_id: String, spec: Dictionary) -> void:
	var details := Node3D.new()
	details.name = "CanonicalBodyDetails"
	vehicle.add_child(details)
	var trim := _material(Color("#11151a"),0.42,0.68)
	var chrome := _material(Color("#8d969d"),0.24,0.86)
	var accent := _material(Color("#292d33"),0.35,0.42)
	# Shared front/rear fascia, hood and rear deck give each silhouette more volume.
	var paint: StandardMaterial3D = _material(spec.color, float(spec.roughness), float(spec.metallic))
	_add_box(details,"Front_Bumper",Vector3(float(spec.body.x)*0.92,0.16,0.20),Vector3(0,-0.12,float(spec.body.z)*0.5+0.055),accent)
	_add_box(details,"Rear_Bumper",Vector3(float(spec.body.x)*0.92,0.16,0.20),Vector3(0,-0.12,-float(spec.body.z)*0.5-0.055),accent)
	_add_box(details,"Hood_Sculpt",Vector3(float(spec.body.x)*0.76,0.035,float(spec.body.z)*0.28),Vector3(0,0.275,float(spec.body.z)*0.29),paint)
	_add_box(details,"Rear_Deck_Sculpt",Vector3(float(spec.body.x)*0.70,0.035,float(spec.body.z)*0.18),Vector3(0,0.275,-float(spec.body.z)*0.34),paint)
	# Lower front splitter and continuous side sills.
	_add_box(details,"Front_Splitter",Vector3(float(spec.body.x)*0.94,0.07,0.24),Vector3(0,0.08,float(spec.body.z)*0.5),trim)
	for side in [-1.0,1.0]:
		_add_box(details,"Side_Sill",Vector3(0.09,0.13,float(spec.body.z)*0.68),Vector3(side*(float(spec.body.x)*0.5+0.015),-0.18,0),accent)
	# R38 silhouette cues shared by all four: mirrors and dark wheel-arch inlays.
	var arch_dark := _material(Color("#0b0e11"),0.85,0.08)
	var wheel_r := float(spec.get("wheel_radius", 0.34))
	for side in [-1.0,1.0]:
		var side_label := "L" if side < 0.0 else "R"
		_add_box(details,"Mirror_%s" % side_label,Vector3(0.07,0.11,0.20),Vector3(side*(float(spec.cabin.x)*0.5+0.10),float(spec.cabin.y)*0.5+0.30,float(spec.cabin_z)+float(spec.cabin.z)*0.42),accent)
		_add_box(details,"Door_Handle_%s" % side_label,Vector3(0.035,0.045,0.22),Vector3(side*(float(spec.body.x)*0.5+0.012),0.10,float(spec.cabin_z)+float(spec.cabin.z)*0.10),chrome)
		for axle_sign in [-1.0,1.0]:
			var arch_z: float = axle_sign * float(spec.wheelbase) * 0.5
			_add_box(details,"WheelArch_Inlay_%s_%s" % [side_label, "F" if axle_sign > 0.0 else "R"],Vector3(0.055,wheel_r*1.85,wheel_r*2.25),Vector3(side*(float(spec.body.x)*0.5-0.015),-0.19,arch_z),arch_dark)
			_add_box(details,"Fender_Flare_%s_%s" % [side_label, "F" if axle_sign > 0.0 else "R"],Vector3(0.10,0.10,wheel_r*2.30),Vector3(side*(float(spec.body.x)*0.5+0.02),-0.19+wheel_r*0.98,arch_z),accent)
	# R39 shared cues: twin exhaust tips, fictional plate (no branding), side markers.
	for ex in [-0.42, 0.42]:
		_add_box(details,"ExhaustTip_%s" % str(ex),Vector3(0.10,0.08,0.26),Vector3(ex,-0.16,-float(spec.body.z)*0.5-0.04),chrome)
	_add_box(details,"Plate_Rear_Fictional",Vector3(0.52,0.13,0.03),Vector3(0,0.02,-float(spec.body.z)*0.5-0.02),_material(Color("#d8dde2"),0.45,0.25))
	for side in [-1.0,1.0]:
		_add_box(details,"SideMarker_%s" % ("L" if side < 0.0 else "R"),Vector3(0.04,0.07,0.16),Vector3(side*(float(spec.body.x)*0.5+0.02),-0.05,float(spec.body.z)*0.42),_material(Color("#f2a71b"),0.4,0.1,Color("#f2a71b"),1.1))
	# Model-specific design cues from the canon.
	match vehicle_id:
		"CAR-01":
			_add_box(details,"Narrow_Grille",Vector3(0.72,0.12,0.035),Vector3(0,0.03,float(spec.body.z)*0.5+0.02),trim)
			_add_box(details,"Roofhint_Rail_L",Vector3(0.06,0.05,float(spec.cabin.z)*0.55),Vector3(-0.45,float(spec.cabin.y)*0.5+float(spec.body.y)*0.5+0.06,float(spec.cabin_z)),accent)
			_add_box(details,"Roofhint_Rail_R",Vector3(0.06,0.05,float(spec.cabin.z)*0.55),Vector3(0.45,float(spec.cabin.y)*0.5+float(spec.body.y)*0.5+0.06,float(spec.cabin_z)),accent)
			_add_box(details,"Rear_Hatch_Lip",Vector3(1.18,0.07,0.12),Vector3(0,0.34,-float(spec.body.z)*0.47),accent)
			_add_box(details,"Single_Exhaust",Vector3(0.09,0.08,0.22),Vector3(-0.48,-0.17,-float(spec.body.z)*0.5),chrome)
		"CAR-02":
			_add_box(details,"Wide_Low_Intake",Vector3(1.02,0.12,0.04),Vector3(0,-0.03,float(spec.body.z)*0.5+0.02),trim)
			_add_box(details,"SharkFin_Antenna",Vector3(0.05,0.16,0.34),Vector3(0,float(spec.cabin.y)*0.5+float(spec.body.y)*0.5+0.09,float(spec.cabin_z)-float(spec.cabin.z)*0.30),accent)
			_add_box(details,"Ducktail",Vector3(1.22,0.09,0.24),Vector3(0,0.31,-float(spec.body.z)*0.46),accent)
			_add_box(details,"Rear_Diffuser",Vector3(1.32,0.12,0.22),Vector3(0,-0.19,-float(spec.body.z)*0.47),trim)
		"CAR-03":
			for x in [-0.34,0.34]:
				_add_box(details,"Hood_Vent",Vector3(0.22,0.025,0.38),Vector3(x,0.285,float(spec.body.z)*0.18),trim)
			_add_box(details,"Drift_Wing",Vector3(1.34,0.08,0.12),Vector3(0,0.57,-float(spec.body.z)*0.40),accent)
			_add_box(details,"Tow_Hook",Vector3(0.08,0.12,0.16),Vector3(0,-0.16,-float(spec.body.z)*0.54),chrome)
			_add_box(details,"Tow_Strap",Vector3(0.10,0.05,0.55),Vector3(0,-0.20,-float(spec.body.z)*0.42),_material(Color("#e02a20"),0.75,0.05))
		"CAR-04":
			_add_box(details,"Wide_Grille",Vector3(1.18,0.22,0.05),Vector3(0,0.02,float(spec.body.z)*0.5+0.025),trim)
			_add_box(details,"Raised_Hood",Vector3(0.72,0.10,1.1),Vector3(0,0.32,float(spec.body.z)*0.16),accent)
			for x in [-0.66,-0.22,0.22,0.66]:
				_add_box(details,"Square_Exhaust",Vector3(0.12,0.12,0.28),Vector3(x,-0.17,-float(spec.body.z)*0.5),chrome)
			for x in [-0.68,0.68]:
				_add_box(details,"Vertical_Tail_Stack",Vector3(0.13,0.32,0.04),Vector3(x,0.05,-float(spec.body.z)*0.5-0.025),_material(Color("#d72c28"),0.3,0.0,Color("#e02a20"),1.8))
	for x in [-0.58,0.58]:
		_add_box(details,"Front_Lamp",Vector3(0.28,0.10,0.045),Vector3(x,0.12,float(spec.body.z)*0.5+0.035),_material(Color("#dcecff"),0.2,0.0,Color("#a8d9ff"),1.6))
		if vehicle_id != "CAR-04":
			_add_box(details,"Rear_Lamp",Vector3(0.32,0.10,0.045),Vector3(x,0.12,-float(spec.body.z)*0.5-0.035),_material(Color("#a51f24"),0.22,0.0,Color("#ff1710"),1.7))

static func _add_wheels(vehicle: Node3D, spec: Dictionary) -> void:
	var wheel_root := Node3D.new()
	wheel_root.name = "WheelSet"
	vehicle.add_child(wheel_root)
	var tire_material := _material(Color("#101215"),0.92,0.02)
	var rim_material := _material(Color("#737b82"),0.24,0.82)
	var hub_material := _material(Color("#252b31"),0.22,0.74)
	var tire := CylinderMesh.new()
	var tire_radius := float(spec.get("wheel_radius", 0.34))
	tire.top_radius = tire_radius
	tire.bottom_radius = tire_radius
	tire.height = 0.22
	tire.radial_segments = 16
	var rim := CylinderMesh.new()
	rim.top_radius = tire_radius * 0.68
	rim.bottom_radius = tire_radius * 0.68
	rim.height = 0.235
	rim.radial_segments = 12
	var hub := CylinderMesh.new()
	hub.top_radius = 0.075
	hub.bottom_radius = 0.075
	hub.height = 0.25
	hub.radial_segments = 12
	var half_wheelbase := float(spec.wheelbase) * 0.5
	var wheel_y := -0.19 - (tire_radius - 0.34)
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var z: float = axle * half_wheelbase
			var x: float = side * (float(spec.body.x) * 0.5 + 0.015)
			_add_cylinder(wheel_root,"Tire_%s_%s" % [str(side),str(axle)],tire,Vector3(x,wheel_y,z),tire_material)
			_add_cylinder(wheel_root,"Rim_%s_%s" % [str(side),str(axle)],rim,Vector3(x + side*0.012,wheel_y,z),rim_material)
			_add_cylinder(wheel_root,"Hub_%s_%s" % [str(side),str(axle)],hub,Vector3(x + side*0.022,wheel_y,z),hub_material)
			var spoke_label := "Spokes_%s_%s" % ["R" if side > 0.0 else "L", "F" if axle > 0.0 else "R"]
			var spoke_root := Node3D.new()
			spoke_root.name = spoke_label
			spoke_root.position = Vector3(x + side * 0.035, wheel_y, z)
			wheel_root.add_child(spoke_root)
			for k in range(5):
				var ang := TAU * float(k) / 5.0
				var spoke := MeshInstance3D.new()
				var spoke_mesh := BoxMesh.new()
				spoke_mesh.size = Vector3(0.035, tire_radius * 1.15, 0.07)
				spoke.mesh = spoke_mesh
				spoke.material_override = rim_material
				spoke.rotation.x = ang
				spoke_root.add_child(spoke)

static func _add_cylinder(parent: Node3D, label: String, mesh: CylinderMesh, position: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = position
	node.rotation.z = PI * 0.5
	node.material_override = material
	parent.add_child(node)

static func _material(color: Color, roughness: float, metallic: float, emission: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	if energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = energy
	return material

static func _add_box(parent: Node3D, label: String, size: Vector3, position: Vector3, material: Material) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = position
	mesh_node.material_override = material
	parent.add_child(mesh_node)
