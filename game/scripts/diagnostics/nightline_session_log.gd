extends Node

# Registro local por sesión. No envía datos ni identificadores personales.
const LOG_DIR := "user://NIGHTLINE_Logs"
var _file: FileAccess
var _session_id := ""

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(LOG_DIR))
	_session_id = Time.get_datetime_string_from_system(true).replace(":", "-").replace(" ", "_")
	var path := LOG_DIR + "/session_" + _session_id + ".log"
	_file = FileAccess.open(path, FileAccess.WRITE_READ)
	if _file == null:
		push_warning("[NIGHTLINE][LOG] No se pudo abrir el registro: " + path)
		return
	_file.seek_end()
	_write("INFO", "SESSION_START")
	_write("INFO", "engine=" + str(Engine.get_version_info().get("string", "unknown")))
	_write("INFO", "platform=" + OS.get_name())
	_write("INFO", "device_model=" + OS.get_model_name())
	_write("INFO", "user_data_dir=" + OS.get_user_data_dir())
	print("[NIGHTLINE][LOG] Registro local: " + path)

func info(message: String) -> void:
	_write("INFO", message)

func warning(message: String) -> void:
	_write("WARNING", message)

func error(message: String) -> void:
	_write("ERROR", message)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_write("LIFECYCLE", "APPLICATION_PAUSED")
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_write("LIFECYCLE", "APPLICATION_RESUMED")

func _exit_tree() -> void:
	_write("INFO", "SESSION_END")
	if _file != null:
		_file.flush()
		_file.close()

func _write(level: String, message: String) -> void:
	if _file == null:
		return
	var safe_message := message.replace("\n", " ").replace("\r", " ")
	_file.store_line("[%s] [%s] %s" % [Time.get_datetime_string_from_system(true), level, safe_message])
	_file.flush()
