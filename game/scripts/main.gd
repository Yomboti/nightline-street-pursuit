extends Node

# NIGHTLINE Proof — calle nocturna generada por codigo al arrancar.
# Sin depender del Editor: la escena base es texto (.tscn); esto anade
# edificios con ventanas emisivas y farolas a ambos lados de la calle.

var _time: float = 0.0
var _car: Node3D
var _cam: Camera3D
var _speed: float = 14.0


func _ready() -> void:
	_car = get_node("../Car") as Node3D
	_cam = get_node("../Camera3D") as Camera3D
	_build_street()
	print("NIGHTLINE Proof listo: calle nocturna generada.")


func _build_street() -> void:
	var buildings: Node3D = get_node("../Buildings")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var neon_colors: Array[Color] = [
		Color(1.0, 0.0, 0.5), Color(0.0, 0.9, 1.0),
		Color(1.0, 0.7, 0.0), Color(0.5, 0.2, 1.0),
	]

	for i in range(-14, 15):
		for side in [-1.0, 1.0]:
			if rng.randf() < 0.12:
				continue
			var height: float = rng.randf_range(4.0, 12.0)
			var width: float = rng.randf_range(2.5, 4.0)
			var depth: float = rng.randf_range(2.5, 4.0)

			var b := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(width, height, depth)
			b.mesh = box
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.05, 0.05, 0.11)
			mat.roughness = 0.85
			b.material_override = mat
			b.position = Vector3(side * rng.randf_range(6.5, 9.0), height * 0.5, float(i) * 4.0 + rng.randf_range(-1.0, 1.0))
			buildings.add_child(b)

			# Ventanas emisivas en la fachada que mira a la calle.
			var win_mat := StandardMaterial3D.new()
			var wc: Color = neon_colors[rng.randi_range(0, neon_colors.size() - 1)]
			win_mat.albedo_color = wc
			win_mat.emission_enabled = true
			win_mat.emission = wc
			win_mat.emission_energy_multiplier = 1.6
			for w in range(3):
				if rng.randf() < 0.35:
					continue
				var win := MeshInstance3D.new()
				var wbox := BoxMesh.new()
				wbox.size = Vector3(0.5, 0.6, 0.08)
				win.mesh = wbox
				win.material_override = win_mat
				var face_x: float = b.position.x - side * (width * 0.5 + 0.05)
				win.position = Vector3(face_x, rng.randf_range(1.2, height - 0.8), b.position.z + rng.randf_range(-depth * 0.3, depth * 0.3))
				buildings.add_child(win)

		# Farola cada pocos segmentos.
		if i % 3 == 0:
			for side2 in [-1.0, 1.0]:
				var pole := MeshInstance3D.new()
				var pbox := BoxMesh.new()
				pbox.size = Vector3(0.12, 3.2, 0.12)
				pole.mesh = pbox
				var pmat := StandardMaterial3D.new()
				pmat.albedo_color = Color(0.1, 0.1, 0.12)
				pole.material_override = pmat
				pole.position = Vector3(side2 * 4.6, 1.6, float(i) * 4.0)
				buildings.add_child(pole)

				var lamp := OmniLight3D.new()
				lamp.light_color = Color(1.0, 0.82, 0.4)
				lamp.light_energy = 0.7
				lamp.omni_range = 7.0
				lamp.position = Vector3(side2 * 4.6, 3.2, float(i) * 4.0)
				buildings.add_child(lamp)


func _process(delta: float) -> void:
	_time += delta
	# Avance automatico en bucle: la calle se desplaza bajo el coche.
	_car.position.z = fmod(_car.position.z + _speed * delta, 28.0) - 14.0
	_car.position.y = 0.4 + sin(_time * 18.0) * 0.012
	# Camara chase con leve retardo y FOV segun velocidad.
	if _cam:
		var target := Vector3(_car.position.x, 3.2, _car.position.z - 7.5)
		_cam.position = _cam.position.lerp(target, delta * 5.0)
		_cam.fov = lerpf(_cam.fov, 70.0 + _speed * 0.35, delta * 3.0)
