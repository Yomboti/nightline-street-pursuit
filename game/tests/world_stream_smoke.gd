extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		printerr("[NIGHTLINE][TEST] Could not load main scene")
		quit(1)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	var streamer := scene.get_node_or_null("CityStream")
	var car := scene.get_node_or_null("Car") as Node3D
	if streamer == null or car == null:
		printerr("[NIGHTLINE][TEST] Required world/player nodes are missing")
		quit(1)
		return
	var active: Dictionary = streamer.get("_active_sectors")
	if active.size() != 6:
		printerr("[NIGHTLINE][TEST] Expected six loaded sectors at startup, got %d" % active.size())
		quit(1)
		return
	car.position.z = 193.0
	await process_frame
	active = streamer.get("_active_sectors")
	if active.size() != 6 or not active.has(1) or not active.has(6):
		printerr("[NIGHTLINE][TEST] Sector window did not move with player: %s" % str(active.keys()))
		quit(1)
		return
	print("[NIGHTLINE][TEST] City streaming smoke test passed: six sectors loaded and window advanced")
	quit(0)
