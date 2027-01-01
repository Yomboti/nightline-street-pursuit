extends Node

# NIGHTLINE — primer prototipo de conducción controlable.
# La física es provisional y está aislada para sustituirse por SYS-01
# cuando se recuperen e integren sus fuentes originales.
const MAX_SPEED := 42.0
const REVERSE_SPEED := 10.0
const ACCELERATION := 19.0
const BRAKING := 34.0
const DRAG := 7.5
const STEERING_RATE := 1.55
const ROAD_HALF_WIDTH := 3.45
const LOOP_START := -20.0
const LOOP_END := 24.0

var _car: Node3D
var _cam: Camera3D
var _speed := 0.0
var _steer := 0.0
var _touch := {"left": false, "right": false, "throttle": false, "brake": false, "handbrake": false}
var _hud_speed: Label
var _hud_status: Label
var _elapsed := 0.0
var _telemetry_timer := 0.0
var _wheel_nodes: Array[MeshInstance3D] = []
var _traffic: Array[Dictionary] = []
var _body_visual: Node3D

func _ready() -> void:
	_car = get_node("../Car") as Node3D
	_cam = get_node("../Camera3D") as Camera3D
	_build_street()
	_build_wheels()
	_body_visual = _car.get_node("Body") as Node3D
	_build_traffic()
	_build_road_markings()
	_build_headlights()
	_build_touch_hud()
	print("[NIGHTLINE][BOOT] Godot 4.8 driving prototype ready")
	NightlineLog.info("Driving prototype scene ready")
	print("[NIGHTLINE][INPUT] Keyboard arrows/WASD and on-screen controls active")
	NightlineLog.info("Input initialized: keyboard and touch HUD")

func _build_street() -> void:
	var buildings: Node3D = get_node("../Buildings")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var neon_colors: Array[Color] = [
		Color(1.0, 0.0, 0.5), Color(0.0, 0.9, 1.0),
		Color(1.0, 0.7, 0.0), Color(0.5, 0.2, 1.0)
	]
	for i in range(-14, 15):
		for side in [-1.0, 1.0]:
			if rng.randf() < 0.12:
				continue
			var height := rng.randf_range(4.0, 12.0)
			var width := rng.randf_range(2.5, 4.0)
			var depth := rng.randf_range(2.5, 4.0)
			var building := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(width, height, depth)
			building.mesh = mesh
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.035, 0.035, 0.075)
			material.roughness = 0.82
			building.material_override = material
			building.position = Vector3(side * rng.randf_range(6.5, 9.0), height * 0.5, float(i) * 4.0 + rng.randf_range(-1.0, 1.0))
			buildings.add_child(building)
			var window_material := StandardMaterial3D.new()
			var window_color: Color = neon_colors[rng.randi_range(0, neon_colors.size() - 1)]
			window_material.albedo_color = window_color
			window_material.emission_enabled = true
			window_material.emission = window_color
			window_material.emission_energy_multiplier = 1.35
			for w in range(3):
				if rng.randf() < 0.35:
					continue
				var window_mesh := MeshInstance3D.new()
				var window_box := BoxMesh.new()
				window_box.size = Vector3(0.5, 0.6, 0.08)
				window_mesh.mesh = window_box
				window_mesh.material_override = window_material
				window_mesh.position = Vector3(building.position.x - side * (width * 0.5 + 0.05), rng.randf_range(1.2, maxf(1.3, height - 0.8)), building.position.z + rng.randf_range(-depth * 0.3, depth * 0.3))
				buildings.add_child(window_mesh)
		if i % 3 == 0:
			for side2 in [-1.0, 1.0]:
				var pole := MeshInstance3D.new()
				var pole_mesh := BoxMesh.new()
				pole_mesh.size = Vector3(0.12, 3.2, 0.12)
				pole.mesh = pole_mesh
				pole.position = Vector3(side2 * 4.6, 1.6, float(i) * 4.0)
				buildings.add_child(pole)
				var lamp := OmniLight3D.new()
				lamp.light_color = Color(1.0, 0.72, 0.38)
				lamp.light_energy = 0.55
				lamp.omni_range = 6.5
				lamp.position = Vector3(side2 * 4.6, 3.2, float(i) * 4.0)
				buildings.add_child(lamp)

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
		get_parent().add_child(traffic_car)
		traffic_car.position = Vector3(-1.75 if i % 2 == 0 else 1.75, 0.38, start_positions[i])
		_traffic.append({"node": traffic_car, "speed": 7.0 + float(i % 3) * 1.8})

