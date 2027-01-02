extends Node3D
class_name NightlineClimateController

@export var city_id := "LOC-MET"
@export var cycle_duration_seconds := 2160.0
@export var transition_seconds := 30.0
@export var auto_cycle := true
@export_range(0.0, 24.0, 0.1) var starting_hour := 21.0
@export var environment_path: NodePath = NodePath("../WorldEnvironment")
@export var sun_path: NodePath = NodePath("../DirectionalLight3D")

const WEATHER := {
	"LOC-MET": {"kind":"rain","wetness":0.78,"fog":0.012,"visibility":95.0,"grip":0.78,"rain":0.72},
	"LOC-COS": {"kind":"sea_mist","wetness":0.24,"fog":0.006,"visibility":180.0,"grip":0.94,"rain":0.0},
	"LOC-IND": {"kind":"industrial_rain","wetness":0.68,"fog":0.018,"visibility":85.0,"grip":0.82,"rain":0.46},
	"LOC-SIE": {"kind":"mountain_fog","wetness":0.48,"fog":0.028,"visibility":62.0,"grip":0.88,"rain":0.18},
	"LOC-VAL": {"kind":"desert_dust","wetness":0.04,"fog":0.004,"visibility":145.0,"grip":0.97,"rain":0.0},
	"LOC-ANT": {"kind":"clear_night","wetness":0.12,"fog":0.005,"visibility":210.0,"grip":0.96,"rain":0.0}
}
var _environment: WorldEnvironment
var _sun: DirectionalLight3D
var _clock := 0.0
var _hour := 21.0
var _transition_elapsed := 0.0
var _current: Dictionary = {}
var _from: Dictionary = {}
var _target: Dictionary = {}
var _rain: GPUParticles3D
var _dust: GPUParticles3D

func _ready() -> void:
	_environment = get_node_or_null(environment_path) as WorldEnvironment
	_sun = get_node_or_null(sun_path) as DirectionalLight3D
	_hour = starting_hour
	_clock = cycle_duration_seconds * _hour / 24.0
	_create_particles()
	_target = _weather_for(city_id)
	_current = _target.duplicate(true)
	_from = _current.duplicate(true)
	_apply_weather(1.0)
	_apply_time()
	print("[NIGHTLINE][CLIMATE] ready city=%s cycle_seconds=%.0f" % [city_id, cycle_duration_seconds])

func _process(delta: float) -> void:
	if auto_cycle:
		_clock = fposmod(_clock + delta, maxf(60.0, cycle_duration_seconds))
		_hour = 24.0 * _clock / maxf(60.0, cycle_duration_seconds)
	_transition_elapsed = minf(_transition_elapsed + delta, transition_seconds)
	var blend := 1.0 if transition_seconds <= 0.0 else smoothstep(0.0, 1.0, _transition_elapsed / transition_seconds)
	_apply_weather(blend)
	_apply_time()

func set_city_weather(next_city_id: String, duration: float = 30.0) -> bool:
	if not WEATHER.has(next_city_id):
		return false
	city_id = next_city_id
	_from = _current.duplicate(true)
	_target = _weather_for(city_id)
	_transition_elapsed = 0.0
	transition_seconds = maxf(0.0, duration)
	print("[NIGHTLINE][CLIMATE] transition city=%s weather=%s duration=%.1f" % [city_id, _target.kind, transition_seconds])
	if transition_seconds <= 0.0:
		_current = _target.duplicate(true)
		_from = _current.duplicate(true)
		_apply_weather(1.0)
	return true

func set_mission_time(hour: float, lock_clock: bool = true) -> void:
	_hour = fposmod(hour, 24.0)
	_clock = cycle_duration_seconds * _hour / 24.0
	auto_cycle = not lock_clock

func get_hour() -> float:
	return _hour

func get_weather_state() -> Dictionary:
	var result := _current.duplicate(true)
	result["city_id"] = city_id
	result["hour"] = _hour
	return result

func get_surface_grip() -> float:
	return clampf(float(_current.get("grip", 1.0)), 0.55, 1.0)

func get_visibility_distance() -> float:
	return float(_current.get("visibility", 180.0))

