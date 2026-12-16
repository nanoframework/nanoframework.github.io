# ESP32 family pinouts and firmware mappings

This guide covers ESP32-C3, C5, C6, C61, H2, P4, S2 and S3. For the original ESP32, use the [separate pinout](esp32_pin_out.md). GPIO numbers identify chip signals, **not physical board-header positions**. Modules and boards expose different pins and may connect them to flash, PSRAM, USB, LEDs, displays or other peripherals; consult the exact board schematic and revision.

The tables below distinguish Espressif's hardware capabilities from the common nanoFramework source mappings. A mapping entry does not guarantee that a pin is exposed, safe to reuse, or usable by a particular managed API or firmware release. Firmware targets and feature sets vary; check the [firmware inventory](https://github.com/nanoframework/nf-interpreter#net-nanoframework-interpreter-for-reference-boards), target configuration and release before flashing.

## Choosing pins

- Check the family-specific GPIO reference below for strapping pins, input restrictions and pins used for flash, PSRAM or USB. Do not disturb boot straps or reuse active memory and debug pins.
- GPIOs used for USB can also be mapped to other functions, but doing so may disconnect the USB debug or deployment transport. Keep an alternative recovery method available.
- The default maps can overlap with board wiring or with each other. Assign suitable available pins before using peripherals together. `Configuration.SetPinFunction` in `nanoFramework.Hardware.Esp32` can change supported mappings; this does not override hardware or board restrictions.
- ADC inputs must remain within the applicable chip and board electrical limits. An ADC-capable GPIO is not automatically exposed as a working managed ADC channel. PWM availability, channel counts, timer sharing and frequency/resolution limits depend on the chip and firmware.

## Hardware and target references

The GPIO references include the chip's complete GPIO and analog-function tables. They are not board header diagrams; consult the board manufacturer's pinout as well.

