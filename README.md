# M5Unit-RTC

## Overview

Library for Unit RTC and the built-in RTCs (RX8130CE / BM8563) of M5Stack controllers using [M5UnitUnified](https://github.com/m5stack/M5UnitUnified).  
M5UnitUnified is a library for unified handling of various M5 units products.

### SKU:U126 (Unit RTC)

Unit RTC is a programmable real-time clock module that integrates the HYM8563 low-power CMOS real-time clock/calendar chip.
It uses the I2C communication interface (address 0x51). This library also supports the compatible BM8563 / PCF8563 (UnitPCF8563).

### Built-in RTC

Several M5Stack controllers have a built-in RTC on the internal I2C bus (`M5.In_I2C`).

|Board|Chip|Class|Charging (`config_t::charge`)|Interrupt output|
|---|---|---|---|---|
|Tab5|RX8130CE (0x32)|`Tab5BuiltinRTC`|true (supercapacitor)|Do not use (drives the power controller)|
|ToughC5|RX8130CE (0x32)|`ToughC5BuiltinRTC`|**false** (CR2032 primary cell, refused)|Polling only (relayed and latched by the M5PM1)|
|CoreP4X|RX8130CE (0x32)|`UnitRX8130`|false (10 uF capacitor)|Allowed (goes to the M5PM1, not latched)|
|Core2 / CoreS3 / StickC / StickCPlus / StickCPlus2 / Paper / Dial|BM8563 (0x51)|`UnitPCF8563`|-|Polling only (INT goes to the power circuit)|
|CoreInk|BM8563 (0x51)|`UnitPCF8563`|-|INT also on G19|

Set `internal_rtc = false` in `M5.config()` so that `M5.Rtc` does not use the same chip.

On Tab5 use `Tab5BuiltinRTC` (a UnitRX8130 subclass). The interrupt output of the RX8130CE drives the power controller of
Tab5, and a periodic timer interrupt left enabled can make it unbootable. `Tab5BuiltinRTC` refuses the timer and the
update interrupts (as M5Unified does on Tab5) and charges the backup supercapacitor by default.

Charging of the backup battery (`config_t::charge`) is off by default. Turn it on only when a rechargeable battery or a
supercapacitor is on VBAT (e.g. Tab5, StampPLC). Never turn it on with a primary cell (e.g. the CR2032 of ToughC5:
`ToughC5BuiltinRTC` refuses it).

### Interrupt output

`writeAlarm()` / `writeTimer()` do not enable the interrupt output (AIE / TIE): the flags are polled by `update()`.
Enable it with `writeAlarmInterrupt()` / `writeTimerInterrupt()` (and `writeUpdateInterrupt()` of UnitRX8130) when
the interrupt pin is used.
The M5Unified compatible `setAlarmIRQ()` / `setTimerIRQ()` enable it, as M5Unified does.

## Related Link

- [Unit RTC & Datasheet](https://docs.m5stack.com/en/products/sku/U126)
- [M5Stack Tab5 & Datasheet](https://docs.m5stack.com/en/core/Tab5)

## Required Libraries

- [M5UnitUnified](https://github.com/m5stack/M5UnitUnified)
- [M5Utility](https://github.com/m5stack/M5Utility)
- [M5HAL](https://github.com/m5stack/M5HAL)

## License

- [M5Unit-RTC - MIT](LICENSE)

## Include file

```cpp
#include <M5UnitUnifiedRTC.h> // For UnitUnified
```

## Examples
See also [examples/UnitUnified](examples/UnitUnified)

- [UnitRTC/NTPSync](examples/UnitUnified/UnitRTC/NTPSync): Gets the time from NTP over Wi-Fi and sets the RTC.
  It can also use the built-in RTC (see below)
- [UnitRTC/AlarmNotify](examples/UnitUnified/UnitRTC/AlarmNotify): Sets an alarm one minute ahead and notifies when it fires.
  It can also use the built-in RTC
- [UnitRTC/PeriodicTimer](examples/UnitUnified/UnitRTC/PeriodicTimer): Fires the countdown timer periodically.
  It can also use the built-in RTC
- [UnitRTC/ViaPaHub](examples/UnitUnified/UnitRTC/ViaPaHub): Reads the date and time through PaHub (ch:0).
  Requires [M5Unit-HUB](https://github.com/m5stack/M5Unit-HUB).

### For ArduinoIDE settings

NTPSync / AlarmNotify / PeriodicTimer work with Unit RTC by default. To use the built-in RTC, choose the
define symbol in the source of the example (e.g. `examples/UnitUnified/UnitRTC/NTPSync/main/NTPSync.cpp`).

```cpp
// *************************************************************
// Choose one define symbol to match the RTC you are using
// *************************************************************
#if !defined(USING_UNIT_RTC) && !defined(BUILTIN_TAB5_RX8130) && !defined(BUILTIN_TOUGHC5_RX8130) && \
    !defined(BUILTIN_COREP4X_RX8130) && !defined(BUILTIN_UNIT_RX8130) && !defined(BUILTIN_UNIT_PCF8563)
// For Unit RTC (U126)
#define USING_UNIT_RTC
// For the built-in RX8130CE (internal I2C) of Tab5 (C145)
// #define BUILTIN_TAB5_RX8130
// For the built-in RX8130CE (internal I2C) of ToughC5
// #define BUILTIN_TOUGHC5_RX8130
// For the built-in RX8130CE (internal I2C) of CoreP4X (C157)
// #define BUILTIN_COREP4X_RX8130
// For the built-in BM8563 of Core2 / CoreS3 / StickC / StickCPlus / StickCPlus2 / Paper / CoreInk / Dial etc.
// #define BUILTIN_UNIT_PCF8563
#endif
```

NTPSync takes the Wi-Fi credentials from `EXAMPLE_SSID` / `EXAMPLE_PASSWORD`. Fill in the defines in
`examples/UnitUnified/UnitRTC/NTPSync/main/NTPSync.cpp`, or give them as compile options
(`-DEXAMPLE_SSID="\"YOUR_SSID\"" -DEXAMPLE_PASSWORD="\"PASSWORD\""`).
With an empty SSID, the config stored in NVS by an earlier connection is used.

AlarmNotify / PeriodicTimer poll the flags with update() and do not enable the interrupt output, so they can run with
any built-in RTC. `BUILTIN_TAB5_RX8130` uses `Tab5BuiltinRTC`, `BUILTIN_TOUGHC5_RX8130` `ToughC5BuiltinRTC` (refuses
charging), `BUILTIN_COREP4X_RX8130` `UnitRX8130` and `BUILTIN_UNIT_PCF8563` `UnitPCF8563`. The example stops when the
board does not match the chosen built-in RX8130. `BUILTIN_UNIT_RX8130` (0.2.0) is the former name of
`BUILTIN_TAB5_RX8130`: it is deprecated (a `#warning`) and will be removed.

### For ESP-IDF settings

> **NOTE:** The ESP-IDF native build (`idf.py`) targets ESP-IDF **5.1 or later** (5.x and 6.x).
> The legacy library (`Unit_RTC.h`) is for Arduino only and is not built under ESP-IDF.

On ESP-IDF native builds (`idf.py`), the RTC of NTPSync / AlarmNotify / PeriodicTimer is selected via Kconfig instead
of editing the source `#define`: `idf.py menuconfig` → **M5Unit-RTC example** → **Target RTC**.
The **Built-in RX8130CE of Tab5** / **of CoreP4X** options appear when the target is esp32p4, **of ToughC5** when it is
esp32c5, and the **Built-in BM8563** option when it is esp32 / esp32s3.
The Wi-Fi credentials of NTPSync are set in **NTPSync settings**. ViaPaHub needs no Kconfig choice. Build them directly:

```sh
cd examples/UnitUnified/UnitRTC/PeriodicTimer
idf.py set-target esp32s3               # or esp32 / esp32c5 / esp32c6 / esp32h2 / esp32p4 / ...
idf.py build flash monitor
```

CoreP4X has a newer ESP32-P4 (rev v3) than Tab5, and one image cannot boot on both. Build it with `-DM5_BOARD=corep4x`
(it adds `common/sdkconfig.corep4x`) in its own build directory and sdkconfig:

```sh
idf.py -B build_corep4x -DSDKCONFIG=build_corep4x/sdkconfig -DIDF_TARGET=esp32p4 -DM5_BOARD=corep4x build
```

NTPSync uses Wi-Fi, so it does not support ESP32-H2 (NanoH2). On ESP32-P4 (Tab5) the Wi-Fi runs on the ESP32-C6
co-processor (esp_hosted), which needs ESP-IDF 5.3 or later. The Wi-Fi settings are for Tab5: on CoreP4X NTPSync
skips the NTP sync and shows the time of the RTC.

If the configure of NTPSync for ESP32-P4 stops with `Missing required kconfig option after retry`, the ESP-IDF
Component Manager is too old for the current esp_hosted. Update it to 2.5 or later in the ESP-IDF environment:
`python -m pip install "idf-component-manager~=2.5"`.

## Support via [PaHub](https://docs.m5stack.com/en/unit/Unit-PaHub%20v2.1)

|Unit|Support|Note|
|---|---|---|
|UnitRTC|OK||

See also the [ViaPaHub](examples/UnitUnified/UnitRTC/ViaPaHub) example and [M5Unit-HUB](https://github.com/m5stack/M5Unit-HUB)

## Doxygen document
[GitHub Pages](https://m5stack.github.io/M5Unit-RTC/)

If you want to generate documents on your local machine, execute the following command

```
bash docs/doxy.sh
```

It will output it under docs/html  
If you want to output Git commit hashes to html, do it for the git cloned folder.

### Required
- [Doxygen](https://www.doxygen.nl/)
- [Git](https://git-scm.com/) (Output commit hash to html)

## Legacy library

The legacy library (`Unit_RTC`) is a standalone Arduino driver for Unit RTC that does not depend on M5UnitUnified.
When using M5UnitUnified, do not use it at the same time as the legacy library.

### Include file
```cpp
#include <Unit_RTC.h>
```

### Examples
- [Unit_RTC_M5Series](examples/Unit_RTC_M5Series)
- [Unit_RTC_M5Core](examples/Unit_RTC_M5Core)
- [Unit_RTC_M5Core2](examples/Unit_RTC_M5Core2)
- [Unit_RTC_M5Atom](examples/Unit_RTC_M5Atom)
- [Unit_RTC_M5StickC](examples/Unit_RTC_M5StickC)
- [Unit_RTC_M5StickCPlus](examples/Unit_RTC_M5StickCPlus)
