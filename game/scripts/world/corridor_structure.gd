extends Node3D
class_name NightlineCorridorStructure

@export_enum("bridge", "tunnel") var structure_type := "bridge"
@export var points := PackedVector3Array()
@export_range(5.0, 18.0, 0.5) var road_width := 9.0
@export_range(4.0, 12.0, 0.5) var clearance_height := 6.0
@export_range(12.0, 40.0, 2.0) var support_spacing := 24.0

var _mesh_count := 0
var _support_count := 0
var _length := 0.0
var _ready_geometry := false
var _collision_shapes := 0

func _ready() -> void:
	if points.size() >= 2:
		build_structure()

func build_structure() -> bool:
	_clear_children()
	_mesh_count = 0
	_support_count = 0
	_length = 0.0
	_ready_geometry = false
	_collision_shapes = 0
	if points.size() < 2:
		return false
	for i in range(points.size()):
		if not points[i].is_finite():
			return false
		if i > 0:
			var segment_length := points[i - 1].distance_to(points[i])
			if segment_length < 0.05:
				return false
			_length += segment_length
	if structure_type == "bridge":
		_build_bridge()
	elif structure_type == "tunnel":
		_build_tunnel()
	else:
		return false
	_ready_geometry = _mesh_count > 0 and _length > 0.0
	return _ready_geometry

func get_structure_stats() -> Dictionary:
	return {"type":structure_type,"length_local":_length,"mesh_count":_mesh_count,"support_count":_support_count,"collision_shapes":_collision_shapes,"ready":_ready_geometry}

func _build_bridge() -> void:
	var collision_body := StaticBody3D.new()
	collision_body.name = "BridgeSupportCollision"
	add_child(collision_body)
	var deck := MeshInstance3D.new()
	deck.name = "BridgeDeck"
	deck.mesh = _make_ribbon(road_width + 3.0, 0.0, -0.35)
	deck.material_override = _material(Color("#555b60"))
	add_child(deck)
	_mesh_count += 1
	var rail := MeshInstance3D.new()
	rail.name = "BridgeParapets"
	rail.mesh = _make_bridge_rails()
	rail.material_override = _material(Color("#929da3"))
	add_child(rail)
	_mesh_count += 1
	var travelled := 0.0
	var next_support := support_spacing
	for i in range(points.size() - 1):
		var a := points[i]
		var b := points[i + 1]
		var segment_length := a.distance_to(b)
		while travelled + segment_length >= next_support:
			var t := clampf((next_support - travelled) / maxf(segment_length, 0.001), 0.0, 1.0)
			var center := a.lerp(b, t)
			var pier := MeshInstance3D.new()
			pier.name = "BridgePier_%02d" % _support_count
			var box := BoxMesh.new()
			box.size = Vector3(1.4, maxf(2.0, center.y - 0.7), 1.4)
			pier.mesh = box
			pier.position = Vector3(center.x, center.y - box.size.y * 0.5 - 0.35, center.z)
			pier.material_override = _material(Color("#666b6d"))
			add_child(pier)
			var pier_collision := CollisionShape3D.new()
			var pier_shape := BoxShape3D.new()
			pier_shape.size = box.size
			pier_collision.shape = pier_shape
			pier_collision.position = pier.position
			collision_body.add_child(pier_collision)
			_collision_shapes += 1
			_mesh_count += 1
			_support_count += 1
			next_support += support_spacing
		travelled += segment_length

