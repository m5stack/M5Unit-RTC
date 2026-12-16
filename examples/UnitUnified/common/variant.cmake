# Map the Kconfig "Target RTC" choice (common/Kconfig.variant) to the source-level macro that
# both the Arduino and ESP-IDF builds use. Include this from an example's main/CMakeLists.txt
# *after* idf_component_register() (it needs ${COMPONENT_LIB}). Only the examples that have a
# variant (UnitRTC/NTPSync / AlarmNotify / PeriodicTimer) include this file.
set(M5UNIT_VARIANT "")
if(CONFIG_EXAMPLE_USING_UNIT_RTC)
    set(M5UNIT_VARIANT USING_UNIT_RTC)
elseif(CONFIG_EXAMPLE_BUILTIN_TAB5_RX8130)
    set(M5UNIT_VARIANT BUILTIN_TAB5_RX8130)
elseif(CONFIG_EXAMPLE_BUILTIN_TOUGHC5_RX8130)
    set(M5UNIT_VARIANT BUILTIN_TOUGHC5_RX8130)
elseif(CONFIG_EXAMPLE_BUILTIN_COREP4X_RX8130)
    set(M5UNIT_VARIANT BUILTIN_COREP4X_RX8130)
elseif(CONFIG_EXAMPLE_BUILTIN_UNIT_PCF8563)
    set(M5UNIT_VARIANT BUILTIN_UNIT_PCF8563)
endif()
if(M5UNIT_VARIANT)
    target_compile_definitions(${COMPONENT_LIB} PRIVATE ${M5UNIT_VARIANT})
endif()
