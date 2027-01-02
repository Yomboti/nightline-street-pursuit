extends Node3D
class_name NightlinePhysicalCorridor

@export var corridor_id := "RTE-01"
@export_range(5.0, 18.0, 0.5) var road_width := 9.0
@export_range(0.5, 3.0, 0.1) var shoulder_width := 1.2
@export var build_collision := true
@export var points := PackedVector3Array()
@export var road_curve: Curve3D
@export var asphalt_color := Color("#34383d")
@export var shoulder_color := Color("#55585a")
@export var edge_line_color := Color("#d5c99d")
@export var centerline_enabled := true
@export_range(1.0, 8.0, 0.25) var centerline_dash_length := 3.0
@export_range(1.0, 10.0, 0.25) var centerline_gap_length := 4.0
@export var guardrails_enabled := true
@export_range(-0.12, 0.12, 0.005) var banking_per_meter := 0.0
@export var chevrons_enabled := true
@export var chevron_color := Color("#f2a71b")
@export_range(6.0, 24.0, 1.0) var chevron_spacing := 12.0
@export_range(0.4, 1.4, 0.05) var guardrail_height := 0.78
@export_range(2.0, 8.0, 0.5) var guardrail_post_spacing := 4.0

var _segment_count := 0
var _road_length := 0.0
var _max_grade := 0.0
var _built_mesh_count := 0
var _collision_created := false
var _max_abs_curvature := 0.0
var _banking_applied := 0.0
var _banked_max_curvature := 0.0
var _max_bank_angle_degrees := 0.0

func _ready() -> void:
	if road_curve != null and road_curve.get_point_count() >= 2:
		build_from_curve(road_curve)
	elif points.size() >= 2:
		build_from_points(points)

func build_from_points(path_points: PackedVector3Array) -> bool:
	if path_points.size() < 2:
		push_warning("[NIGHTLINE][ROAD] Corridor %s needs two authored local points" % corridor_id)
		return false
	var curve := Curve3D.new()
	curve.bake_interval = 2.0
	for point in path_points:
		curve.add_point(point)
	return build_from_curve(curve)

func build_from_curve(curve: Curve3D) -> bool:
	if curve == null or curve.get_point_count() < 2:
		push_warning("[NIGHTLINE][ROAD] Corridor %s needs a Curve3D with two points" % corridor_id)
		return false
	var path := curve.get_baked_points()
	if path.size() < 2:
		push_warning("[NIGHTLINE][ROAD] Corridor %s produced no baked path samples" % corridor_id)
		return false
	return _build_from_path(path)

