#pragma once

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>

namespace godot {

class NightlineNativeBridge : public RefCounted {
    GDCLASS(NightlineNativeBridge, RefCounted)

protected:
    static void _bind_methods();

public:
    int64_t get_interop_abi_version() const;
};

} // namespace godot
