extends Node

# Perfiles de resolución 3D. No reducen contenido, tráfico ni distancia lógica del mundo.
const SETTINGS_PATH := "user://nightline_graphics.cfg"
const PROFILES := {
	"ultra": 1.0,
	"high": 0.92,
	"balanced": 0.82,
	"performance": 0.72
}

var _active_profile := "high"

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		var saved := str(config.get_value("graphics", "profile", "high"))
		if PROFILES.has(saved):
			_active_profile = saved
	_apply_scale()
	NightlineLog.info("GRAPHICS_PROFILE active=%s scale=%.2f" % [_active_profile, float(PROFILES[_active_profile])])

func get_active_profile() -> String:
	return _active_profile

func get_available_profiles() -> PackedStringArray:
	return PackedStringArray(PROFILES.keys())

func get_active_scale() -> float:
	return float(PROFILES[_active_profile])

func get_profile_scale(profile_name: String) -> float:
	if not PROFILES.has(profile_name):
		return -1.0
	return float(PROFILES[profile_name])

func set_profile(profile_name: String) -> bool:
	if not PROFILES.has(profile_name):
		NightlineLog.warning("GRAPHICS_PROFILE rejected=%s" % profile_name)
		return false
	_active_profile = profile_name
	_apply_scale()
	var config := ConfigFile.new()
	config.set_value("graphics", "profile", _active_profile)
	var result := config.save(SETTINGS_PATH)
	if result != OK:
		NightlineLog.warning("GRAPHICS_PROFILE save_failed code=%d" % result)
	NightlineLog.info("GRAPHICS_PROFILE changed=%s scale=%.2f" % [_active_profile, float(PROFILES[_active_profile])])
	return result == OK

func _apply_scale() -> void:
	var viewport := get_viewport()
	if viewport != null:
		viewport.scaling_3d_scale = float(PROFILES[_active_profile])
