# cmaf_recorder — records H.264 into CMAF (fragmented MP4) with HLS playlists
# and DASH manifests, and uploads it over HTTP/2 + TLS.
#
# It takes encoded frames from any source: no camera, no streaming stack and no
# Matter inside. Matter's Push AV is one user of it (examples/matter_push_av).
#
# This one file is two builds:
#
#   ESP-IDF   this folder is a component named after the folder (cmaf_recorder).
#             Add it to a project with EXTRA_COMPONENT_DIRS or a path / git
#             entry in the project's idf_component.yml.
#
#   desktop   the same sources as a static library, with the unit tests and the
#             tools (apps/):
#               cmake -B build && cmake --build build -j && ./build/tests
#
# The file lists are in cmake/sources.cmake.
cmake_minimum_required(VERSION 3.16)
include(${CMAKE_CURRENT_LIST_DIR}/cmake/sources.cmake)

# ---------------------------------------------------------------- ESP-IDF ----
if(ESP_PLATFORM)
  idf_component_register(
    SRCS
      ${CMAF_RECORDER_SOURCES}
    INCLUDE_DIRS
      src
    # PUBLIC: the TLS headers (tls/session.h) name Mbed TLS types.
    REQUIRES
      mbedtls
    PRIV_REQUIRES
      esp_timer       # platform::now_ms()
      esp_hw_support  # platform::fill_random() -> esp_fill_random()
      lwip            # BSD sockets
      esp_netif       # platform::local_ipv4_addresses()
      pthread         # platform::start_thread() -> esp_pthread_set_cfg()
  )
  return()
endif()

# ---------------------------------------------------------------- desktop ----
# Two ways in:
#
#   top level      cmake -B build here: the library, the tests, the tools and
#                  the Matter example.
#   sub-project    a parent project does add_subdirectory(<this folder>) and
#                  links cmaf_recorder::cmaf_recorder. Only the library is
#                  defined then: no tests, tools or example targets whose names
#                  could clash with the parent's, and the parent's compiler
#                  flags, C++ standard and Mbed TLS are used.
#
# PROJECT_IS_TOP_LEVEL needs CMake 3.21; computed here so 3.16 still works.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  set(CMAF_TOP_LEVEL ON)
else()
  set(CMAF_TOP_LEVEL OFF)
endif()

if(CMAF_TOP_LEVEL)
  project(cmaf_recorder C CXX)   # C: Mbed TLS, and apps/pushav.c

  set(CMAKE_CXX_STANDARD 17)
  set(CMAKE_CXX_STANDARD_REQUIRED ON)
  set(CMAKE_EXPORT_COMPILE_COMMANDS ON)   # helps the IDE jump around the code

  if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Debug)
  endif()
endif()

# Mbed TLS, the one library. Included before our own compiler flags, so they
# do not apply to its C code. Sets CMAF_MBEDTLS_LIBS. A parent that already
# has Mbed TLS keeps its own build (and its configuration) of it.
include(${CMAKE_CURRENT_LIST_DIR}/cmake/mbedtls.cmake)

if(CMAF_TOP_LEVEL)
  add_compile_options(-Wall -Wextra -Wpedantic)
  # Built exactly like ESP-IDF builds by default, so anything that would break
  # on the chip breaks here first.
  add_compile_options(-fno-exceptions -fno-rtti)
endif()

# The library.
add_library(cmaf_recorder STATIC ${CMAF_RECORDER_SOURCES})
add_library(cmaf_recorder::cmaf_recorder ALIAS cmaf_recorder)
target_include_directories(cmaf_recorder PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_compile_features(cmaf_recorder PUBLIC cxx_std_17)
target_link_libraries(cmaf_recorder PUBLIC ${CMAF_MBEDTLS_LIBS})
find_package(Threads REQUIRED)   # platform::start_thread(): -pthread on Linux
target_link_libraries(cmaf_recorder PUBLIC Threads::Threads)

if(NOT CMAF_TOP_LEVEL)
  return()
endif()

# Matter's Push AV as an example on top of the library.
add_library(cmaf_matter STATIC ${CMAF_MATTER_SOURCES})
target_link_libraries(cmaf_matter PUBLIC cmaf_recorder)
add_executable(matter_push_av examples/matter_push_av/main.cpp)
target_link_libraries(matter_push_av cmaf_matter)

# Test pictures for tests and tools (a small H.264 encoder; not in the library).
add_library(cmaf_test_support STATIC ${CMAF_RECORDER_TEST_SUPPORT_SOURCES})
target_link_libraries(cmaf_test_support PUBLIC cmaf_recorder)

# Unit tests: ./build/tests
add_executable(tests
  tests/test_main.cpp
  tests/test_data_files.cpp
  ${CMAF_RECORDER_TEST_SOURCES}
)
target_link_libraries(tests cmaf_matter cmaf_test_support)
target_compile_definitions(tests PRIVATE CMR_TEST_DATA="${CMAKE_CURRENT_SOURCE_DIR}/tests/data")

# Tools, one source file each (apps/<name>.cpp).
foreach(tool
    mp4_dump mp4_extract mp4_split cmaf_check     # read MP4 / CMAF
    hls_dump dash_dump                            # read playlists and manifests
    mp4_init mp4_mux mp4_segment                  # write
    cmaf_ingest                                   # what to upload, in which order
    h2_server h2_client h2_upload h2_receiver     # HTTP/2
    tls_device                                    # a device's key and certificates
    upload_check)                                 # the uploader against a receiver
  add_executable(${tool} apps/${tool}.cpp)
  target_link_libraries(${tool} cmaf_test_support)   # brings cmaf_recorder
endforeach()

# pushav: plain C over the recorder's C interface, with Matter's rules for
# --matter. No Matter SDK inside (apps/link_check.sh checks its symbols).
add_executable(pushav apps/pushav.c)
target_link_libraries(pushav cmaf_matter)
set_target_properties(pushav PROPERTIES LINKER_LANGUAGE CXX C_STANDARD 11)
