#include "nightline/interop/NightlineInterop.h"

// Desktop shared-library link smoke test for the static portable core.
// This is not a GDExtension and does not register Godot classes.
extern "C" uint32_t nightline_extension_link_smoke_abi_version() noexcept {
    return nl_interop_abi_version();
}