func _weather_for(id: String) -> Dictionary:
	return WEATHER.get(id, WEATHER["LOC-MET"]).duplicate(true)

func _apply_weather(blend: float) -> void:
	for key in ["wetness","fog","visibility","grip","rain"]:
		_current[key] = lerpf(float(_from.get(key, 0.0)), float(_target.get(key, 0.0)), blend)
	_current["kind"] = _target.get("kind", "clear")
	if _environment != null and _environment.environment != null:
		var env := _environment.environment
		env.fog_enabled = float(_current.fog) > 0.003
		env.fog_density = float(_current.fog)
		env.fog_light_color = Color("#8193a8") if city_id == "LOC-SIE" else Color("#6b7783") if city_id == "LOC-IND" else Color("#8498a5")
		env.adjustment_enabled = true
		env.adjustment_contrast = 1.08
		env.adjustment_saturation = 1.0 - float(_current.wetness) * 0.08
	if _rain != null:
		_rain.emitting = float(_current.rain) > 0.03
		_rain.amount_ratio = clampf(float(_current.rain), 0.0, 1.0)
	if _dust != null:
		_dust.emitting = city_id == "LOC-VAL"
		_dust.amount_ratio = 0.35 if city_id == "LOC-VAL" else 0.0

func _apply_time() -> void:
	var daylight := clampf((sin((_hour - 6.0) * TAU / 24.0) + 0.12) / 1.12, 0.0, 1.0)
	if _sun != null:
		_sun.light_energy = lerpf(0.12, 1.0, daylight)
		_sun.light_color = Color("#f2b77a").lerp(Color("#c9dcff"), daylight)
	if _environment != null and _environment.environment != null:
		_environment.environment.ambient_light_energy = lerpf(0.18, 0.62, daylight)
		_environment.environment.background_color = Color("#07101d").lerp(Color("#8ca3b7"), daylight)
		_environment.environment.ambient_light_color = Color("#35445f").lerp(Color("#d2dce4"), daylight)

func _create_particles() -> void:
	_rain = GPUParticles3D.new()
	_rain.name = "RainField"
	_rain.amount = 320
	_rain.lifetime = 1.1
	_rain.visibility_aabb = AABB(Vector3(-24,-8,-28), Vector3(48,28,56))
	_rain.position = Vector3(0,12,4)
	var rain_process := ParticleProcessMaterial.new()
	rain_process.direction = Vector3(-0.12,-1.0,0.04)
	rain_process.initial_velocity_min = 15.0
	rain_process.initial_velocity_max = 22.0
	rain_process.gravity = Vector3(0,-2,0)
	rain_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_process.emission_box_extents = Vector3(22,10,26)
	_rain.process_material = rain_process
	var rain_mesh := BoxMesh.new()
	rain_mesh.size = Vector3(0.018,0.42,0.018)
	var rain_mat := StandardMaterial3D.new()
	rain_mat.albedo_color = Color(0.55,0.72,0.86,0.55)
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mesh.material = rain_mat
	_rain.draw_pass_1 = rain_mesh
	add_child(_rain)
	_dust = GPUParticles3D.new()
	_dust.name = "DesertDustField"
	_dust.amount = 120
	_dust.lifetime = 5.0
	_dust.visibility_aabb = AABB(Vector3(-24,-3,-28), Vector3(48,10,56))
	_dust.position = Vector3(0,1.2,4)
	var dust_process := ParticleProcessMaterial.new()
	dust_process.direction = Vector3(1,0.08,0)
	dust_process.spread = 32.0
	dust_process.initial_velocity_min = 0.7
	dust_process.initial_velocity_max = 2.2
	dust_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	dust_process.emission_box_extents = Vector3(18,1.8,24)
	_dust.process_material = dust_process
	var dust_mesh := SphereMesh.new()
	dust_mesh.radius = 0.045
	dust_mesh.height = 0.09
	var dust_mat := StandardMaterial3D.new()
	dust_mat.albedo_color = Color(0.72,0.49,0.29,0.24)
	dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust_mesh.material = dust_mat
	_dust.draw_pass_1 = dust_mesh
	add_child(_dust)