func _build_tunnel() -> void:
	var collision_body := StaticBody3D.new()
	collision_body.name = "TunnelStructureCollision"
	collision_body.collision_layer = 1
	collision_body.collision_mask = 1
	add_child(collision_body)
	var travelled := 0.0
	for i in range(points.size() - 1):
		var a := points[i]
		var b := points[i + 1]
		var delta := b - a
		var length := delta.length()
		if length < 0.05:
			continue
		var midpoint := (a + b) * 0.5
		var basis := Basis.looking_at(delta.normalized(), Vector3.UP)
		for side in [-1.0, 1.0]:
			var wall := MeshInstance3D.new()
			wall.name = "TunnelWall_%d_%d" % [i, int(side)]
			var wall_mesh := BoxMesh.new()
			wall_mesh.size = Vector3(0.65, clearance_height, length + 0.15)
			wall.mesh = wall_mesh
			wall.transform = Transform3D(basis, midpoint + basis.x * side * (road_width * 0.5 + 0.65) + Vector3.UP * clearance_height * 0.5)
			wall.material_override = _material(Color("#69645b"))
			add_child(wall)
			var wall_collision := CollisionShape3D.new()
			var wall_shape := BoxShape3D.new()
			wall_shape.size = wall_mesh.size
			wall_collision.shape = wall_shape
			wall_collision.transform = wall.transform
			collision_body.add_child(wall_collision)
			_collision_shapes += 1
			_mesh_count += 1
		var roof := MeshInstance3D.new()
		roof.name = "TunnelRoof_%d" % i
		var roof_mesh := BoxMesh.new()
		roof_mesh.size = Vector3(road_width + 1.95, 0.75, length + 0.15)
		roof.mesh = roof_mesh
		roof.transform = Transform3D(basis, midpoint + Vector3.UP * clearance_height)
		roof.material_override = _material(Color("#4d4a45"))
		add_child(roof)
		var roof_collision := CollisionShape3D.new()
		var roof_shape := BoxShape3D.new()
		roof_shape.size = roof_mesh.size
		roof_collision.shape = roof_shape
		roof_collision.transform = roof.transform
		collision_body.add_child(roof_collision)
		_collision_shapes += 1
		_mesh_count += 1
		travelled += length
	for endpoint_index in [0, points.size() - 1]:
		var portal_tangent := points[1] - points[0] if endpoint_index == 0 else points[points.size() - 1] - points[points.size() - 2]
		var portal_basis := Basis.looking_at(portal_tangent.normalized(), Vector3.UP)
		var portal_origin := points[endpoint_index] + Vector3.UP * clearance_height * 0.5
		for side in [-1.0, 1.0]:
			var jamb := MeshInstance3D.new()
			jamb.name = "TunnelPortalJamb_%d_%d" % [endpoint_index, int(side)]
			var jamb_mesh := BoxMesh.new()
			jamb_mesh.size = Vector3(0.7, clearance_height + 1.0, 1.2)
			jamb.mesh = jamb_mesh
			jamb.transform = Transform3D(portal_basis, portal_origin + portal_basis.x * side * (road_width * 0.5 + 0.85))
			jamb.material_override = _material(Color("#393d40"))
			add_child(jamb)
			_mesh_count += 1
		var lintel := MeshInstance3D.new()
		lintel.name = "TunnelPortalLintel_%d" % endpoint_index
		var lintel_mesh := BoxMesh.new()
		lintel_mesh.size = Vector3(road_width + 2.4, 0.7, 1.2)
		lintel.mesh = lintel_mesh
		lintel.transform = Transform3D(portal_basis, portal_origin + Vector3.UP * (clearance_height * 0.5 + 0.5))
		lintel.material_override = _material(Color("#393d40"))
		add_child(lintel)
		_mesh_count += 1

func _make_ribbon(width: float, lateral: float, lift: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(points.size() - 1):
		var side := _side_at(i)
		var a := points[i] + side * lateral + Vector3.UP * lift
		var b := points[i + 1] + side * lateral + Vector3.UP * lift
		var half := side * width * 0.5
		for vertex in [a - half, b - half, a + half, a + half, b - half, b + half]:
			surface.set_normal(Vector3.UP)
			surface.add_vertex(vertex)
	return surface.commit()

func _make_bridge_rails() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(points.size() - 1):
		var side := _side_at(i)
		for sign in [-1.0, 1.0]:
			var offset: Vector3 = side * sign * (road_width * 0.5 + 1.35)
			var a: Vector3 = points[i] + offset + Vector3.UP * 0.35
			var b: Vector3 = points[i + 1] + offset + Vector3.UP * 0.35
			var top_a: Vector3 = a + Vector3.UP * 1.0
			var top_b: Vector3 = b + Vector3.UP * 1.0
			for vertex in [a,b,top_a,top_a,b,top_b]:
				surface.set_normal(side * sign)
				surface.add_vertex(vertex)
	return surface.commit()

func _side_at(index: int) -> Vector3:
	var tangent := points[index + 1] - points[index]
	tangent.y = 0.0
	if tangent.length_squared() < 0.0001:
		return Vector3.RIGHT
	return Vector3.UP.cross(tangent.normalized()).normalized()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _clear_children() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
