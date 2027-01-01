cmake_minimum_required(VERSION 3.20)
project(NightlinePortableCore LANGUAGES C CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
enable_testing()
add_subdirectory(save)
add_subdirectory(traffic)
add_subdirectory(police)
add_subdirectory(interop)

# The portable core is linked into a future shared GDExtension (.so/.dll).
# Keep every static core library position-independent for Android/Linux linking.
set_target_properties(
  nightline_save
  nightline_traffic
  nightline_police
  nightline_interop
  PROPERTIES POSITION_INDEPENDENT_CODE ON
)
