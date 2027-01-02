extends Node

# NIGHTLINE — primer prototipo de conducción controlable.
# La física es provisional y está aislada para sustituirse por SYS-01
# cuando se recuperen e integren sus fuentes originales.
const VehicleVisualFactory = preload("res://scripts/content/vehicle_visual_factory.gd")
const PLAYER_VEHICLE_ID := "CAR-01"

const MAX_SPEED := 42.0
const REVERSE_SPEED := 10.0
const ACCELERATION := 19.0
const BRAKING := 34.0
const DRAG := 7.5
const STEERING_RATE := 1.55
const ROAD_HALF_WIDTH := 3.45

var _car: Node3D
var _cam: Camera3D
var _speed := 0.0
var _lateral_speed := 0.0
var _steer := 0.0
var _traffic_hit_cooldowns: Dictionary = {}
var _edge_warning_cooldown := 0.0
var _touch := {"left": false, "right": false, "throttle": false, "brake": false, "handbrake": false}
var _hud_speed: Label
var _hud_status: Label
var _elapsed := 0.0
var _telemetry_timer := 0.0
var _wheel_nodes: Array[MeshInstance3D] = []
var _traffic: Array[Dictionary] = []
var _body_visual: Node3D
var _climate: Node
var _tail_lights: Array[MeshInstance3D] = []

func _ready() -> void:
	_car = get_node("../Car") as Node3D
	VehicleVisualFactory.configure_vehicle(_car, PLAYER_VEHICLE_ID)
	_cam = get_node("../Camera3D") as Camera3D
	_climate = get_node_or_null("../ClimateController")
	_build_wheels()
	_body_visual = _car.get_node("Body") as Node3D
	_build_traffic()
	_build_headlights()
	_collect_tail_lights()
	_build_touch_hud()
	print("[NIGHTLINE][BOOT] Godot 4.8 driving prototype ready")
	NightlineLog.info("Driving prototype scene ready")
	print("[NIGHTLINE][INPUT] Keyboard arrows/WASD and on-screen controls active")
	NightlineLog.info("Input initialized: keyboard and touch HUD")

func _build_wheels() -> void:
	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.012, 0.014, 0.02)
	wheel_material.roughness = 0.92
	for x in [-0.88, 0.88]:
		for z in [-1.28, 1.28]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.36
			cylinder.bottom_radius = 0.36
			cylinder.height = 0.22
			wheel.mesh = cylinder
			wheel.material_override = wheel_material
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(x, -0.12, z)
			_car.add_child(wheel)
			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.17
			rim_mesh.bottom_radius = 0.17
			rim_mesh.height = 0.235
			rim.mesh = rim_mesh
			var rim_material := StandardMaterial3D.new()
			rim_material.albedo_color = Color(0.32, 0.38, 0.46)
			rim_material.metallic = 0.88
			rim_material.roughness = 0.24
			rim.material_override = rim_material
			wheel.add_child(rim)
			_wheel_nodes.append(wheel)

func _build_traffic() -> void:
	# Vehículos de ambiente provisionales: no sustituyen la IA SYS-02.
	var palette: Array[Color] = [
		Color(0.08, 0.32, 0.48), Color(0.48, 0.12, 0.18),
		Color(0.28, 0.30, 0.34), Color(0.42, 0.34, 0.16)
	]
	var start_positions: Array[float] = [-16.0, -5.0, 8.0, 19.0]
	for i in range(start_positions.size()):
		var traffic_car := Node3D.new()
		traffic_car.name = "AmbientTraffic_%02d" % i
		var body := MeshInstance3D.new()
		var body_mesh := BoxMesh.new()
		body_mesh.size = Vector3(1.55, 0.48, 3.45)
		body.mesh = body_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = palette[i]
		material.metallic = 0.42
		material.roughness = 0.34
		body.material_override = material
		traffic_car.add_child(body)
		var front_material := StandardMaterial3D.new()
		front_material.albedo_color = Color(0.75, 0.88, 1.0)
		front_material.emission_enabled = true
		front_material.emission = Color(0.45, 0.72, 1.0)
		front_material.emission_energy_multiplier = 1.2
		for x in [-0.5, 0.5]:
			var front_light := MeshInstance3D.new()
			var front_mesh := BoxMesh.new()
			front_mesh.size = Vector3(0.2, 0.1, 0.05)
			front_light.mesh = front_mesh
			front_light.material_override = front_material
			front_light.position = Vector3(x, 0.02, 1.75)
			traffic_car.add_child(front_light)
		var cabin := MeshInstance3D.new()
		var cabin_mesh := BoxMesh.new()
		cabin_mesh.size = Vector3(1.28, 0.42, 1.55)
		cabin.mesh = cabin_mesh
		cabin.position = Vector3(0, 0.42, -0.12)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.025, 0.07, 0.12)
		glass.metallic = 0.55
		glass.roughness = 0.2
		cabin.material_override = glass
		traffic_car.add_child(cabin)
		var traffic_wheel_material := StandardMaterial3D.new()
		traffic_wheel_material.albedo_color = Color(0.012, 0.014, 0.02)
		traffic_wheel_material.roughness = 0.9
		for wx in [-0.66, 0.66]:
			for wz in [-1.05, 1.05]:
				var traffic_wheel := MeshInstance3D.new()
				var traffic_wheel_mesh := CylinderMesh.new()
				traffic_wheel_mesh.top_radius = 0.27
				traffic_wheel_mesh.bottom_radius = 0.27
				traffic_wheel_mesh.height = 0.16
				traffic_wheel.mesh = traffic_wheel_mesh
				traffic_wheel.material_override = traffic_wheel_material
				traffic_wheel.rotation.z = PI * 0.5
				traffic_wheel.position = Vector3(wx, -0.12, wz)
				traffic_car.add_child(traffic_wheel)
		var tail_material := StandardMaterial3D.new()
		tail_material.albedo_color = Color(1.0, 0.025, 0.01)
		tail_material.emission_enabled = true
		tail_material.emission = Color(1.0, 0.015, 0.005)
		tail_material.emission_energy_multiplier = 1.6
		for x in [-0.52, 0.52]:
			var tail := MeshInstance3D.new()
			var tail_mesh := BoxMesh.new()
			tail_mesh.size = Vector3(0.22, 0.12, 0.06)
			tail.mesh = tail_mesh
			tail.material_override = tail_material
			tail.position = Vector3(x, 0.02, -1.75)
			traffic_car.add_child(tail)
		add_child(traffic_car)
		traffic_car.position = Vector3(-1.75 if i % 2 == 0 else 1.75, 0.38, start_positions[i])
		_traffic.append({"node": traffic_car, "speed": 7.0 + float(i % 3) * 1.8})