func _build_from_path(path: PackedVector3Array) -> bool:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_segment_count = 0
	_road_length = 0.0
	_max_grade = 0.0
	_built_mesh_count = 0
	_collision_created = false
	for i in range(path.size() - 1):
		var segment_length := path[i].distance_to(path[i + 1])
		if segment_length >= 0.05:
			_segment_count += 1
			_road_length += segment_length
			var horizontal_length := Vector2(path[i + 1].x - path[i].x, path[i + 1].z - path[i].z).length()
			_max_grade = maxf(_max_grade, absf(path[i + 1].y - path[i].y) / maxf(horizontal_length, 0.01))
	if _segment_count == 0:
		return false

	var shoulder_mesh := _make_ribbon_mesh(path, road_width + shoulder_width * 2.0, 0.0, -0.025)
	var shoulder_node := MeshInstance3D.new()
	shoulder_node.name = "RoadShoulders"
	shoulder_node.mesh = shoulder_mesh
	shoulder_node.material_override = _make_material(shoulder_color, 0.92)
	add_child(shoulder_node)
	_built_mesh_count += 1

	var road_mesh := _make_ribbon_mesh(path, road_width, 0.0, 0.0)
	var road_node := MeshInstance3D.new()
	road_node.name = "RoadSurface"
	road_node.mesh = road_mesh
	road_node.material_override = _make_material(asphalt_color, 0.78)
	add_child(road_node)
	_built_mesh_count += 1

	for side_sign in [-1.0, 1.0]:
		var line_mesh := _make_ribbon_mesh(path, 0.11, side_sign * (road_width * 0.5 - 0.28), 0.018)
		var line_node := MeshInstance3D.new()
		line_node.name = "RoadEdgeLine_%s" % ("L" if side_sign < 0.0 else "R")
		line_node.mesh = line_mesh
		line_node.material_override = _make_material(edge_line_color, 0.58)
		add_child(line_node)
		_built_mesh_count += 1

	if centerline_enabled:
		var center_mesh := _make_dashed_centerline(path, 0.12, centerline_dash_length, centerline_gap_length)
		if center_mesh != null:
			var center_node := MeshInstance3D.new()
			center_node.name = "RoadCenter_Dashed"
			center_node.mesh = center_mesh
			center_node.material_override = _make_material(Color("#e5dfc9"), 0.58)
			add_child(center_node)
			_built_mesh_count += 1

	if guardrails_enabled:
		for side_sign in [-1.0, 1.0]:
			var rail_mesh := _make_guardrail_mesh(path, side_sign)
			if rail_mesh != null:
				var rail_node := MeshInstance3D.new()
				rail_node.name = "Guardrail_%s" % ("L" if side_sign < 0.0 else "R")
				rail_node.mesh = rail_mesh
				rail_node.material_override = _make_material(Color("#89939a"), 0.38)
				add_child(rail_node)
				_built_mesh_count += 1
			_add_guardrail_posts(path, side_sign)

	if build_collision:
		var body := StaticBody3D.new()
		body.name = "RoadCollision"
		body.collision_layer = 1
		body.collision_mask = 1
		var collision := CollisionShape3D.new()
		collision.name = "RoadTrimeshCollision"
		collision.shape = road_mesh.create_trimesh_shape()
		body.add_child(collision)
		add_child(body)
		_collision_created = collision.shape != null

	_banked_max_curvature = _max_abs_curvature
	if chevrons_enabled:
		var chevron_mesh := _make_chevron_mesh(path)
		if chevron_mesh != null:
			var chevron_node := MeshInstance3D.new()
			chevron_node.name = "RoadChevrons_CurveWarning"
			chevron_node.mesh = chevron_mesh
			chevron_node.material_override = _make_material(chevron_color, 0.5)
			add_child(chevron_node)
			_built_mesh_count += 1
	print("[NIGHTLINE][ROAD] built id=%s samples=%d length_local=%.1f meshes=%d collision=%s" % [corridor_id, path.size(), _road_length, _built_mesh_count, str(_collision_created)])
	return road_mesh != null and _built_mesh_count >= 4 and (not build_collision or _collision_created)

