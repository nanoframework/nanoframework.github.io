# Original ESP32 pinout

This mapping is for the **original ESP32**. For C3, C5, C6, C61, H2, P4, S2 and S3, see the [family pinout guide](esp32-family-pinouts.md). Physical pin availability and board wiring vary; consult the exact board's schematic and the firmware configuration.

The current original-ESP32 default mapping is in [ESP32_DeviceMapping.cpp](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_DeviceMapping.cpp); other ESP32 families have separate mapping files.

The default mapping defines how the pins are configured on start up. These pins configurations can be configured/redefined using the nanoFramework.Hardware.Esp32 assembly.

## Example configuration

```csharp
// Define MOSI pin for SPI2 as GPIO 15
Configuration.SetPinFunction(15, DeviceFunction.SPI2_MOSI);
// Define LED PWM channel 1 GPIO 16
Configuration.SetPinFunction(16, DeviceFunction.PWM1);
// Redefine I2C2 data pin from GPIO 25 to GPIO 17
Configuration.SetPinFunction(17, DeviceFunction.I2C2_DATA);
```

## ESP32 Default Mapping

NP = Pin is undefined at startup

The default mappings overlap: GPIO19 is I2C1 clock, SPI1 clock and COM1 RTS; GPIO25 is I2C2 data, SPI1 MISO and DAC1; GPIO26 is I2C2 clock and DAC2. Do not use conflicting functions simultaneously without assigning suitable pins.

GPIO34–39 are input-only and have no internal pull-up or pull-down resistors. GPIO0, GPIO2, GPIO5, GPIO12 and GPIO15 are strapping pins. Flash/PSRAM and board wiring can reserve additional GPIOs. See [Espressif's GPIO reference](https://docs.espressif.com/projects/esp-idf/en/latest/esp32/api-reference/peripherals/gpio.html) and the board schematic before assigning pins.

## I2C

There are 2 I2C bus available:

| I2C# | Data    | Clock   |
| ---- | ------- | ------- |
| I2C1 | GPIO 18 | GPIO 19 |
| I2C2 | GPIO 25 | GPIO 26 |

## SPI

There are 2 SPI possible configurations:

| SPI# | MOSI    | MISO    | Clock   |
| ---- | ------- | ------- | ------- |
| SPI1 | GPIO 23 | GPIO 25 | GPIO 19 |
| SPI2 | NP      | NP      | NP      |

## Serial ports

The mapping lists three ports. COM1 is used for debugging when that transport is enabled; COM2 and COM3 have no default pins and require suitable assignments.

| COM# | Transfer (Tx) | Reception (Rx) | RTS     | CTS     |
| ---- | ------------- | -------------- | ------- | ------- |
| COM1 | GPIO 1        | GPIO 3         | GPIO 19 | GPIO 22 |
| COM2 | NP            | NP             | NP      | NP      |
| COM3 | NP            | NP             | NP      | NP      |

## PWM channels

The original ESP32 LEDC peripheral has 16 PWM channels, with GPIO pins undefined at startup. The firmware's mapping and timer use depend on the target and version.

LEDC has high- and low-speed modes; those names do **not** mean high and low duty-cycle precision. Frequency and available duty resolution are interdependent. See [Espressif's LEDC documentation](https://docs.espressif.com/projects/esp-idf/en/latest/esp32/api-reference/peripherals/ledc.html).

Channels using the same timer share its frequency. Check the selected timer and target driver before combining outputs that need different frequencies.

## ADC

The target mapping defines 20 logical channel positions spanning the ESP32's ADC1 and ADC2 inputs and two legacy internal-sensor positions. A mapped position is not necessarily a usable channel in every firmware version.

Restrictions:-

- Channels 10 to 19 can not be used while the WiFi is enabled. (exception CLR_E_PIN_UNAVAILABLE)
- Channel 9 (Hall sensor) is unavailable in the current IDF 5.x implementation. Channel 8 has a separate legacy temperature read path on the original ESP32; availability and interpretation depend on the driver and firmware version.
- The legacy mapping associates channels 8 and 9 with the same GPIO numbers as channels 0 and 3 respectively; do not treat these internal-sensor entries as additional external inputs.
- GPIO0, GPIO2, GPIO12 and GPIO15 are strapping pins (channels 11, 12, 15 and 13). GPIO5 is also a strapping pin; check the board schematic and boot requirements.

| Logical channel # | Internal ADC# | GPIO # | Note                                              |
| ----------------- | ------------- | ------ | ------------------------------------------------- |
| 0                 | ADC1          | 36     | See restrictions                                  |
| 1                 | ADC1          | 37     |                                                   |
| 2                 | ADC1          | 38     |                                                   |
| 3                 | ADC1          | 39     | See restrictions                                  |
| 4                 | ADC1          | 32     |                                                   |
| 5                 | ADC1          | 33     |                                                   |
| 6                 | ADC1          | 34     |                                                   |
| 7                 | ADC1          | 35     |                                                   |
| 8                 | ADC1          | 36     | Legacy internal temperature entry; see restrictions |
| 9                 | ADC1          | 39     | Hall sensor entry; unavailable in current IDF 5.x driver |
| 10                | ADC2          | 04     |                                                   |
| 11                | ADC2          | 00     | Strapping pin                                     |
| 12                | ADC2          | 02     | Strapping pin                                     |
| 13                | ADC2          | 15     | Strapping pin                                     |
| 14                | ADC2          | 13     |                                                   |
| 15                | ADC2          | 12     | Strapping pin                                     |
| 16                | ADC2          | 14     |                                                   |
| 17                | ADC2          | 27     |                                                   |
| 18                | ADC2          | 25     |                                                   |
| 19                | ADC2          | 26     |                                                   |

## DAC

2 DAC are available on the ESP32:

| DAC# | GPIO # |
| ---- | ------ |
| DAC1 | 25     |
| DAC2 | 26     |