func _build_headlights() -> void:
	for x in [-0.58, 0.58]:
		var light := SpotLight3D.new()
		light.light_color = Color(0.72, 0.88, 1.0)
		light.light_energy = 2.2
		light.spot_range = 25.0
		light.spot_angle = 34.0
		light.shadow_enabled = false
		light.position = Vector3(x, 0.2, 2.05)
		light.rotation.y = PI
		_car.add_child(light)

func _collect_tail_lights() -> void:
	for lamp_name in ["LeftTailLamp", "RightTailLamp"]:
		var lamp := _car.get_node_or_null(lamp_name) as MeshInstance3D
		if lamp != null:
			_tail_lights.append(lamp)

func _set_brake_lights(active: bool) -> void:
	for lamp in _tail_lights:
		var material := lamp.material_override as StandardMaterial3D
		if material != null:
			material.emission_energy_multiplier = 3.4 if active else 1.8

func _build_touch_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "DrivingHUD"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)
	_hud_speed = Label.new()
	_hud_speed.position = Vector2(28, 24)
	_hud_speed.add_theme_font_size_override("font_size", 34)
	_hud_speed.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
	root.add_child(_hud_speed)
	_hud_status = Label.new()
	_hud_status.position = Vector2(30, 68)
	_hud_status.add_theme_font_size_override("font_size", 15)
	_hud_status.add_theme_color_override("font_color", Color(0.8, 0.82, 0.9))
	_hud_status.text = "NIGHTLINE  /  TEST DRIVE"
	root.add_child(_hud_status)
	_add_touch_button(root, "‹", "left", Vector2(28, -118), Vector2(82, 82), Control.PRESET_BOTTOM_LEFT)
	_add_touch_button(root, "›", "right", Vector2(120, -118), Vector2(82, 82), Control.PRESET_BOTTOM_LEFT)
	_add_touch_button(root, "FRENO", "brake", Vector2(-210, -118), Vector2(88, 82), Control.PRESET_BOTTOM_RIGHT)
	_add_touch_button(root, "GAS", "throttle", Vector2(-112, -118), Vector2(88, 82), Control.PRESET_BOTTOM_RIGHT)
	_add_touch_button(root, "DRIFT", "handbrake", Vector2(-112, -210), Vector2(88, 72), Control.PRESET_BOTTOM_RIGHT)

func _add_touch_button(root: Control, caption: String, action: String, offset: Vector2, button_size: Vector2, preset: Control.LayoutPreset) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color(0.9, 0.96, 1.0))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.035, 0.08, 0.14, 0.78)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.0, 0.42, 0.58, 0.92)))
	root.add_child(button)
	button.set_anchors_and_offsets_preset(preset)
	button.position += offset
	button.button_down.connect(_set_touch.bind(action, true))
	button.button_up.connect(_set_touch.bind(action, false))

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.12, 0.78, 0.95, 0.85)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	return style

func _set_touch(action: String, pressed: bool) -> void:
	_touch[action] = pressed

