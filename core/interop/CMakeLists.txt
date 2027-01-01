add_library(nightline_interop src/NightlineInterop.cpp)
target_include_directories(nightline_interop PUBLIC include)
target_link_libraries(nightline_interop PRIVATE nightline_police nightline_traffic)
if(MSVC)
  target_compile_options(nightline_interop PRIVATE /W4)
else()
  target_compile_options(nightline_interop PRIVATE -Wall -Wextra -Wpedantic -Werror)
endif()
add_executable(NightlineInteropTests tests/NightlineInteropTests.cpp)
target_link_libraries(NightlineInteropTests PRIVATE nightline_interop)
add_test(NAME NightlineInteropTests COMMAND NightlineInteropTests)

add_library(NightlineCAbiHeaderSmoke OBJECT tests/CAbiHeaderSmoke.c)
target_include_directories(NightlineCAbiHeaderSmoke PRIVATE include)
set_target_properties(NightlineCAbiHeaderSmoke PROPERTIES C_STANDARD 11 C_STANDARD_REQUIRED ON)

# Verifies that the portable static core can be linked into a shared object,
# as required by the future GDExtension. This is not a Godot plugin build.
add_library(NightlineExtensionLinkSmoke SHARED tests/SharedLinkSmoke.cpp)
target_link_libraries(NightlineExtensionLinkSmoke PRIVATE nightline_interop)
