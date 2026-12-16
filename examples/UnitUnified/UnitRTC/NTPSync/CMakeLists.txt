# ESP-IDF project for the UnitRTC NTPSync example (M5Unit-RTC).
# Build: idf.py set-target <esp32|esp32s3|...> && idf.py build
cmake_minimum_required(VERSION 3.16.0)
# Shared ESP-IDF defaults for all UnitUnified examples (CPU / tick / stack / core / flash / PSRAM), then this
# example's own (Wi-Fi / SNTP). For each file, ESP-IDF also applies <file>.<target> when it exists (e.g. the Tab5
# Wi-Fi settings in sdkconfig.defaults.esp32p4).
set(SDKCONFIG_DEFAULTS
    "${CMAKE_CURRENT_LIST_DIR}/../../common/sdkconfig.defaults;${CMAKE_CURRENT_LIST_DIR}/sdkconfig.defaults")
# CoreP4X (ESP32-P4 rev v3): -DM5_BOARD=corep4x adds the rev v3 setting last (see common/sdkconfig.corep4x)
if(M5_BOARD STREQUAL "corep4x")
    list(APPEND SDKCONFIG_DEFAULTS "${CMAKE_CURRENT_LIST_DIR}/../../common/sdkconfig.corep4x")
endif()
include($ENV{IDF_PATH}/tools/cmake/project.cmake)
# M5 log level (E=1 / W=2 / I=3 / D=4 / V=5) for all components.
# M5_LOG_LEVEL drives M5Utility lib logs (incl. the unit internals); CORE_DEBUG_LEVEL is the
# fallback and also covers M5GFX/M5Unified. NOTE: if NDEBUG is defined (assertions disabled),
# M5Utility logs are forced OFF regardless of these.
idf_build_set_property(COMPILE_OPTIONS "-DM5_LOG_LEVEL=3" "-DCORE_DEBUG_LEVEL=3" APPEND)
project(unitrtc-ntpsync)
