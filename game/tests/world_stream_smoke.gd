extends SceneTree

# R46 QA: terrain relief, slope-aware regional road geometry, and provisional route-length targets.

const NightlineCampaignRegistry = preload("res://scripts/content/campaign_registry.gd")
const Chapter03Story = preload("res://scripts/content/chapter_03_story.gd")
const CityIdentity = preload("res://scripts/world/city_identity.gd")

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	if not _test_world_route_graph():
		quit(1)
		return
	if not _test_world_geography_layout():
		quit(1)
		return
	var spatial_profiles := load("res://scripts/world/corridor_spatial_profiles.gd")
	var target_file := FileAccess.open("res://data/world/corridor_design_targets.json", FileAccess.READ)
	if target_file == null:
		printerr("[NIGHTLINE][TEST] Could not load corridor length envelopes")
		quit(1)
		return
	var target_data: Dictionary = JSON.parse_string(target_file.get_as_text())
	target_file.close()
	var target_by_id := {}
	for target in target_data.get("corridors", []):
		target_by_id[str(target.get("id", ""))] = target
	var route_pairs := {
		"RTE-01":["LOC-MET","LOC-COS"],"RTE-02":["LOC-MET","LOC-IND"],
		"RTE-03":["LOC-MET","LOC-ANT"],"RTE-04":["LOC-MET","LOC-SIE"],
		"RTE-05":["LOC-COS","LOC-IND"],"RTE-06":["LOC-IND","LOC-SIE"],
		"RTE-07":["LOC-SIE","LOC-VAL"],"RTE-08":["LOC-VAL","LOC-ANT"]
	}
	for route_id in spatial_profiles.get_corridor_ids():
		var route_node := Node3D.new()
		route_node.set_script(load("res://scripts/world/regional_corridor.gd"))
		route_node.set("corridor_id", route_id)
		route_node.set("from_city", route_pairs[route_id][0])
		route_node.set("to_city", route_pairs[route_id][1])
		route_node.set("structure_clearance_height", 6.0)
		root.add_child(route_node)
		await process_frame
		var route_stats: Dictionary = route_node.call("get_corridor_stats")
		var expected_type := str(spatial_profiles.get_profile(route_id).get("structure_type", "none"))
		var grade := float(route_stats.get("max_grade", 1.0))
		var route_length := float(route_stats.get("road_length_local", 0.0))
		var route_target: Dictionary = target_by_id.get(route_id, {})
		var route_length_km := route_length / 1000.0
		var length_in_target_band := route_length_km >= float(route_target.get("length_min_km", 0.0)) - 0.05 and route_length_km <= float(route_target.get("length_max_km", 999.0)) + 0.05
		var structure_ok := expected_type == "none" or (bool(route_stats.get("structure_ready", false)) and float(route_stats.get("structure_subpath_length_m", 0.0)) > 0.0)
		var expected_secondary_type := str(spatial_profiles.get_profile(route_id).get("secondary_structure_type", "none"))
		var secondary_ok := expected_secondary_type == "none" or (str(route_stats.get("secondary_structure_type", "none")) == expected_secondary_type and bool(route_stats.get("secondary_structure_ready", false)) and float(route_stats.get("secondary_structure_subpath_length_m", 0.0)) > 0.0)
		if expected_secondary_type == "tunnel":
			secondary_ok = secondary_ok and int(route_stats.get("secondary_structure_collision_shapes", 0)) >= 3
		var tunnel_clearance_ok := expected_type != "tunnel" or (float(route_stats.get("structure_subpath_length_m", 0.0)) > 0.0 and int(route_stats.get("structure_collision_shapes", 0)) >= 3 and float(route_node.get("structure_clearance_height")) >= 4.5)
		var banking_angle := float(route_stats.get("max_bank_angle_degrees", 99.0))
		var transition_start := float(route_stats.get("biome_transition_start_fraction", -1.0))
		var transition_end := float(route_stats.get("biome_transition_end_fraction", -1.0))
		var transition_ok := transition_start >= 0.0 and transition_end <= 1.0 and transition_end > transition_start and float(route_stats.get("biome_transition_end_distance_m", 0.0)) > float(route_stats.get("biome_transition_start_distance_m", 0.0))
		if not bool(route_stats.get("ready", false)) or not length_in_target_band or grade > 0.12 or banking_angle > 20.0 or not transition_ok or not structure_ok or not secondary_ok or not tunnel_clearance_ok:
			printerr("[NIGHTLINE][TEST] Spatial corridor/grade/structure/vehicle-clearance QA failed for %s: %s" % [route_id, str(route_stats)])
			quit(1)
			return
		route_node.queue_free()
		await process_frame
	print("[NIGHTLINE][TEST] Eight corridor subtraces passed grade, banking, road collision, primary/secondary structures and tunnel clearance-envelope checks")
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		printerr("[NIGHTLINE][TEST] Could not load main scene")
		quit(1)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	var regional_probe := Node3D.new()
	regional_probe.set_script(load("res://scripts/world/regional_corridor.gd"))
	regional_probe.set("corridor_id", "QA-CURVED-REGIONAL")
	regional_probe.set("from_city", "LOC-MET")
	regional_probe.set("to_city", "LOC-SIE")
	regional_probe.set("structure_type", "bridge")
	regional_probe.set("points", PackedVector3Array([Vector3(0,0,0),Vector3(0,0,18),Vector3(4,0.4,34),Vector3(12,0.9,50),Vector3(18,1.2,64)]))
	root.add_child(regional_probe)
	if not bool(regional_probe.call("build_corridor")):
		printerr("[NIGHTLINE][TEST] Reusable regional corridor builder failed to create curved road/collision")
		quit(1)
		return
	var invalid_regional_probe := Node3D.new()
	invalid_regional_probe.set_script(load("res://scripts/world/regional_corridor.gd"))
	invalid_regional_probe.set("corridor_id", "QA-INVALID-REGIONAL")
	invalid_regional_probe.set("from_city", "LOC-MET")
	invalid_regional_probe.set("to_city", "LOC-COS")
	invalid_regional_probe.set("points", PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3(0,0,20)]))
	root.add_child(invalid_regional_probe)
	if bool(invalid_regional_probe.call("build_corridor")):
		printerr("[NIGHTLINE][TEST] Regional corridor builder accepted duplicate consecutive control points")
		quit(1)
		return
	invalid_regional_probe.free()
	var regional_stats: Dictionary = regional_probe.call("get_corridor_stats")
	if not bool(regional_stats.get("collision_created", false)) or int(regional_stats.get("mesh_count", 0)) < 4 or float(regional_stats.get("road_length_local", 0.0)) < 64.0 or int(regional_stats.get("spatial_points_authored", 0)) != 5 or not bool(regional_stats.get("structure_ready", false)) or str(regional_stats.get("structure_type", "")) != "bridge" or int(regional_stats.get("structure_support_count", 0)) < 1:
		printerr("[NIGHTLINE][TEST] Regional road/bridge integration is incomplete: %s" % str(regional_stats))
		quit(1)
		return
	var tunnel_probe := Node3D.new()
	tunnel_probe.set_script(load("res://scripts/world/regional_corridor.gd"))
	tunnel_probe.set("corridor_id", "QA-TUNNEL-REGIONAL")
	tunnel_probe.set("from_city", "LOC-MET")
	tunnel_probe.set("to_city", "LOC-COS")
	tunnel_probe.set("structure_type", "tunnel")
	tunnel_probe.set("points", PackedVector3Array([Vector3(0,0,0),Vector3(0,0,16),Vector3(3,0,32),Vector3(6,1,48)]))
	root.add_child(tunnel_probe)
	if not bool(tunnel_probe.call("build_corridor")):
		printerr("[NIGHTLINE][TEST] Regional tunnel integration failed")
		quit(1)
		return
	var tunnel_stats: Dictionary = tunnel_probe.call("get_corridor_stats")
	if not bool(tunnel_stats.get("structure_ready", false)) or str(tunnel_stats.get("structure_type", "")) != "tunnel" or int(tunnel_stats.get("structure_mesh_count", 0)) < 4:
		printerr("[NIGHTLINE][TEST] Tunnel shell/portal geometry is incomplete: %s" % str(tunnel_stats))
		quit(1)
		return
	var terrain_transition := Node3D.new()
	terrain_transition.set_script(load("res://scripts/world/terrain_sector.gd"))
	terrain_transition.set("sector_index", 0)
	terrain_transition.set("sector_length", 64.0)
	terrain_transition.set("world_seed", 9137)
	root.add_child(terrain_transition)
	var met_height := float(terrain_transition.call("_height_for_profile", "LOC-MET", 12.0, 32.0))
	var coast_height := float(terrain_transition.call("_height_for_profile", "LOC-COS", 12.0, 32.0))
	var transition_start := float(terrain_transition.call("get_transition_height_at", 12.0, 0.0, "LOC-MET", "LOC-COS", 0.0, 64.0))
	var transition_end := float(terrain_transition.call("get_transition_height_at", 12.0, 64.0, "LOC-MET", "LOC-COS", 0.0, 64.0))
	var transition_mid := float(terrain_transition.call("get_transition_blend", 32.0, 0.0, 64.0))
	if absf(transition_start - float(terrain_transition.call("_height_for_profile", "LOC-MET", 12.0, 0.0))) > 0.001 or absf(transition_end - float(terrain_transition.call("_height_for_profile", "LOC-COS", 12.0, 64.0))) > 0.001 or absf(transition_mid - 0.5) > 0.001 or not is_finite(met_height + coast_height):
		printerr("[NIGHTLINE][TEST] Regional biome/height transition endpoints or midpoint are invalid")
		quit(1)
		return
	terrain_transition.queue_free()
	tunnel_probe.queue_free()
	regional_probe.queue_free()
	await process_frame
	var streamer := scene.get_node_or_null("CityStream")
	var car := scene.get_node_or_null("Car") as Node3D
	if streamer == null or car == null:
		printerr("[NIGHTLINE][TEST] Required world/player nodes are missing")
		quit(1)
		return
	var controller := scene.get_node_or_null("DrivingController")
	if controller == null:
		printerr("[NIGHTLINE][TEST] Driving controller is missing")
		quit(1)
		return
	if scene.get_node_or_null("Car/FrontLighting/LeftHeadlamp") == null or scene.get_node_or_null("Car/LeftTailLamp") == null:
		printerr("[NIGHTLINE][TEST] Player vehicle lighting meshes are missing")
		quit(1)
		return
	for traffic_index in range(4):
		var traffic_car := controller.get_node_or_null("AmbientTraffic_%02d" % traffic_index)
		if traffic_car == null:
			printerr("[NIGHTLINE][TEST] Ambient traffic vehicle %d is missing" % traffic_index)
			quit(1)
			return
		if traffic_car.get_child_count() < 8:
			printerr("[NIGHTLINE][TEST] Ambient traffic vehicle %d has incomplete visual details" % traffic_index)
			quit(1)
			return
	# The same seed/index must reproduce every procedural building transform.
	var sector_a := _make_test_sector(12)
	var sector_b := _make_test_sector(12)
	var sector_coast := _make_test_sector(12)
	sector_coast.set("city_id", "LOC-COS")
	root.add_child(sector_a)
	root.add_child(sector_b)
	root.add_child(sector_coast)
	await process_frame
	var buildings_a := _find_building_multimesh(sector_a)
	var buildings_b := _find_building_multimesh(sector_b)
	if buildings_a == null or buildings_b == null:
		printerr("[NIGHTLINE][TEST] Procedural sector MultiMesh is missing")
		quit(1)
		return
	var art_stats: Dictionary = sector_a.call("get_visual_stats")
	if int(art_stats.get("buildings", 0)) != 18 or int(art_stats.get("windows", 0)) < 100 or int(art_stats.get("trees", 0)) != 8 or int(art_stats.get("street_lamps", 0)) != 8 or int(art_stats.get("street_props", 0)) < 16:
		printerr("[NIGHTLINE][TEST] Urban visual composition is incomplete: %s" % str(art_stats))
		quit(1)
		return
	if buildings_a.multimesh.instance_count != buildings_b.multimesh.instance_count:
		printerr("[NIGHTLINE][TEST] Procedural sector instance counts differ")
		quit(1)
		return
	if int(sector_a.call("get_layout_seed")) != int(sector_b.call("get_layout_seed")) or int(sector_a.call("get_layout_seed")) == int(sector_coast.call("get_layout_seed")):
		printerr("[NIGHTLINE][TEST] City-specific procedural seeds are not deterministic and distinct")
		quit(1)
		return
	for instance_index in range(buildings_a.multimesh.instance_count):
		var transform_a: Transform3D = buildings_a.multimesh.get_instance_transform(instance_index)
		var transform_b: Transform3D = buildings_b.multimesh.get_instance_transform(instance_index)
		if not transform_a.origin.is_equal_approx(transform_b.origin) or not transform_a.basis.is_equal_approx(transform_b.basis):
			printerr("[NIGHTLINE][TEST] Procedural sector generation is not deterministic at instance %d" % instance_index)
			quit(1)
			return
	var full_ev11 := NightlineCampaignRegistry.get_full_event("EV-11")
	if not full_ev11.has("story_detail") or (full_ev11["story_detail"].get("dialogue", []) as Array).is_empty():
		printerr("[NIGHTLINE][TEST] Campaign registry is not exposing authored Chapter 03 content")
		quit(1)
		return
	# Chapter 03 narrative content must preserve all five events and their unlock chain.
	var chapter_events := Chapter03Story.get_events_in_order()
	if chapter_events.size() != 5:
		printerr("[NIGHTLINE][TEST] Chapter 03 event registry is incomplete")
		quit(1)
		return
	var expected_ids := ["EV-11", "EV-12", "EV-13", "EV-14", "EV-15"]
	for event_index in range(expected_ids.size()):
		var event_data: Dictionary = chapter_events[event_index]
		if str(event_data.get("id", expected_ids[event_index])) != expected_ids[event_index] or str(event_data.get("city", "")) != "LOC-IND" or (event_index > 0 and str(event_data.get("unlock_after", "")) != expected_ids[event_index - 1]):
			printerr("[NIGHTLINE][TEST] Chapter 03 event order/unlock chain is invalid at %s" % expected_ids[event_index])
			quit(1)
			return
		if (event_data.get("dialogue", []) as Array).is_empty():
			printerr("[NIGHTLINE][TEST] Chapter 03 event has no authored dialogue: %s" % expected_ids[event_index])
			quit(1)
			return
	# Canonical vehicle blockouts must preserve each model's distinct proportions and signature details.
	var VehicleVisualFactory = load("res://scripts/content/vehicle_visual_factory.gd")
	for vehicle_id in ["CAR-01", "CAR-02", "CAR-03", "CAR-04"]:
		var vehicle_preview := Node3D.new()
		var body_preview := MeshInstance3D.new()
		body_preview.name = "Body"
		vehicle_preview.add_child(body_preview)
		var cabin_preview := MeshInstance3D.new()
		cabin_preview.name = "Cabin"
		vehicle_preview.add_child(cabin_preview)
		if not bool(VehicleVisualFactory.configure_vehicle(vehicle_preview, vehicle_id)):
			printerr("[NIGHTLINE][TEST] Canonical vehicle blockout failed: %s" % vehicle_id)
			quit(1)
			return
		var details := vehicle_preview.get_node_or_null("CanonicalBodyDetails")
		var wheel_set := vehicle_preview.get_node_or_null("WheelSet")
		print("[NIGHTLINE][TEST] vehicle %s details=%d mirrors=%s/%s glazing=%s wheels=%d spokes_rf=%s meta=%s" % [vehicle_id, details.get_child_count() if details != null else -1, details.get_node_or_null("Mirror_L") != null if details != null else false, details.get_node_or_null("Mirror_R") != null if details != null else false, vehicle_preview.get_node_or_null("Cabin_Glazing_And_Trim") != null, wheel_set.get_child_count() if wheel_set != null else -1, wheel_set.get_node_or_null("Spokes_R_F") != null if wheel_set != null else false, str(vehicle_preview.get_meta("nightline_vehicle_id"))])
		if not (body_preview.mesh is ArrayMesh) or (body_preview.mesh as ArrayMesh).get_surface_count() != 1:
			printerr("[NIGHTLINE][TEST] Vehicle body shell is not a generated tapered mesh: %s" % vehicle_id)
			quit(1)
			return
		if details == null or details.get_child_count() < 32 or details.get_node_or_null("Mirror_L") == null or details.get_node_or_null("Mirror_R") == null or vehicle_preview.get_node_or_null("Cabin_Glazing_And_Trim") == null or wheel_set == null or wheel_set.get_child_count() < 12 or wheel_set.get_node_or_null("Spokes_R_F") == null or str(vehicle_preview.get_meta("nightline_vehicle_id")) != vehicle_id:
			printerr("[NIGHTLINE][TEST] Canonical vehicle details are incomplete: %s" % vehicle_id)
			quit(1)
			return
		vehicle_preview.free()
	# Each canonical city must produce a distinct architectural height band and matching road material.
	var city_ids := ["LOC-MET", "LOC-COS", "LOC-IND", "LOC-SIE", "LOC-VAL", "LOC-ANT"]
	var city_height_maxima: Dictionary = {}
	for city_id in city_ids:
		var city_sector := Node3D.new()
		city_sector.set_script(load("res://scripts/world/city_sector.gd"))
		city_sector.set("sector_index", 12)
		city_sector.set("sector_length", 64.0)
		city_sector.set("world_seed", 9137)
		city_sector.set("city_id", city_id)
		root.add_child(city_sector)
		await process_frame
		var city_stats: Dictionary = city_sector.call("get_visual_stats")
		if str(city_stats.get("city_id", "")) != city_id or int(city_stats.get("buildings", 0)) != 18 or int(city_stats.get("landmark_elements", 0)) < 3 or city_sector.get_node_or_null("CityIdentityLandmark") == null:
			printerr("[NIGHTLINE][TEST] City profile failed to build for %s: %s" % [city_id, str(city_stats)])
			quit(1)
			return
		var city_buildings := _find_building_multimesh(city_sector)
		if city_buildings == null:
			printerr("[NIGHTLINE][TEST] City %s has no building mesh" % city_id)
			quit(1)
			return
		city_height_maxima[city_id] = float(city_stats.get("building_height_max", 0.0))
		city_sector.queue_free()
		await process_frame
	if float(city_height_maxima["LOC-MET"]) < 35.0 or float(city_height_maxima["LOC-VAL"]) > 16.0 or float(city_height_maxima["LOC-ANT"]) > 19.0:
		printerr("[NIGHTLINE][TEST] City skyline profiles are not distinct: %s" % str(city_height_maxima))
		quit(1)
		return
	sector_a.queue_free()
	sector_b.queue_free()
	await process_frame
	var active: Dictionary = streamer.get("_active_sectors")
	var initial_stats: Dictionary = streamer.call("get_stream_stats")
	var world_visual_stats: Dictionary = streamer.call("get_world_visual_stats")
	if int(world_visual_stats.get("sectors", 0)) != 6 or int(world_visual_stats.get("buildings", 0)) != 108 or int(world_visual_stats.get("street_lamps", 0)) != 48 or int(world_visual_stats.get("trees", 0)) != 48 or int(world_visual_stats.get("landmark_elements", 0)) < 18:
		printerr("[NIGHTLINE][TEST] Active world visual inventory is incomplete: %s" % str(world_visual_stats))
		quit(1)
		return
	var stream_stats: Dictionary = initial_stats
	car.position.z = 1.0
	await process_frame
	stream_stats = streamer.call("get_stream_stats")
	if int(stream_stats.get("created_sectors", 0)) != 6 or int(stream_stats.get("released_sectors", 0)) != 0 or int(stream_stats.get("active_sectors", 0)) != 6:
		printerr("[NIGHTLINE][TEST] Moving inside the same sector caused unnecessary streaming churn: %s" % str(stream_stats))
		quit(1)
		return
	if int(initial_stats.get("created_sectors", 0)) != 6:
		printerr("[NIGHTLINE][TEST] Initial sector creation count is invalid: %s" % str(initial_stats))
		quit(1)
		return
	if active.size() != 6:
		printerr("[NIGHTLINE][TEST] Expected six loaded sectors at startup, got %d" % active.size())
		quit(1)
		return
	car.position.z = 193.0
	await process_frame
	active = streamer.get("_active_sectors")
	if active.size() != 6 or not active.has(1) or not active.has(6):
		printerr("[NIGHTLINE][TEST] Sector window did not move forward with player: %s" % str(active.keys()))
		quit(1)
		return
	stream_stats = streamer.call("get_stream_stats")
	if int(stream_stats.get("created_sectors", 0)) != 9 or int(stream_stats.get("released_sectors", 0)) != 3 or int(stream_stats.get("peak_active_sectors", 0)) != 6:
		printerr("[NIGHTLINE][TEST] Forward stream lifecycle counters are invalid: %s" % str(stream_stats))
		quit(1)
		return
	car.position.z = -193.0
	await process_frame
	active = streamer.get("_active_sectors")
	stream_stats = streamer.call("get_stream_stats")
	if active.size() != 6 or not active.has(-6) or not active.has(-1):
		printerr("[NIGHTLINE][TEST] Sector window did not move backward: %s" % str(active.keys()))
		quit(1)
		return
	if int(stream_stats.get("created_sectors", 0)) != 15 or int(stream_stats.get("released_sectors", 0)) != 9 or int(stream_stats.get("peak_active_sectors", 0)) != 6:
		printerr("[NIGHTLINE][TEST] Reverse stream lifecycle counters are invalid: %s" % str(stream_stats))
		quit(1)
		return
	car.position.z = 193.0
	await process_frame
	active = streamer.get("_active_sectors")
	if active.size() != 6 or not active.has(1) or not active.has(6):
		printerr("[NIGHTLINE][TEST] Sector window did not recover after reverse travel")
		quit(1)
		return
	# A long-distance teleport must replace the window directly, without accumulating sectors.
	car.position.z = 64001.0
	await process_frame
	active = streamer.get("_active_sectors")
	stream_stats = streamer.call("get_stream_stats")
	if active.size() != 6 or not active.has(998) or not active.has(1003) or streamer.get_child_count() != 6:
		printerr("[NIGHTLINE][TEST] Large forward jump left an invalid sector window: %s" % str(active.keys()))
		quit(1)
		return
	if int(stream_stats.get("created_sectors", 0)) != 27 or int(stream_stats.get("released_sectors", 0)) != 21:
		printerr("[NIGHTLINE][TEST] Large-jump lifecycle counters are invalid: %s" % str(stream_stats))
		quit(1)
		return
	# floor() must map an exact negative boundary (-64 m) to sector -1.
	car.position.z = -64.0
	await process_frame
	active = streamer.get("_active_sectors")
	if active.size() != 6 or not active.has(-3) or not active.has(2) or streamer.get_child_count() != 6:
		printerr("[NIGHTLINE][TEST] Exact negative sector boundary was mapped incorrectly: %s" % str(active.keys()))
		quit(1)
		return
	car.position.z = 193.0
	await process_frame
	active = streamer.get("_active_sectors")
	stream_stats = streamer.call("get_stream_stats")
	if active.size() != 6 or not active.has(1) or not active.has(6) or streamer.get_child_count() != 6:
		printerr("[NIGHTLINE][TEST] Streamer did not recover after a large reverse jump")
		quit(1)
		return
	if int(stream_stats.get("created_sectors", 0)) != 37 or int(stream_stats.get("released_sectors", 0)) != 31 or int(stream_stats.get("peak_active_sectors", 0)) != 6:
		printerr("[NIGHTLINE][TEST] Final stream lifecycle counters are invalid: %s" % str(stream_stats))
		quit(1)
		return
	# Runtime city-profile switching rebuilds the active window without changing global map coordinates.
	if bool(streamer.call("set_city_profile", "LOC-UNKNOWN")):
		printerr("[NIGHTLINE][TEST] Streamer accepted an unknown city profile")
		quit(1)
		return
	for city_id in city_ids:
		if not bool(streamer.call("set_city_profile", city_id)):
			printerr("[NIGHTLINE][TEST] Streamer rejected canonical city profile: %s" % city_id)
			quit(1)
			return
		await process_frame
		var city_window: Dictionary = streamer.get("_active_sectors")
		if city_window.size() != 6:
			printerr("[NIGHTLINE][TEST] City transition changed active sector count: %s" % str(city_window.keys()))
			quit(1)
			return
		for sector_value in city_window.values():
			if str((sector_value as Node).get("city_id")) != city_id:
				printerr("[NIGHTLINE][TEST] Mixed city profiles remained after transition to %s" % city_id)
				quit(1)
				return
	if not bool(streamer.call("set_city_profile", "LOC-MET")):
		printerr("[NIGHTLINE][TEST] Could not restore default city profile")
		quit(1)
		return
	await process_frame
	if str(streamer.call("get_active_city_id")) != "LOC-MET":
		printerr("[NIGHTLINE][TEST] Active city identity was not restored after transition cycle")
		quit(1)
		return
	Input.action_press("ui_up")
	await create_timer(0.5).timeout
	Input.action_release("ui_up")
	if car.position.z < 193.5:
		printerr("[NIGHTLINE][TEST] Player vehicle did not move under throttle input")
		quit(1)
		return
	var graphics := root.get_node_or_null("NightlineGraphics")
	if graphics == null:
		printerr("[NIGHTLINE][TEST] Graphics profile autoload is missing")
		quit(1)
		return
	if not graphics.call("get_available_profiles").has("ultra") or absf(float(graphics.call("get_active_scale")) - 0.92) > 0.01:
		printerr("[NIGHTLINE][TEST] Graphics profile discovery or active scale is invalid")
		quit(1)
		return
	if str(graphics.call("get_active_profile")) != "high":
		printerr("[NIGHTLINE][TEST] Default graphics profile is not high")
		quit(1)
		return
	if not bool(graphics.call("set_profile", "balanced")) or absf(root.scaling_3d_scale - 0.82) > 0.01:
		printerr("[NIGHTLINE][TEST] Balanced resolution profile was not applied")
		quit(1)
		return
	if not bool(graphics.call("set_profile", "high")) or absf(float(graphics.call("get_active_scale")) - 0.92) > 0.01:
		printerr("[NIGHTLINE][TEST] Could not restore high graphics profile and scale")
		quit(1)
		return

	var climate := scene.get_node_or_null("ClimateController")
	if climate == null or not climate.call("set_city_weather", "LOC-SIE", 0.0):
		printerr("[NIGHTLINE][TEST] Climate controller failed to switch to Sierra Norte")
		quit(1)
		return
	var weather_state: Dictionary = climate.call("get_weather_state")
	print("[NIGHTLINE][TEST] climate state after switch: %s grip=%.2f" % [str(weather_state), float(climate.call("get_surface_grip"))])
	if str(weather_state.get("kind", "")) != "mountain_fog" or float(climate.call("get_surface_grip")) >= 1.0:
		printerr("[NIGHTLINE][TEST] Sierra Norte weather/grip profile failed")
		quit(1)
		return
	var world_director := scene.get_node_or_null("WorldDirector")
	if world_director == null or world_director.call("get_city_route", "LOC-MET", "LOC-VAL").is_empty():
		printerr("[NIGHTLINE][TEST] World director cannot resolve regional route")
		quit(1)
		return
	var director_corridors: Array = world_director.call("get_corridor_route", "LOC-MET", "LOC-VAL")
	if director_corridors.size() != 2 or str(director_corridors[0].get("from", "")) != "LOC-MET" or str(director_corridors[-1].get("to", "")) != "LOC-VAL":
		printerr("[NIGHTLINE][TEST] World director did not expose a continuous corridor-level route")
		quit(1)
		return
	if not bool(world_director.call("travel_to_city", "LOC-SIE")) or str(streamer.call("get_active_city_id")) != "LOC-SIE" or str(world_director.call("get_active_city_id")) != "LOC-SIE":
		printerr("[NIGHTLINE][TEST] World director failed to coordinate a city profile transition")
		quit(1)
		return
	if not bool(world_director.call("travel_to_city", "LOC-MET")) or str(streamer.call("get_active_city_id")) != "LOC-MET":
		printerr("[NIGHTLINE][TEST] World director failed to restore the starting city profile")
		quit(1)
		return
	var corridor := NightlinePhysicalCorridor.new()
	corridor.corridor_id = "QA-RTE"
	corridor.points = PackedVector3Array([Vector3.ZERO, Vector3(0,0,20), Vector3(8,0,38)])
	scene.add_child(corridor)
	await process_frame
	var corridor_stats: Dictionary = corridor.call("get_build_stats")
	var collision_node := corridor.get_node_or_null("RoadCollision/RoadTrimeshCollision") as CollisionShape3D
	if corridor_stats.is_empty() or int(corridor_stats.get("mesh_count", 0)) < 7 or not bool(corridor_stats.get("collision_created", false)) or collision_node == null or collision_node.shape == null:
		printerr("[NIGHTLINE][TEST] Curved ribbon road, centerline, guardrails or trimesh collision was not created")
		quit(1)
		return
	if corridor.get_node_or_null("RoadCenter_Dashed") == null or corridor.get_node_or_null("Guardrail_L") == null or corridor.get_node_or_null("Guardrail_R") == null or corridor.get_node_or_null("GuardrailPosts_L") == null or corridor.get_node_or_null("GuardrailPosts_R") == null:
		printerr("[NIGHTLINE][TEST] Road safety geometry is missing dashed centerline, rail faces or support posts")
		quit(1)
		return
	var no_safety_road := NightlinePhysicalCorridor.new()
	no_safety_road.corridor_id = "QA-ROAD-OPTIONS"
	no_safety_road.centerline_enabled = false
	no_safety_road.guardrails_enabled = false
	no_safety_road.build_collision = false
	no_safety_road.points = PackedVector3Array([Vector3.ZERO, Vector3(0,0,16)])
	scene.add_child(no_safety_road)
	await process_frame
	if no_safety_road.get_node_or_null("RoadCenter_Dashed") != null or no_safety_road.get_node_or_null("Guardrail_L") != null or bool(no_safety_road.call("get_build_stats").get("collision_created", true)):
		printerr("[NIGHTLINE][TEST] Optional road safety/collision features could not be disabled")
		quit(1)
		return
	var curved := NightlinePhysicalCorridor.new()
	curved.corridor_id = "QA-CURVE"
	var curve := Curve3D.new()
	curve.add_point(Vector3.ZERO)
	curve.add_point(Vector3(0, 0, 12), Vector3.ZERO, Vector3(3, 0, 0))
	curve.add_point(Vector3(9, 0, 24))
	scene.add_child(curved)
	if not bool(curved.call("build_from_curve", curve)):
		printerr("[NIGHTLINE][TEST] Curve3D road generation failed")
		quit(1)
		return
	if float(curved.call("get_build_stats").get("road_length_local", 0.0)) <= 20.0:
		printerr("[NIGHTLINE][TEST] Curved corridor length was not measured correctly")
		quit(1)
		return
	var banked := NightlinePhysicalCorridor.new()
	banked.corridor_id = "QA-BANKED"
	banked.banking_per_meter = 0.08
	banked.chevrons_enabled = true
	banked.chevron_spacing = 8.0
	var bank_curve := Curve3D.new()
	bank_curve.add_point(Vector3.ZERO)
	bank_curve.add_point(Vector3(0, 0, 14), Vector3.ZERO, Vector3(5, 0, 0))
	bank_curve.add_point(Vector3(12, 0, 26))
	scene.add_child(banked)
	if not bool(banked.call("build_from_curve", bank_curve)):
		printerr("[NIGHTLINE][TEST] Banked corridor generation failed")
		quit(1)
		return
	var bank_stats: Dictionary = banked.call("get_build_stats")
	if banked.get_node_or_null("RoadChevrons_CurveWarning") == null or float(bank_stats.get("max_abs_curvature", 0.0)) <= 0.001 or absf(float(bank_stats.get("banking_per_meter", 0.0)) - 0.08) > 0.001:
		printerr("[NIGHTLINE][TEST] Banking/chevron road features are missing: %s" % str(bank_stats))
		quit(1)
		return
	var flat := NightlinePhysicalCorridor.new()
	flat.corridor_id = "QA-FLAT"
	flat.banking_per_meter = 0.0
	flat.chevrons_enabled = false
	flat.points = PackedVector3Array([Vector3.ZERO, Vector3(0, 0, 18)])
	scene.add_child(flat)
	await process_frame
	if flat.get_node_or_null("RoadChevrons_CurveWarning") != null or float(flat.call("get_build_stats").get("max_abs_curvature", 1.0)) > 0.001:
		printerr("[NIGHTLINE][TEST] Flat straight corridor should have no chevrons/curvature")
		quit(1)
		return
	# R38: streamed city sectors must carry the integrated physical road (local profile).
	var road_sector := _make_test_sector(77)
	scene.add_child(road_sector)
	await process_frame
	var physical_road := road_sector.get_node_or_null("PhysicalRoad_SECTOR-LOC-MET-77")
	var road_sector_stats: Dictionary = road_sector.call("get_visual_stats")
	if physical_road == null or physical_road.get_node_or_null("RoadSurface") == null or physical_road.get_node_or_null("RoadCenter_Dashed") == null or physical_road.get_node_or_null("RoadCollision/RoadTrimeshCollision") == null:
		printerr("[NIGHTLINE][TEST] Streamed sector is missing its integrated physical road nodes")
		quit(1)
		return
	if int(road_sector_stats.get("road_meshes", 0)) < 5 or absf(float(road_sector_stats.get("road_length_local", 0.0)) - 64.0) > 2.0 or not bool(road_sector_stats.get("road_collision", false)):
		printerr("[NIGHTLINE][TEST] Integrated sector road stats are invalid: %s" % str(road_sector_stats))
		quit(1)
		return
	var terrain_node := road_sector.get_node_or_null("Terrain")
	var terrain_shape := road_sector.get_node_or_null("Terrain/TerrainCollision/TerrainShape") as CollisionShape3D
	if terrain_node == null or terrain_shape == null or terrain_shape.shape == null or float(road_sector_stats.get("terrain_height_range", 0.0)) <= 0.5 or not bool(road_sector_stats.get("terrain_collision", false)):
		printerr("[NIGHTLINE][TEST] Streamed terrain relief/collision is missing: %s" % str(road_sector_stats))
		quit(1)
		return
	var road_height_start := float(terrain_node.call("get_height_at", 0.0, 0.0))
	var road_height_end := float(terrain_node.call("get_height_at", 0.0, 64.0))
	if absf(road_height_start - road_height_end) < 0.001 and str(road_sector_stats.get("city_id", "")) == "LOC-SIE":
		printerr("[NIGHTLINE][TEST] Mountain relief profile is unexpectedly flat")
		quit(1)
		return
	var streamer_road_stats: Dictionary = streamer.call("get_sector_road_stats")
	if int(streamer_road_stats.get("sectors_with_road", 0)) < 1 or int(streamer_road_stats.get("road_collisions", 0)) < 1 or float(streamer_road_stats.get("road_length_local", 0.0)) <= 0.0:
		printerr("[NIGHTLINE][TEST] Streamer road aggregate is incomplete: %s" % str(streamer_road_stats))
		quit(1)
		return
	var seam_stats: Dictionary = streamer.call("get_road_continuity_stats")
	if int(seam_stats.get("sectors_checked", 0)) != 6 or int(seam_stats.get("adjacent_pairs", 0)) != 5 or int(seam_stats.get("misaligned_pairs", 0)) != 0 or int(seam_stats.get("road_width_mismatches", 0)) != 0 or int(seam_stats.get("elevation_mismatches", 0)) != 0 or int(seam_stats.get("terrain_edge_samples", 0)) != 45 or int(seam_stats.get("terrain_edge_mismatches", 0)) != 0 or float(seam_stats.get("max_gap_m", 1.0)) > 0.01 or float(seam_stats.get("max_elevation_gap_m", 1.0)) > 0.01 or float(seam_stats.get("max_terrain_edge_gap_m", 1.0)) > 0.01:
		printerr("[NIGHTLINE][TEST] Streamed road seams are not continuous: %s" % str(seam_stats))
		quit(1)
		return
	road_sector.queue_free()
	# R44: audit the facade-detail inventory for all six canonical city identities.
	for city_case in [
		{"id":"LOC-MET","node":"Facade_Horizontal_Bands","metric":"facade_band_instances","landmark":"Neon_Pylon_Left"},
		{"id":"LOC-COS","node":"Coastal_Historic_Balconies","metric":"balcony_instances","rail_node":"Balcony_Rails","landmark":"Harbor_Lighthouse"},
		{"id":"LOC-IND","node":"Industrial_Facade_Pipes","metric":"industrial_pipe_instances","landmark":"Process_Tank"},
		{"id":"LOC-SIE","node":"Facade_Horizontal_Bands","metric":"facade_band_instances","landmark":"Granite_Outcrop_A"},
		{"id":"LOC-VAL","node":"Facade_Horizontal_Bands","metric":"facade_band_instances","landmark":"Sand_Dune_A"},
		{"id":"LOC-ANT","node":"Coastal_Historic_Balconies","metric":"balcony_instances","rail_node":"Balcony_Rails","landmark":"Stone_Arch_Left"}
	]:
		var identity_sector := _make_test_sector(80)
		identity_sector.set("city_id", str(city_case.get("id", "")))
		scene.add_child(identity_sector)
		await process_frame
		var detail_node := identity_sector.get_node_or_null(str(city_case.get("node", ""))) as MultiMeshInstance3D
		var identity_stats: Dictionary = identity_sector.call("get_visual_stats")
		var detail_count := int(identity_stats.get(str(city_case.get("metric", "")), 0))
		var city_profile: Dictionary = CityIdentity.get_profile(str(city_case.get("id", "")))
		var height_max := float(identity_stats.get("building_height_max", 0.0))
		if detail_node == null or detail_node.multimesh == null or detail_node.multimesh.instance_count < 1 or detail_count != detail_node.multimesh.instance_count:
			printerr("[NIGHTLINE][TEST] City-specific facade inventory mismatch for %s: node=%s stats=%s" % [str(city_case.get("id", "")), str(city_case.get("node", "")), str(identity_stats)])
			quit(1)
			return
		if str(city_case.get("rail_node", "")) != "":
			var rail_node := identity_sector.get_node_or_null(str(city_case.get("rail_node", ""))) as MultiMeshInstance3D
			var rail_count := int(identity_stats.get("balcony_rail_instances", 0))
			if rail_node == null or rail_node.multimesh == null or rail_count != detail_count or rail_node.multimesh.instance_count != detail_count:
				printerr("[NIGHTLINE][TEST] Balcony slab/rail inventory mismatch for %s: %s" % [str(city_case.get("id", "")), str(identity_stats)])
				quit(1)
				return
		if height_max < float(city_profile.get("height_min", 0.0)) or height_max > float(city_profile.get("height_max", 999.0)):
			printerr("[NIGHTLINE][TEST] Building height escaped the canonical city profile for %s: %.2f" % [str(city_case.get("id", "")), height_max])
			quit(1)
			return
		var city_terrain := identity_sector.get_node_or_null("Terrain")
		var city_terrain_shape := identity_sector.get_node_or_null("Terrain/TerrainCollision/TerrainShape") as CollisionShape3D
		var terrain_range := float(identity_stats.get("terrain_height_range", 0.0))
		if city_terrain == null or city_terrain_shape == null or city_terrain_shape.shape == null or not bool(identity_stats.get("terrain_collision", false)) or terrain_range <= 0.5:
			printerr("[NIGHTLINE][TEST] Terrain relief/collision missing for %s: %s" % [str(city_case.get("id", "")), str(identity_stats)])
			quit(1)
			return
		if str(city_case.get("id", "")) == "LOC-SIE" and terrain_range < 2.0:
			printerr("[NIGHTLINE][TEST] Sierra Norte relief is too flat: %.2f" % terrain_range)
			quit(1)
			return
		var landmark_root := identity_sector.get_node_or_null("CityIdentityLandmark")
		if landmark_root == null or landmark_root.get_node_or_null(str(city_case.get("landmark", ""))) == null:
			printerr("[NIGHTLINE][TEST] City-specific landmark missing for %s: %s" % [str(city_case.get("id", "")), str(city_case.get("landmark", ""))])
			quit(1)
			return
		if str(identity_stats.get("city_id", "")) != str(city_case.get("id", "")):
			printerr("[NIGHTLINE][TEST] Facade inventory reported the wrong city identity")
			quit(1)
			return
		identity_sector.queue_free()
		await process_frame
	print("[NIGHTLINE][TEST] City streaming, regional routes, climate, weather grip, dashed road markings, guardrails, curved city and regional road collision, bridge/tunnel structure integration, blended biome transition profiles, streamed road, full-width terrain-edge seam continuity and six-city facade, balcony-rail, height-profile, terrain-relief/collision and landmark inventory passed")
	quit(0)