func _build_road_markings() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.62, 0.72)
	material.emission_enabled = true
	material.emission = Color(0.12, 0.18, 0.28)
	material.emission_energy_multiplier = 0.35
	for z in range(-22, 31, 6):
		var dash := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.075, 0.025, 1.7)
		dash.mesh = mesh
		dash.material_override = material
		dash.position = Vector3(0, 0.12, float(z) + 4.0)
		get_parent().add_child(dash)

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
	var throttle: bool = Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W) or _touch["throttle"]
	var brake: bool = Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S) or _touch["brake"]
	var left: bool = Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A) or _touch["left"]
	var right: bool = Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D) or _touch["right"]
	var handbrake: bool = _touch["handbrake"] or Input.is_key_pressed(KEY_SPACE)
	if throttle:
		_speed = move_toward(_speed, MAX_SPEED, ACCELERATION * delta)
	elif brake:
		_speed = move_toward(_speed, -REVERSE_SPEED, BRAKING * delta)
	else:
		_speed = move_toward(_speed, 0.0, DRAG * delta)
	if handbrake:
		_speed = move_toward(_speed, 0.0, 12.0 * delta)
	var steer_input := float(right) - float(left)
	var grip := 0.48 if handbrake else 1.0
	_steer = move_toward(_steer, steer_input, delta * 4.5)
	var speed_factor := clampf(absf(_speed) / MAX_SPEED, 0.0, 1.0)
	_car.rotation.y += _steer * STEERING_RATE * speed_factor * grip * delta * signf(_speed if absf(_speed) > 0.1 else 1.0)
	var forward := Vector3(sin(_car.rotation.y), 0.0, cos(_car.rotation.y))
	_car.position += forward * _speed * delta
	_car.position.y = 0.4 + sin(_elapsed * 18.0) * 0.008 * speed_factor
	if _body_visual != null:
		_body_visual.rotation.z = lerpf(_body_visual.rotation.z, -_steer * 0.075 * speed_factor, delta * 5.0)
		_body_visual.rotation.x = lerpf(_body_visual.rotation.x, -0.025 * speed_factor if throttle else 0.018 * speed_factor if brake else 0.0, delta * 3.5)
	for wheel in _wheel_nodes:
		wheel.rotation.x += _speed * delta / 0.36
	for traffic_entry in _traffic:
		var traffic_node: Node3D = traffic_entry["node"]
		traffic_node.position.z -= float(traffic_entry["speed"]) * delta
		if traffic_node.position.z < LOOP_START - 4.0:
			traffic_node.position.z = LOOP_END + 8.0
	_car.position.x = clampf(_car.position.x, -ROAD_HALF_WIDTH, ROAD_HALF_WIDTH)
	if _car.position.z > LOOP_END:
		_car.position.z = LOOP_START
	elif _car.position.z < LOOP_START:
		_car.position.z = LOOP_END
	var target := _car.position + Vector3(0.0, 3.1, -7.8).rotated(Vector3.UP, _car.rotation.y)
	_cam.position = _cam.position.lerp(target, clampf(delta * 5.0, 0.0, 1.0))
	_cam.look_at(_car.position + forward * 5.0 + Vector3.UP * 0.8, Vector3.UP)
	_cam.fov = lerpf(_cam.fov, 68.0 + speed_factor * 13.0, delta * 2.8)
	_hud_speed.text = "%03d  KM/H" % int(absf(_speed) * 3.6)
	_hud_status.text = "DRIFT ACTIVO" if handbrake else "TRÁFICO AMBIENTAL" if not _traffic.is_empty() else "NIGHTLINE  /  TEST DRIVE"
	if _telemetry_timer >= 10.0:
		_telemetry_timer = 0.0
		NightlineLog.info("TELEMETRY speed_kmh=%d steer=%.2f drift=%s fps=%d" % [int(absf(_speed) * 3.6), _steer, str(handbrake), Engine.get_frames_per_second()])
