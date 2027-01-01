extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
    var bridges: Array[NightlineNativeBridge] = []
    for instance_index in range(64):
        var bridge := NightlineNativeBridge.new()
        var abi_version := bridge.get_interop_abi_version()
        if abi_version != 1:
            printerr("[NIGHTLINE][GDEXTENSION] Unexpected C ABI version at instance %d: %d" % [instance_index, abi_version])
            quit(1)
            return
        bridges.append(bridge)

    if bridges.size() != 64:
        printerr("[NIGHTLINE][GDEXTENSION] Native bridge lifecycle allocation count is invalid")
        quit(1)
        return

    bridges.clear()
    print("[NIGHTLINE][GDEXTENSION] Native bridge lifecycle passed: 64 instances created/released; C ABI version=1")
    quit(0)