func _make_test_sector(index: int) -> Node3D:
	var sector := Node3D.new()
	sector.set_script(load("res://scripts/world/city_sector.gd"))
	sector.set("sector_index", index)
	sector.set("sector_length", 64.0)
	sector.set("world_seed", 9137)
	return sector

func _find_building_multimesh(sector: Node) -> MultiMeshInstance3D:
	for child in sector.get_children():
		if child is MultiMeshInstance3D and child.name == "Building_Massings":
			return child as MultiMeshInstance3D
	return null

func _test_world_route_graph() -> bool:
	var graph := NightlineWorldRouteGraph.load_graph()
	if graph.is_empty():
		printerr("[NIGHTLINE][TEST] Regional route graph could not be loaded")
		return false
	var errors := NightlineWorldRouteGraph.validate_graph(graph)
	if not errors.is_empty():
		printerr("[NIGHTLINE][TEST] Regional route graph is invalid: %s" % str(errors))
		return false
	var cities: Array = graph.get("cities", [])
	var corridors: Array = graph.get("corridors", [])
	if cities.size() != 6 or corridors.size() != 8:
		printerr("[NIGHTLINE][TEST] Expected six cities and eight regional corridors")
		return false
	for city in cities:
		var city_id := str(city.get("id", ""))
		var path := NightlineWorldRouteGraph.find_city_path(graph, city_id, "LOC-MET")
		if path.is_empty() or path[0] != city_id or path[path.size() - 1] != "LOC-MET":
			printerr("[NIGHTLINE][TEST] City is not connected bidirectionally to Metrópolis: %s" % city_id)
			return false
	var forward_corridors := NightlineWorldRouteGraph.find_corridor_path(graph, "LOC-MET", "LOC-VAL")
	var reverse_corridors := NightlineWorldRouteGraph.find_corridor_path(graph, "LOC-VAL", "LOC-MET")
	if forward_corridors.size() != 2 or reverse_corridors.size() != forward_corridors.size():
		printerr("[NIGHTLINE][TEST] Corridor-level path lookup did not return the expected two-edge regional route")
		return false
	for route_path in [forward_corridors, reverse_corridors]:
		var expected_city := str(route_path[0].get("from", ""))
		for edge in route_path:
			if str(edge.get("from", "")) != expected_city:
				printerr("[NIGHTLINE][TEST] Corridor route has a discontinuous sequence")
				return false
			var matched_route: Dictionary = {}
			for route_value in corridors:
				if str(route_value.get("id", "")) == str(edge.get("corridor_id", "")):
					matched_route = route_value
					break
			var route_forward := bool(edge.get("forward", false))
			var expected_from := str(matched_route.get("from", "")) if route_forward else str(matched_route.get("to", ""))
			var expected_to := str(matched_route.get("to", "")) if route_forward else str(matched_route.get("from", ""))
			if matched_route.is_empty() or not bool(matched_route.get("bidirectional", false)) or str(edge.get("from", "")) != expected_from or str(edge.get("to", "")) != expected_to:
				printerr("[NIGHTLINE][TEST] Corridor direction does not match its bidirectional graph definition")
				return false
			expected_city = str(edge.get("to", ""))
		if expected_city != str(route_path[-1].get("to", "")):
			printerr("[NIGHTLINE][TEST] Corridor route has an invalid destination")
			return false
	if str(forward_corridors[0].get("from", "")) != "LOC-MET" or str(forward_corridors[-1].get("to", "")) != "LOC-VAL" or str(reverse_corridors[0].get("from", "")) != "LOC-VAL" or str(reverse_corridors[-1].get("to", "")) != "LOC-MET":
		printerr("[NIGHTLINE][TEST] Forward/reverse corridor paths have incorrect endpoints")
		return false
	var current_city := "LOC-MET"
	for edge in forward_corridors:
		if str(edge.get("from", "")) != current_city or str(edge.get("corridor_id", "")).is_empty() or str(edge.get("primary_route", "")).is_empty():
			printerr("[NIGHTLINE][TEST] Corridor path contains a broken endpoint or missing route metadata")
			return false
		current_city = str(edge.get("to", ""))
	if current_city != "LOC-VAL":
		printerr("[NIGHTLINE][TEST] Corridor path does not terminate in Valle del Desierto")
		return false
	var design: Dictionary = graph.get("world_design_constraints", {})
	var scale: Dictionary = design.get("world_area_target_km2", {})
	if int(scale.get("minimum", 0)) != 120 or int(scale.get("maximum", 0)) != 180 or str(scale.get("status", "")) != "approved_design_target":
		printerr("[NIGHTLINE][TEST] Approved 120–180 km² design target is missing from world graph metadata")
		return false
	if str(graph.get("global_coordinates", "")) != "game/data/world/world_geography_layout.json":
		printerr("[NIGHTLINE][TEST] Approved global geography layout reference is missing or invalid")
		return false
	var design_file := FileAccess.open("res://data/world/corridor_design_targets.json", FileAccess.READ)
	if design_file == null:
		printerr("[NIGHTLINE][TEST] Provisional corridor design targets are missing")
		return false
	var design_value: Variant = JSON.parse_string(design_file.get_as_text())
	design_file.close()
	if not design_value is Dictionary:
		printerr("[NIGHTLINE][TEST] Corridor design target data is not a JSON object")
		return false
	var design_data: Dictionary = design_value
	var design_routes: Array = design_data.get("corridors", [])
	var speed_range: Dictionary = design_data.get("assumed_average_speed_kmh", {})
	var speed_min := float(speed_range.get("minimum", 0.0))
	var speed_max := float(speed_range.get("maximum", 0.0))
	if design_routes.size() != 8 or speed_min <= 0.0 or speed_max <= speed_min:
		printerr("[NIGHTLINE][TEST] Eight provisional corridor targets or their speed assumptions are missing/invalid")
		return false
	for design_route_value in design_routes:
		if not design_route_value is Dictionary:
			printerr("[NIGHTLINE][TEST] Corridor design target entry is invalid")
			return false
		var design_route: Dictionary = design_route_value
		var design_id := str(design_route.get("id", ""))
		var graph_match := false
		for graph_route_value in corridors:
			if str(graph_route_value.get("id", "")) == design_id and str(graph_route_value.get("from", "")) == str(design_route.get("from", "")) and str(graph_route_value.get("to", "")) == str(design_route.get("to", "")) and str(graph_route_value.get("primary_route", "")) == str(design_route.get("primary_route", "")) and str(graph_route_value.get("alternate_route", "")) == str(design_route.get("alternate_route", "")):
				graph_match = true
				break
		var time_min := float(design_route.get("time_min_seconds", 0))
		var time_max := float(design_route.get("time_max_seconds", 0))
		var expected_min_km := time_min * speed_min / 3600.0
		var expected_max_km := time_max * speed_max / 3600.0
		var actual_min_km := float(design_route.get("length_min_km", 0.0))
		var actual_max_km := float(design_route.get("length_max_km", 0.0))
		var structure_type := str(design_route.get("structure_type", ""))
		var transition_start := float(design_route.get("transition_start_fraction", -1.0))
		var transition_end := float(design_route.get("transition_end_fraction", -1.0))
		var valid_structure := ["none", "bridge", "tunnel"].has(structure_type)
		var secondary_structure := str(design_route.get("secondary_structure_type", ""))
		var secondary_start := float(design_route.get("secondary_structure_start_fraction", 0.0))
		var secondary_end := float(design_route.get("secondary_structure_end_fraction", 0.0))
		var valid_secondary_structure := secondary_structure.is_empty() or (["bridge", "tunnel"].has(secondary_structure) and str(design_route.get("secondary_structure_status", "")) == "authored_spatial_subpath" and secondary_start >= transition_end and secondary_end <= 1.0 and secondary_end > secondary_start)
		var valid_transition := str(design_route.get("transition_profile", "")) == "smoothstep" and transition_start >= 0.0 and transition_end <= 1.0 and transition_end > transition_start and not str(design_route.get("from_biome", "")).is_empty() and not str(design_route.get("to_biome", "")).is_empty()
		if not graph_match or not valid_structure or not valid_secondary_structure or not valid_transition or actual_min_km <= 0.0 or actual_max_km <= actual_min_km or time_min <= 0.0 or time_max <= time_min or absf(actual_min_km - expected_min_km) > 0.02 or absf(actual_max_km - expected_max_km) > 0.02:
			printerr("[NIGHTLINE][TEST] Corridor target, biome transition, structure metadata or formula is invalid: %s" % design_id)
			return false
	print("[NIGHTLINE][TEST] Provisional corridor length/time targets passed for all eight graph edges")
	print("[NIGHTLINE][TEST] Regional route graph passed: 6 cities, 8 bidirectional corridors, connected topology and approved global geography reference")
	return true