| Family | Example firmware targets | Hardware GPIO reference | Common nanoFramework mapping |
| --- | --- | --- | --- |
| ESP32-C3 | `ESP32_C3`, `ESP32_C3_MIN` | [C3 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32c3/api-reference/peripherals/gpio.html) | [C3 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_C3_DeviceMapping.cpp) |
| ESP32-C5 | `ESP32_C5_THREAD` | [C5 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32c5/api-reference/peripherals/gpio.html) | [C5 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_C5_DeviceMapping.cpp) |
| ESP32-C6 | `ESP32_C6_MIN`, `ESP32_C6_THREAD` | [C6 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32c6/api-reference/peripherals/gpio.html) | [C6 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_C6_DeviceMapping.cpp) |
| ESP32-C61 | `ESP32_C61` (beta) | [C61 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32c61/api-reference/peripherals/gpio.html) | [C61 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_C61_DeviceMapping.cpp) |
| ESP32-H2 | `ESP32_H2_THREAD` | [H2 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32h2/api-reference/peripherals/gpio.html) | [H2 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_H2_DeviceMapping.cpp) |
| ESP32-P4 | `ESP32_P4`, `ESP32_P4_REV_LESS3` (beta) | [P4 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32p4/api-reference/peripherals/gpio.html) | [P4 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_P4_DeviceMapping.cpp) |
| ESP32-S2 | `ESP32_S2`, `ESP32_S2_CAM` | [S2 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32s2/api-reference/peripherals/gpio.html) | [S2 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_S2_DeviceMapping.cpp) |
| ESP32-S3 | `ESP32_S3_MIN`, `ESP32_S3_QUAD`, `ESP32_S3_OCTAL` and camera variants | [S3 GPIO](https://docs.espressif.com/projects/esp-idf/en/latest/esp32s3/api-reference/peripherals/gpio.html) | [S3 mapping](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_common/ESP32_S3_DeviceMapping.cpp) |

P4 images are revision-specific: the current inventory identifies `ESP32_P4` for revision 3.0 or later and `ESP32_P4_REV_LESS3` for earlier revisions. Check the current inventory for beta limitations and package availability. S3 image selection also depends on the board's PSRAM interface; see [S3 targets](../reference-targets/esp32-s3.md).

## Common firmware defaults

These are entries in the linked common mapping files on the current upstream branch, not promises for every image. GPIO values for I2C constants come from [Esp32_DeviceMapping.h](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_include/Esp32_DeviceMapping.h). `Unassigned` means the source mapping has no pin assigned, not that the hardware lacks the peripheral.

| Family | I2C data / clock | SPI mapping | Serial and PWM |
| --- | --- | --- | --- |
| C3 | I2C1: GPIO18 / GPIO19 | SPI1: IDF MSPI constants; SPI2: unassigned | COM1 uses IDF UART0 TX/RX defaults; PWM pins unassigned |
| C5 | I2C1: unassigned | SPI1: IDF MSPI constants; SPI2: unassigned | COM1 uses IDF UART0 TX/RX defaults; PWM pins unassigned |
| C6 | I2C1: GPIO18 / GPIO19 | SPI1: IDF MSPI constants; SPI2: unassigned | COM1 uses IDF UART0 TX/RX defaults; PWM pins unassigned |
| C61 | I2C1: unassigned | SPI1: IDF MSPI constants; SPI2: unassigned | COM1 uses IDF UART0 TX/RX defaults; COM2/3 and PWM pins unassigned |
| H2 | I2C1: GPIO18 / GPIO19 | SPI1: IDF MSPI constants; SPI2: unassigned | COM1 uses IDF UART0 TX/RX defaults; PWM pins unassigned |
| P4 | I2C1: GPIO18 / GPIO19 | SPI1: unassigned; SPI2: IDF SPI2 IOMUX constants | COM1 uses IDF UART0 TX/RX defaults; PWM pins unassigned |
| S2 | I2C1: GPIO18 / GPIO19; I2C2: GPIO25 / GPIO26 | SPI1: MOSI GPIO35, MISO GPIO37, clock GPIO36; SPI2: unassigned | COM1 uses IDF UART0 defaults; PWM pins unassigned |
| S3 | I2C1 and I2C2: unassigned | SPI1 and SPI2: unassigned | COM1 uses IDF UART0 defaults; PWM pins unassigned |

`MSPI` pins can be used by the flash/PSRAM interface: the presence of those constants in the source is **not** permission to reuse them for an application SPI device. Check the chip's memory wiring and assign safe pins where required. COM1 may be used for deployment or debugging; IDF UART defaults vary by chip and must not be inferred from comments for a different family.

Some defaults require particular care: C3 I2C1 GPIO18/19 overlaps USB Serial/JTAG; H2 I2C1 GPIO18/19 is normally used for flash; P4 I2C1 GPIO18/19 overlaps ADC1 inputs; and S2 I2C2 GPIO25 is not a GPIO in Espressif's S2 table while GPIO26 is normally used for flash. Reassign or avoid these defaults according to the actual board and transport.

## Analog pins and source discrepancies

The following are **chip hardware** ADC pins from the GPIO references, not verified managed channel numbers:

| Family | ADC-capable GPIOs |
| --- | --- |
| C3 | ADC1: GPIO0–4; ADC2: GPIO5 |
| C5 | ADC1: GPIO1–6 |
| C6 | ADC1: GPIO0–6 |
| C61 | ADC1: GPIO1, GPIO3–5 |
| H2 | ADC1: GPIO1–5 |
| P4 | ADC1: GPIO16–23; ADC2: GPIO49–54 |
| S2 | ADC1: GPIO1–10; ADC2: GPIO11–20 |
| S3 | ADC1: GPIO1–10; ADC2: GPIO11–20 |

The C3 ADC2 has an [Espressif-documented limitation](https://docs.espressif.com/projects/esp-idf/en/latest/esp32c3/api-reference/peripherals/adc/adc_oneshot.html); GPIO5 should not be assumed to provide reliable ADC reads. ADC2 availability can also depend on the chip, driver and wireless use.

The current S2 common mapping contains an explicit ADC review TODO and lists GPIOs copied from the original ESP32. It also lists DAC GPIO25/26, whereas [Espressif specifies S2 DAC outputs GPIO17/18](https://docs.espressif.com/projects/esp-idf/en/latest/esp32s2/api-reference/peripherals/dac.html). The C5 and C61 mapping arrays likewise do not match the hardware ADC GPIO lists above. Do not use these arrays as verified managed ADC/DAC pinouts; check the exact firmware source and validate the managed driver on the board. The P4 mapping lists both ADC units, but managed channel behavior has not been hardware-verified.

## Family-specific cautions

- **C3:** GPIO18/19 are USB Serial/JTAG by default; GPIO12–17 are normally used for flash. See also [C3 targets](../reference-targets/esp32-c3.md).
- **C5:** GPIO13/14 are USB Serial/JTAG by default; GPIO16–22 are normally used for flash/PSRAM.
- **C6:** GPIO12/13 are USB Serial/JTAG by default; GPIO24–30 are normally used for flash. Some chip variants do not expose additional pins.
- **C61:** GPIO12/13 are USB Serial/JTAG by default; GPIO14–17 and GPIO19–21 are normally used for flash/PSRAM. The current target is beta; consult its release limitations.
- **H2:** GPIO26/27 are USB Serial/JTAG by default; GPIO15–21 are normally used for flash. Some package variants expose fewer pins.
- **P4:** GPIO24/25 are USB Serial/JTAG by default. Check the board schematic for external memory, companion chips and peripheral wiring.
- **S2:** GPIO26–32 are normally used for flash/PSRAM; GPIO46 is input-only. See also [S2 targets](../reference-targets/esp32-s2.md).
- **S3:** GPIO19/20 are USB Serial/JTAG by default; GPIO26–32 are normally used for flash/PSRAM. GPIO33–37 can also be occupied by octal memory.

These cautions are not exhaustive: check the family GPIO reference and the exact chip package and board before wiring.
