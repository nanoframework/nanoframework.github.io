# Raspberry Pi Pico and Pico 2 pinout

The Raspberry Pi Pico and Pico W use RP2040; Pico 2 and Pico 2 W use RP2350. These boards share the same 40-pin header layout, with 26 user-accessible GPIO pins (GP0–GP22, GP26–GP28). GPIO numbering in .NET **nanoFramework** matches the GP numbers directly — `GpioPin pin = gpio.OpenPin(16)` opens GP16.

Select firmware for the exact board: `PICO_RP2040`, `PICO_RP2040_W`, `PICO2_RP2350` or `PICO2_RP2350_W`. Hardware pin functions do not guarantee that a particular firmware version exposes every feature.

The official pinout diagrams are available from Raspberry Pi:

- [Pico / Pico H pinout diagram (SVG)](https://www.raspberrypi.com/documentation/microcontrollers/images/pico-pinout.svg)
- [Pico W / Pico WH pinout diagram (SVG)](https://www.raspberrypi.com/documentation/microcontrollers/images/picow-pinout.svg)
- [Pico 2 board datasheet, including pinout](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf)
- [Pico 2 W pinout diagram (SVG)](https://www.raspberrypi.com/documentation/microcontrollers/images/pico2w-pinout.svg)

## Full pin table

This table lists hardware alternate functions on the Pico and Pico 2 headers, not necessarily the pins selected by nanoFramework firmware. Check the target defaults below and avoid assigning the same pin to multiple peripherals.

| Physical Pin | GPIO | Primary function | SPI | I2C | UART | PWM | ADC |
|:---:|:---:|:---|:---|:---|:---|:---|:---|
| 1 | GP0 | GPIO | SPI0 RX | I2C0 SDA | UART0 TX | PWM0 A | |
| 2 | GP1 | GPIO | SPI0 CSn | I2C0 SCL | UART0 RX | PWM0 B | |
| 3 | GND | Ground | | | | | |
| 4 | GP2 | GPIO | SPI0 SCK | I2C1 SDA | UART0 CTS | PWM1 A | |
| 5 | GP3 | GPIO | SPI0 TX | I2C1 SCL | UART0 RTS | PWM1 B | |
| 6 | GP4 | GPIO | SPI0 RX | I2C0 SDA | UART1 TX | PWM2 A | |
| 7 | GP5 | GPIO | SPI0 CSn | I2C0 SCL | UART1 RX | PWM2 B | |
| 8 | GND | Ground | | | | | |
| 9 | GP6 | GPIO | SPI0 SCK | I2C1 SDA | UART1 CTS | PWM3 A | |
| 10 | GP7 | GPIO | SPI0 TX | I2C1 SCL | UART1 RTS | PWM3 B | |
| 11 | GP8 | GPIO | SPI1 RX | I2C0 SDA | UART1 TX | PWM4 A | |
| 12 | GP9 | GPIO | SPI1 CSn | I2C0 SCL | UART1 RX | PWM4 B | |
| 13 | GND | Ground | | | | | |
| 14 | GP10 | GPIO | SPI1 SCK | I2C1 SDA | UART1 CTS | PWM5 A | |
| 15 | GP11 | GPIO | SPI1 TX | I2C1 SCL | UART1 RTS | PWM5 B | |
| 16 | GP12 | GPIO | SPI1 RX | I2C0 SDA | UART0 TX | PWM6 A | |
| 17 | GP13 | GPIO | SPI1 CSn | I2C0 SCL | UART0 RX | PWM6 B | |
| 18 | GND | Ground | | | | | |
| 19 | GP14 | GPIO | SPI1 SCK | I2C1 SDA | UART0 CTS | PWM7 A | |
| 20 | GP15 | GPIO | SPI1 TX | I2C1 SCL | UART0 RTS | PWM7 B | |
| 21 | GP16 | GPIO | SPI0 RX | I2C0 SDA | UART0 TX | PWM0 A | |
| 22 | GP17 | GPIO | SPI0 CSn | I2C0 SCL | UART0 RX | PWM0 B | |
| 23 | GND | Ground | | | | | |
| 24 | GP18 | GPIO | SPI0 SCK | I2C1 SDA | UART0 CTS | PWM1 A | |
| 25 | GP19 | GPIO | SPI0 TX | I2C1 SCL | UART0 RTS | PWM1 B | |
| 26 | GP20 | GPIO | SPI0 RX | I2C0 SDA | UART1 TX | PWM2 A | |
| 27 | GP21 | GPIO | SPI0 CSn | I2C0 SCL | UART1 RX | PWM2 B | |
| 28 | GND | Ground | | | | | |
| 29 | GP22 | GPIO | SPI0 SCK | I2C1 SDA | UART1 CTS | PWM3 A | |
| 30 | RUN | Reset | | | | | |
| 31 | GP26 | GPIO/ADC | SPI1 SCK | I2C1 SDA | UART1 CTS | PWM5 A | ADC0 |
| 32 | GP27 | GPIO/ADC | SPI1 TX | I2C1 SCL | UART1 RTS | PWM5 B | ADC1 |
| 33 | AGND | Analogue ground | | | | | |
| 34 | GP28 | GPIO/ADC | SPI1 RX | I2C0 SDA | UART0 TX | PWM6 A | ADC2 |
| 35 | ADC_VREF | ADC reference voltage | | | | | |
| 36 | 3V3(OUT) | 3.3 V regulated output | | | | | |
| 37 | 3V3_EN | 3.3 V enable (pull low to disable) | | | | | |
| 38 | GND | Ground | | | | | |
| 39 | VSYS | 1.8 V – 5.5 V system input; see board electrical limits | | | | | |
| 40 | VBUS | 5 V USB input | | | | | |

> [!Note]: GP23, GP24, GP25 and GP29 are used internally on these boards:
>
> - **GP23** — controls SMPS power save mode on Pico and Pico 2; enables the wireless chip's regulator on the W boards
> - **GP24** — VBUS sense (USB power detection) on non-W boards; wireless data and interrupt on the W boards
> - **GP25** — on-board LED on non-W boards; wireless chip select on the W boards
> - **GP29** — used to monitor VSYS / 3; on W boards it is also the wireless SPI clock

## On-board LED

| Board | LED GPIO | Notes |
|:---|:---|:---|
| Pico / Pico H / Pico 2 | GP25 | Direct GPIO output |
| Pico W / Pico WH / Pico 2 W | WL_GPIO0 | Driven via CYW43439 wireless chip; not accessible as a standard GPIO |

## ADC

The RP2040 and RP2350 each have four ADC inputs on these boards and an internal temperature sensor. The header exposes three inputs; GP29 is connected internally. The current [Pico](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/PICO_RP2040/target_system_device_adc_config.cpp) and [Pico 2](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/PICO2_RP2350/target_system_device_adc_config.cpp) target configurations, including their W variants, use these managed channel indexes:

| ADC channel | GPIO | Notes |
|:---:|:---:|:---|
| ADC0 | GP26 | Pin 31 |
| ADC1 | GP27 | Pin 32 |
| ADC2 | GP28 | Pin 34 |
| ADC3 | GP29 | VSYS / 3; shared with wireless clock on W boards |
| ADC4 | — | Internal temperature sensor |

> ADC inputs must stay within the board's ADC reference and electrical limits. `ADC_VREF` is normally supplied from 3.3 V; check the specific board design if changing the reference. On Pico W and Pico 2 W, GP29 measurements require coordination with the wireless driver; do not assume a normal managed ADC read handles that sharing. Consult the board datasheet before applying voltage, particularly to ADC-capable pins when the board is unpowered.

## PWM

The RP2040 has 8 PWM slices and the RP2350 has 12, each with two channels (A and B). On these boards, the header GPIOs map to slices 0–7 on both chips; the extra RP2350 slices are not exposed through these headers. Pins on the same slice share a frequency, and pins mapped to the same slice **and** channel share the output signal. This is a [hardware mapping](https://github.com/raspberrypi/pico-sdk/blob/master/src/rp2_common/hardware_pwm/include/hardware/pwm.h), not a guarantee of managed-driver support for every combination.

| PWM | Channel A | Channel B |
|:---:|:---|:---|
| Slice 0 | GP0, GP16 | GP1, GP17 |
| Slice 1 | GP2, GP18 | GP3, GP19 |
| Slice 2 | GP4, GP20 | GP5, GP21 |
| Slice 3 | GP6, GP22 | GP7 |
| Slice 4 | GP8 | GP9 |
| Slice 5 | GP10, GP26 | GP11, GP27 |
| Slice 6 | GP12, GP28 | GP13 |
| Slice 7 | GP14 | GP15 |

## SPI default mapping

Both chips have two SPI controllers. The current Pico and Pico 2 targets, including their W variants, use the following default data pins. Managed bus IDs are **1-based**: hardware SPI0 is bus 1 and hardware SPI1 is bus 2.

| Hardware bus | Clock (SCK) | MOSI (TX) | MISO (RX) | Example chip-select GPIO |
|:---:|:---:|:---:|:---:|:---:|
| SPI0 | GP18 | GP19 | GP16 | GP17 |
| SPI1 | GP10 | GP11 | GP12 | GP9 |

Chip select is selected by the application, not fixed by the target SPI pin configuration. GP9 is also the default UART1 RX pin, so choose a different available pin if using both. These defaults can vary by target build; check the [Pico](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/PICO_RP2040/target_system_device_spi_config.cpp) or [Pico 2](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/PICO2_RP2350/target_system_device_spi_config.cpp) SPI configuration for the selected firmware.

## I2C default mapping

Both chips have two I2C controllers. Managed bus IDs are **1-based**: hardware I2C0 is bus 1 and hardware I2C1 is bus 2. The four current targets use the following default pin mapping:

| Bus | SDA | SCL |
|:---:|:---:|:---:|
| I2C0 | GP4 | GP5 |
| I2C1 | GP6 | GP7 |

## UART default mapping

Both chips have two UART controllers. The four current targets use these defaults:

| Hardware port | Managed port | TX | RX |
|:---:|:---:|:---:|:---:|
| UART0 | COM1 | GP0 | GP1 |
| UART1 | COM2 | GP8 | GP9 |

UART support is enabled in the current Pico and Pico 2 target configurations. Check the [Pico](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/PICO_RP2040/target_system_io_ports_config.cpp) or [Pico 2](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/PICO2_RP2350/target_system_io_ports_config.cpp) serial configuration for the selected firmware revision.

## Pico W and Pico 2 W — wireless chip pin sharing

On the Pico W and Pico 2 W, the CYW43439 wireless chip uses an SPI interface to the microcontroller. The following GPIOs are shared with the wireless subsystem and are **not available** as user GPIO on these boards:

| GPIO | Usage on Pico W and Pico 2 W |
|:---:|:---|
| GP23 | Wireless regulator enable |
| GP24 | Wireless interrupt / data |
| GP25 | Wireless SPI chip-select |
| GP29 | Wireless SPI clock / VSYS voltage monitor |

On both W boards, SMPS mode is controlled by WL_GPIO1 on the wireless chip, not GP23.
