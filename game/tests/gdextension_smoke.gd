extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
    var bridge := NightlineNativeBridge.new()
    var abi_version := bridge.get_interop_abi_version()
    if abi_version != 1:
        printerr("[NIGHTLINE][GDEXTENSION] Unexpected C ABI version: %d" % abi_version)
        quit(1)
        return
    print("[NIGHTLINE][GDEXTENSION] Native bridge loaded; C ABI version=%d" % abi_version)
    quit(0)
