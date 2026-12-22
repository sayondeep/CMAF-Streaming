# The recorder's unit tests (tests/), run ON an ESP32-P4.
#
# Same test files and framework as the desktop build. What this catches that a
# desktop cannot: another compiler and C library (newlib), 32-bit RISC-V
# (size_t is 32 bits), lwIP sockets, smaller stacks, ESP-IDF's Mbed TLS build.
#
#   . <esp-idf>/export.sh             # v6.0 or later
#   cd test_apps/unit_tests
#   idf.py set-target esp32p4
#   idf.py -p <port> -b 2000000 flash monitor     -> "UNIT TESTS DONE: 0 failed"
#
# No network is needed: the HTTP/2 and upload tests talk over 127.0.0.1.

cmake_minimum_required(VERSION 3.16)

# The component under test is this repository's top folder. A folder in
# EXTRA_COMPONENT_DIRS that has a CMakeLists.txt is one component, named
# after the folder (cmaf_recorder).
get_filename_component(CMAF_ROOT ${CMAKE_CURRENT_LIST_DIR}/../.. ABSOLUTE)
set(EXTRA_COMPONENT_DIRS ${CMAF_ROOT})

# Build only what main needs: no Wi-Fi, no Bluetooth.
set(COMPONENTS main)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(cmaf_recorder_unit_tests)