func _test_world_geography_layout() -> bool:
	var geography_file := FileAccess.open("res://data/world/world_geography_layout.json", FileAccess.READ)
	var graph_file := FileAccess.open("res://data/world/world_route_graph.json", FileAccess.READ)
	if geography_file == null or graph_file == null:
		printerr("[NIGHTLINE][TEST] Global geography or route graph JSON is missing")
		return false
	var geography: Dictionary = JSON.parse_string(geography_file.get_as_text())
	var graph: Dictionary = JSON.parse_string(graph_file.get_as_text())
	geography_file.close()
	graph_file.close()
	var world_area: Dictionary = geography.get("world_area", {})
	var width := float(world_area.get("width_km", 0.0))
	var height := float(world_area.get("height_km", 0.0))
	var area := float(world_area.get("area_km2", 0.0))
	if width <= 0.0 or height <= 0.0 or absf(width * height - area) > 0.01 or area < 120.0 or area > 180.0:
		printerr("[NIGHTLINE][TEST] Global map dimensions are outside the approved 120–180 km2 target")
		return false
	var cities: Array = geography.get("cities", [])
	var graph_cities: Array = graph.get("cities", [])
	if cities.size() != 6 or graph_cities.size() != 6:
		printerr("[NIGHTLINE][TEST] Global map must contain exactly six city anchors")
		return false
	var city_by_id := {}
	var elevation_by_id := {}
	for city_value in cities:
		if not city_value is Dictionary:
			return false
		var city: Dictionary = city_value
		var city_id := str(city.get("id", ""))
		var x := float(city.get("x_km", -1.0))
		var y := float(city.get("y_km", -1.0))
		if city_id.is_empty() or city_by_id.has(city_id) or x < 0.0 or x > width or y < 0.0 or y > height:
			printerr("[NIGHTLINE][TEST] Global city anchor is invalid or duplicated: %s" % city_id)
			return false
		city_by_id[city_id] = Vector2(x, y)
		elevation_by_id[city_id] = float(city.get("elevation_m", 0.0))
	var metro_anchor: Vector2 = city_by_id.get("LOC-MET", Vector2.ZERO)
	var coast_anchor: Vector2 = city_by_id.get("LOC-COS", Vector2.ZERO)
	var industry_anchor: Vector2 = city_by_id.get("LOC-IND", Vector2.ZERO)
	var sierra_anchor: Vector2 = city_by_id.get("LOC-SIE", Vector2.ZERO)
	var desert_anchor: Vector2 = city_by_id.get("LOC-VAL", Vector2.ZERO)
	var ancient_anchor: Vector2 = city_by_id.get("LOC-ANT", Vector2.ZERO)
	if not (coast_anchor.x < metro_anchor.x and industry_anchor.x < metro_anchor.x and industry_anchor.y < metro_anchor.y and sierra_anchor.y > metro_anchor.y and desert_anchor.x > metro_anchor.x and ancient_anchor.x > metro_anchor.x and ancient_anchor.y < metro_anchor.y):
		printerr("[NIGHTLINE][TEST] Six-city global placement does not preserve the approved master atlas orientation")
		return false
	var terrain_regions: Array = geography.get("terrain_regions", [])
	if terrain_regions.size() != 6:
		printerr("[NIGHTLINE][TEST] Six regional relief envelopes are required")
		return false
	for region_value in terrain_regions:
		if not region_value is Dictionary:
			return false
		var region: Dictionary = region_value
		var bounds: Array = region.get("bounds_km", [])
		var elevation_range: Array = region.get("elevation_range_m", [])
		if bounds.size() != 4 or elevation_range.size() != 2 or not city_by_id.has(str(region.get("anchor_city", ""))):
			printerr("[NIGHTLINE][TEST] Regional relief envelope metadata is invalid: %s" % str(region.get("id", "")))
			return false
		if float(bounds[0]) < 0.0 or float(bounds[1]) < 0.0 or float(bounds[2]) > width or float(bounds[3]) > height or float(bounds[2]) <= float(bounds[0]) or float(bounds[3]) <= float(bounds[1]) or float(elevation_range[1]) <= float(elevation_range[0]):
			printerr("[NIGHTLINE][TEST] Regional relief envelope is outside world bounds or has invalid elevations: %s" % str(region.get("id", "")))
			return false
	var routes: Array = geography.get("corridors", [])
	var graph_routes: Array = graph.get("corridors", [])
	if routes.size() != 8 or graph_routes.size() != 8:
		printerr("[NIGHTLINE][TEST] Global map must contain eight corridor alignments")
		return false
	var route_ids := {}
	for route_value in routes:
		if not route_value is Dictionary:
			return false
		var route: Dictionary = route_value
		var route_id := str(route.get("id", ""))
		var from_id := str(route.get("from", ""))
		var to_id := str(route.get("to", ""))
		var path: Array = route.get("primary_path_km", [])
		if route_id.is_empty() or route_ids.has(route_id) or not city_by_id.has(from_id) or not city_by_id.has(to_id) or path.size() < 2:
			printerr("[NIGHTLINE][TEST] Global corridor endpoints/path are invalid: %s" % route_id)
			return false
		route_ids[route_id] = true
		var valid_path_points := true
		for point_value in path:
			if not point_value is Array or point_value.size() != 2:
				valid_path_points = false
				break
		if not valid_path_points:
			printerr("[NIGHTLINE][TEST] Global corridor has malformed coordinate points: %s" % route_id)
			return false
		var start_point := Vector2(float(path[0][0]), float(path[0][1]))
		var end_point := Vector2(float(path[path.size() - 1][0]), float(path[path.size() - 1][1]))
		if start_point.distance_to(city_by_id[from_id]) > 0.01 or end_point.distance_to(city_by_id[to_id]) > 0.01:
			printerr("[NIGHTLINE][TEST] Global corridor does not meet its city anchors: %s" % route_id)
			return false
		for point_value in path:
			if not point_value is Array or point_value.size() != 2:
				return false
			var point := Vector2(float(point_value[0]), float(point_value[1]))
			if point.x < 0.0 or point.x > width or point.y < 0.0 or point.y > height:
				printerr("[NIGHTLINE][TEST] Global corridor point lies outside the map envelope: %s" % route_id)
				return false
		var spatial_profiles = load("res://scripts/world/corridor_spatial_profiles.gd")
		var local_profile: Dictionary = spatial_profiles.get_profile(route_id)
		var local_points: PackedVector3Array = local_profile.get("points", PackedVector3Array())
		var registered_points: PackedVector3Array = spatial_profiles.get_world_registered_points(route_id)
		if local_points.size() < 2 or registered_points.size() != local_points.size():
			printerr("[NIGHTLINE][TEST] World registration did not return a complete corridor profile: %s" % route_id)
			return false
		var local_horizontal_length := 0.0
		for point_index in range(local_points.size() - 1):
			local_horizontal_length += Vector2(local_points[point_index + 1].x - local_points[point_index].x, local_points[point_index + 1].z - local_points[point_index].z).length() / 1000.0
		var map_path_length := 0.0
		for point_index in range(path.size() - 1):
			map_path_length += Vector2(float(path[point_index + 1][0]) - float(path[point_index][0]), float(path[point_index + 1][1]) - float(path[point_index][1])).length()
		if absf(local_horizontal_length - map_path_length) > 0.16:
			printerr("[NIGHTLINE][TEST] Global map alignment length diverges from its authored local profile: %s (%.3f vs %.3f km)" % [route_id, map_path_length, local_horizontal_length])
			return false
		var registered_start := Vector2(registered_points[0].x, registered_points[0].z) / 1000.0
		var registered_end := Vector2(registered_points[registered_points.size() - 1].x, registered_points[registered_points.size() - 1].z) / 1000.0
		if registered_start.distance_to(city_by_id[from_id]) > 0.01 or registered_end.distance_to(city_by_id[to_id]) > 0.01 or absf(registered_points[0].y - elevation_by_id[from_id]) > 0.01 or absf(registered_points[registered_points.size() - 1].y - elevation_by_id[to_id]) > 0.01:
			printerr("[NIGHTLINE][TEST] Registered 3D profile does not meet the shared city position/elevation anchors: %s" % route_id)
			return false
		var graph_match := false
		for graph_route_value in graph_routes:
			if str(graph_route_value.get("id", "")) == route_id and str(graph_route_value.get("from", "")) == from_id and str(graph_route_value.get("to", "")) == to_id:
				graph_match = true
				break
		if not graph_match:
			printerr("[NIGHTLINE][TEST] Global corridor does not match the master route graph: %s" % route_id)
			return false
		var alternate: Array = route.get("alternate_path_km", [])
		if alternate.size() < 2 or Vector2(float(alternate[0][0]), float(alternate[0][1])).distance_to(city_by_id[from_id]) > 0.01 or Vector2(float(alternate[alternate.size() - 1][0]), float(alternate[alternate.size() - 1][1])).distance_to(city_by_id[to_id]) > 0.01:
			printerr("[NIGHTLINE][TEST] Alternate route alignment is missing or does not meet its city anchors: %s" % route_id)
			return false
	var city_layout_file := FileAccess.open("res://data/world/city_district_layouts.json", FileAccess.READ)
	if city_layout_file == null:
		printerr("[NIGHTLINE][TEST] City district layout JSON is missing")
		return false
	var city_layout_value: Variant = JSON.parse_string(city_layout_file.get_as_text())
	city_layout_file.close()
	if not city_layout_value is Dictionary:
		return false
	var city_layouts: Array = city_layout_value.get("cities", [])
	if city_layouts.size() != 6:
		printerr("[NIGHTLINE][TEST] Six city district maps are required")
		return false
	var layout_ids := {}
	for layout_value in city_layouts:
		if not layout_value is Dictionary:
			return false
		var layout: Dictionary = layout_value
		var layout_id := str(layout.get("id", ""))
		var poi_values: Array = layout.get("points", [])
		var road_values: Array = layout.get("road_network", [])
		if not city_by_id.has(layout_id) or layout_ids.has(layout_id) or poi_values.is_empty() or road_values.size() < 3:
			printerr("[NIGHTLINE][TEST] City district map is missing, duplicated or lacks POIs/streets: %s" % layout_id)
			return false
		layout_ids[layout_id] = true
		for poi_value in poi_values:
			if not poi_value is Array or poi_value.size() != 3 or float(poi_value[1]) < 0.0 or float(poi_value[1]) > 100.0 or float(poi_value[2]) < 0.0 or float(poi_value[2]) > 100.0:
				printerr("[NIGHTLINE][TEST] City POI lies outside its normalized map canvas: %s" % layout_id)
				return false
		for road_value in road_values:
			if not road_value is Dictionary:
				return false
			var road: Dictionary = road_value
			var road_points: Array = road.get("points", [])
			if str(road.get("id", "")).is_empty() or road_points.size() < 2:
				printerr("[NIGHTLINE][TEST] City street has no stable ID or insufficient control points: %s" % layout_id)
				return false
			for road_point in road_points:
				if not road_point is Array or road_point.size() != 2 or float(road_point[0]) < 0.0 or float(road_point[0]) > 100.0 or float(road_point[1]) < 0.0 or float(road_point[1]) > 100.0:
					printerr("[NIGHTLINE][TEST] City street point lies outside its normalized canvas: %s" % layout_id)
					return false
	print("[NIGHTLINE][TEST] Global geography passed: 155.25 km2 envelope, six city anchors, eight main/alternate alignments and six POI maps")
	return true