func _process(delta: float) -> void:
	_elapsed += delta
	_telemetry_timer += delta
	_edge_warning_cooldown = maxf(0.0, _edge_warning_cooldown - delta)
	var throttle: bool = Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W) or _touch["throttle"]
	var brake: bool = Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S) or _touch["brake"]
	var left: bool = Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A) or _touch["left"]
	var right: bool = Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D) or _touch["right"]
	var handbrake: bool = _touch["handbrake"] or Input.is_key_pressed(KEY_SPACE)
	_set_brake_lights(brake or handbrake or (_speed < -0.1 and not throttle))
	if throttle:
		_speed = move_toward(_speed, MAX_SPEED, ACCELERATION * delta)
	elif brake:
		_speed = move_toward(_speed, -REVERSE_SPEED, BRAKING * delta)
	else:
		_speed = move_toward(_speed, 0.0, DRAG * delta)
	if handbrake:
		_speed = move_toward(_speed, 0.0, 12.0 * delta)

	var steer_input := float(right) - float(left)
	var weather_grip := float(_climate.call("get_surface_grip")) if _climate != null and _climate.has_method("get_surface_grip") else 1.0
	var grip := (0.42 if handbrake else 1.0) * weather_grip
	_steer = move_toward(_steer, steer_input, delta * 4.5)
	var speed_factor := clampf(absf(_speed) / MAX_SPEED, 0.0, 1.0)
	_car.rotation.y += _steer * STEERING_RATE * speed_factor * grip * delta * signf(_speed if absf(_speed) > 0.1 else 1.0)
	var lateral_target := steer_input * absf(_speed) * (0.36 if handbrake else 0.075) / maxf(weather_grip, 0.6)
	_lateral_speed = move_toward(_lateral_speed, lateral_target, delta * (8.0 if handbrake else 19.0))
	var forward := Vector3(sin(_car.rotation.y), 0.0, cos(_car.rotation.y))
	var right_vector := Vector3(cos(_car.rotation.y), 0.0, -sin(_car.rotation.y))
	_car.position += (forward * _speed + right_vector * _lateral_speed) * delta
	_car.position.y = 0.4 + sin(_elapsed * 18.0) * 0.008 * speed_factor
	if _body_visual != null:
		_body_visual.rotation.z = lerpf(_body_visual.rotation.z, -_steer * (0.11 if handbrake else 0.055) * speed_factor, delta * 5.0)
		_body_visual.rotation.x = lerpf(_body_visual.rotation.x, -0.035 * speed_factor if throttle else 0.025 * speed_factor if brake else 0.0, delta * 3.5)
	for wheel in _wheel_nodes:
		wheel.rotation.x += _speed * delta / 0.36

	for i in range(_traffic.size()):
		var traffic_entry: Dictionary = _traffic[i]
		var traffic_node: Node3D = traffic_entry["node"]
		traffic_node.position.z -= float(traffic_entry["speed"]) * delta
		if traffic_node.position.z < _car.position.z - 30.0:
			traffic_node.position.z = _car.position.z + 72.0 + float(i) * 11.0
		_traffic_hit_cooldowns[i] = maxf(0.0, float(_traffic_hit_cooldowns.get(i, 0.0)) - delta)
		var separation := _car.global_position.distance_to(traffic_node.global_position)
		if separation < 2.15 and _traffic_hit_cooldowns[i] <= 0.0:
			_speed *= 0.48
			_lateral_speed += 4.5 if _car.position.x <= traffic_node.position.x else -4.5
			_traffic_hit_cooldowns[i] = 1.25
			NightlineLog.warning("TRAFFIC_CONTACT vehicle=%d speed_kmh=%d" % [i, int(absf(_speed) * 3.6)])

	if absf(_car.position.x) > ROAD_HALF_WIDTH:
		_car.position.x = clampf(_car.position.x, -ROAD_HALF_WIDTH, ROAD_HALF_WIDTH)
		_speed *= 0.86
		_lateral_speed *= -0.22
		if _edge_warning_cooldown <= 0.0:
			NightlineLog.warning("ROAD_EDGE_CONTACT")
			_edge_warning_cooldown = 1.5

	var target := _car.position + Vector3(0.0, 3.1, -7.8).rotated(Vector3.UP, _car.rotation.y)
	_cam.position = _cam.position.lerp(target, clampf(delta * 5.0, 0.0, 1.0))
	_cam.look_at(_car.position + forward * 5.0 + Vector3.UP * 0.8, Vector3.UP)
	_cam.fov = lerpf(_cam.fov, 68.0 + speed_factor * 13.0, delta * 2.8)
	_hud_speed.text = "%03d  KM/H" % int(absf(_speed) * 3.6)
	_hud_status.text = "DRIFT ACTIVO" if handbrake else "TRÁFICO AMBIENTAL" if not _traffic.is_empty() else "NIGHTLINE  /  TEST DRIVE"
	if _telemetry_timer >= 10.0:
		_telemetry_timer = 0.0
		NightlineLog.info("TELEMETRY speed_kmh=%d lateral=%.2f steer=%.2f drift=%s fps=%d" % [int(absf(_speed) * 3.6), _lateral_speed, _steer, str(handbrake), Engine.get_frames_per_second()])
