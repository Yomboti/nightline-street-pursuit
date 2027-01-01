#include "nightline_native_bridge.h"

#include <nightline/interop/NightlineInterop.h>

namespace godot {

void NightlineNativeBridge::_bind_methods() {
    ClassDB::bind_method(
        D_METHOD("get_interop_abi_version"),
        &NightlineNativeBridge::get_interop_abi_version
    );
}

int64_t NightlineNativeBridge::get_interop_abi_version() const {
    return static_cast<int64_t>(nl_interop_abi_version());
}

} // namespace godot