func _make_dashed_centerline(path: PackedVector3Array, width: float, dash_length: float, gap_length: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var total_length := 0.0
	for i in range(path.size() - 1):
		total_length += path[i].distance_to(path[i + 1])
	var cursor := 0.0
	var cycle := maxf(0.1, dash_length + gap_length)
	while cursor < total_length:
		var a := _point_along_path(path, cursor)
		var b := _point_along_path(path, minf(total_length, cursor + dash_length))
		var tangent := b - a
		tangent.y = 0.0
		if tangent.length_squared() > 0.0001:
			var side := Vector3.UP.cross(tangent.normalized()).normalized()
			var lift := Vector3.UP * 0.035
			var left_a := a - side * width * 0.5 + lift
			var right_a := a + side * width * 0.5 + lift
			var left_b := b - side * width * 0.5 + lift
			var right_b := b + side * width * 0.5 + lift
			_add_quad(surface, left_a, left_b, right_a, right_b, Vector3.UP)
		cursor += cycle
	return surface.commit()

func _point_along_path(path: PackedVector3Array, distance_value: float) -> Vector3:
	var remaining := maxf(0.0, distance_value)
	for i in range(path.size() - 1):
		var segment_length := path[i].distance_to(path[i + 1])
		if remaining <= segment_length or i == path.size() - 2:
			return path[i].lerp(path[i + 1], clampf(remaining / maxf(segment_length, 0.0001), 0.0, 1.0))
		remaining -= segment_length
	return path[path.size() - 1]

func _make_guardrail_mesh(path: PackedVector3Array, side_sign: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lateral := side_sign * (road_width * 0.5 + shoulder_width * 0.72)
	for i in range(path.size() - 1):
		if path[i].distance_to(path[i + 1]) < 0.05:
			continue
		var side_a := _sample_side(path, i)
		var side_b := _sample_side(path, i + 1)
		var base_a := path[i] + side_a * lateral
		var base_b := path[i + 1] + side_b * lateral
		var top_a := base_a + Vector3.UP * guardrail_height
		var top_b := base_b + Vector3.UP * guardrail_height
		_add_quad(surface, base_a, base_b, top_a, top_b, side_a * side_sign)
	return surface.commit()

func _add_quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	for vertex in [a, b, c, c, b, d]:
		surface.set_normal(normal)
		surface.add_vertex(vertex)

func _add_guardrail_posts(path: PackedVector3Array, side_sign: float) -> void:
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.12, guardrail_height + 0.12, 0.16)
	var transforms: Array[Transform3D] = []
	var total := 0.0
	var next_post := 0.0
	for i in range(path.size() - 1):
		var segment_length := path[i].distance_to(path[i + 1])
		if segment_length < 0.05:
			continue
		while next_post <= total + segment_length:
			var point := _point_along_path(path, next_post)
			var lateral := side_sign * (road_width * 0.5 + shoulder_width * 0.72)
			var position := point + _sample_side(path, i) * lateral + Vector3.UP * (guardrail_height * 0.5)
			transforms.append(Transform3D(Basis.IDENTITY, position))
			next_post += guardrail_post_spacing
		total += segment_length
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = post_mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var posts := MultiMeshInstance3D.new()
	posts.name = "GuardrailPosts_%s" % ("L" if side_sign < 0.0 else "R")
	posts.multimesh = mm
	posts.material_override = _make_material(Color("#69747b"), 0.52)
	add_child(posts)

func _make_ribbon_mesh(path: PackedVector3Array, width: float, lateral_offset: float, height_offset: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var distance_along := 0.0
	_update_banking_stats(path)
	for i in range(path.size() - 1):
		var a := path[i]
		var b := path[i + 1]
		if a.distance_to(b) < 0.05:
			continue
		var side_a := _sample_side(path, i)
		var side_b := _sample_side(path, i + 1)
		var bank_a := _bank_lift(path, i, lateral_offset - width * 0.5)
		var bank_b := _bank_lift(path, i + 1, lateral_offset - width * 0.5)
		var bank_a2 := _bank_lift(path, i, lateral_offset + width * 0.5)
		var bank_b2 := _bank_lift(path, i + 1, lateral_offset + width * 0.5)
		var tangent_a := (b - a).normalized()
		var tangent_b := tangent_a
		var normal_a := side_a.cross(tangent_a).normalized()
		var normal_b := side_b.cross(tangent_b).normalized()
		var left_a := a + side_a * (lateral_offset - width * 0.5) + Vector3.UP * (height_offset + bank_a)
		var right_a := a + side_a * (lateral_offset + width * 0.5) + Vector3.UP * (height_offset + bank_a2)
		var left_b := b + side_b * (lateral_offset - width * 0.5) + Vector3.UP * (height_offset + bank_b)
		var right_b := b + side_b * (lateral_offset + width * 0.5) + Vector3.UP * (height_offset + bank_b2)
		var uv_length := distance_along
		surface.set_normal(normal_a)
		surface.set_uv(Vector2(0.0, uv_length))
		surface.add_vertex(left_a)
		surface.set_normal(normal_b)
		surface.set_uv(Vector2(0.0, uv_length + a.distance_to(b)))
		surface.add_vertex(left_b)
		surface.set_normal(normal_a)
		surface.set_uv(Vector2(1.0, uv_length))
		surface.add_vertex(right_a)
		surface.set_normal(normal_a)
		surface.set_uv(Vector2(1.0, uv_length))
		surface.add_vertex(right_a)
		surface.set_normal(normal_b)
		surface.set_uv(Vector2(0.0, uv_length + a.distance_to(b)))
		surface.add_vertex(left_b)
		surface.set_normal(normal_b)
		surface.set_uv(Vector2(1.0, uv_length + a.distance_to(b)))
		surface.add_vertex(right_b)
		distance_along += a.distance_to(b)
	return surface.commit()

func _sample_side(path: PackedVector3Array, index: int) -> Vector3:
	var tangent: Vector3
	if index <= 0:
		tangent = path[1] - path[0]
	elif index >= path.size() - 1:
		tangent = path[index] - path[index - 1]
	else:
		tangent = path[index + 1] - path[index - 1]
	tangent.y = 0.0
	if tangent.length_squared() < 0.0001:
		return Vector3.RIGHT
	return Vector3.UP.cross(tangent.normalized()).normalized()

func _curvature_at(path: PackedVector3Array, index: int) -> float:
	if path.size() < 3:
		return 0.0
	var i0 := clampi(index - 1, 0, path.size() - 1)
	var i1 := clampi(index, 0, path.size() - 1)
	var i2 := clampi(index + 1, 0, path.size() - 1)
	var a := path[i0]
	var b := path[i1]
	var c := path[i2]
	var t1 := (b - a)
	t1.y = 0.0
	var t2 := (c - b)
	t2.y = 0.0
	var l1 := t1.length()
	var l2 := t2.length()
	if l1 < 0.001 or l2 < 0.001:
		return 0.0
	t1 = t1 / l1
	t2 = t2 / l2
	var signed := t1.cross(t2).y
	return signed / maxf((l1 + l2) * 0.5, 0.001)

func _update_banking_stats(path: PackedVector3Array) -> void:
	_max_abs_curvature = 0.0
	_max_bank_angle_degrees = 0.0
	for k in range(path.size()):
		var curvature := absf(_curvature_at(path, k))
		_max_abs_curvature = maxf(_max_abs_curvature, curvature)
		var bank_slope := clampf(absf(banking_per_meter) * curvature * 6.0, 0.0, 0.35)
		_max_bank_angle_degrees = maxf(_max_bank_angle_degrees, rad_to_deg(atan(bank_slope)))

func _bank_lift(path: PackedVector3Array, index: int, lateral: float) -> float:
	if absf(banking_per_meter) < 0.0001:
		return 0.0
	var curv := _curvature_at(path, index)
	var slope := clampf(banking_per_meter * curv * 6.0, -0.35, 0.35)
	return slope * lateral

func _make_chevron_mesh(path: PackedVector3Array) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var total := 0.0
	for i in range(path.size() - 1):
		total += path[i].distance_to(path[i + 1])
	var cursor := chevron_spacing * 0.5
	while cursor < total:
		var center := _point_along_path(path, cursor)
		var idx := 0
		var acc := 0.0
		for i in range(path.size() - 1):
			var seg := path[i].distance_to(path[i + 1])
			if acc + seg >= cursor:
				idx = i + 1
				break
			acc += seg
		var sidev := _sample_side(path, clampi(idx, 0, path.size() - 1))
		var lift := Vector3.UP * 0.06
		var apex := center + lift
		var left := center - sidev * (road_width * 0.5 - 0.45) + lift
		var right := center + sidev * (road_width * 0.5 - 0.45) + lift
		for vertex in [left, apex, right, right, apex, left]:
			surface.set_normal(Vector3.UP)
			surface.add_vertex(vertex)
		cursor += chevron_spacing
	return surface.commit()

func _make_material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	# Ribbon winding faces away from the chase camera for +Z paths; render both sides
	# (normals are authored upward, so lighting stays correct). Verified by capture.
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

func get_build_stats() -> Dictionary:
	return {
		"corridor_id": corridor_id,
		"sample_segments": _segment_count,
		"road_length_local": _road_length,
		"max_grade": _max_grade,
		"mesh_count": _built_mesh_count,
		"collision_created": _collision_created,
		"road_width": road_width,
		"centerline_enabled": centerline_enabled,
		"guardrails_enabled": guardrails_enabled,
		"banking_per_meter": banking_per_meter,
		"max_abs_curvature": _max_abs_curvature,
		"banked_max_curvature": _banked_max_curvature,
		"max_bank_angle_degrees": _max_bank_angle_degrees,
		"chevrons_enabled": chevrons_enabled
	}
