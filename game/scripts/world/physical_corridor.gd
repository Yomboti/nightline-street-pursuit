extends Node3D
class_name NightlinePhysicalCorridor

@export var corridor_id := "RTE-01"
@export var road_width := 9.0
@export var road_thickness := 0.35
@export var build_collision := true
@export var points := PackedVector3Array()
var _segment_count := 0
var _road_length := 0.0

func _ready() -> void:
	if points.size() >= 2:
		build_from_points(points)

func build_from_points(path_points: PackedVector3Array) -> bool:
	if path_points.size() < 2:
		push_warning("[NIGHTLINE][ROAD] Corridor %s needs two authored local points" % corridor_id)
		return false
	for child in get_children():
		child.queue_free()
	_segment_count = 0
	_road_length = 0.0
	for i in range(path_points.size() - 1):
		var a := path_points[i]
		var b := path_points[i + 1]
		var delta := b - a
		var length := delta.length()
		if length < 0.25:
			continue
		var forward := delta.normalized()
		var side := forward.cross(Vector3.UP).normalized()
		if side.length_squared() < 0.01:
			side = Vector3.RIGHT
		var up := side.cross(forward).normalized()
		var transform := Transform3D(Basis(side,up,forward).orthonormalized(), (a+b)*0.5)
		var road := MeshInstance3D.new()
		road.name = "RoadSurface_%03d" % i
		var mesh := BoxMesh.new()
		mesh.size = Vector3(road_width,road_thickness,length)
		road.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#34383d")
		mat.roughness = 0.74
		road.material_override = mat
		road.transform = transform
		add_child(road)
		if build_collision:
			var body := StaticBody3D.new()
			body.name = "RoadCollision_%03d" % i
			body.transform = transform
			var collision := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(road_width,road_thickness,length)
			collision.shape = shape
			body.add_child(collision)
			add_child(body)
		_segment_count += 1
		_road_length += length
	NightlineLog.info("ROAD_CORRIDOR_BUILT id=%s segments=%d length_local=%.1f collision=%s" % [corridor_id,_segment_count,_road_length,str(build_collision)])
	return _segment_count > 0
