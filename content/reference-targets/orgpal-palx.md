# OrgPal PalX

The OrgPal PalX is a separate STM32F7-based target from the [PalThree](orgpal-palthree.md). Use firmware built for the exact board; the two targets are not interchangeable. See the [PalX target sources](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/ORGPAL_PALX) for configuration and pin mappings.

## Firmware and connection

The firmware target is `ORGPAL_PALX`. Stable and preview packages are listed in the [firmware inventory](https://github.com/nanoframework/nf-interpreter#stm32-boards-and-chip-based). Check package availability and board revision before flashing, and use a programmer compatible with the board. See the [STM32 build guide](../building/build-stm32.md) for source builds.

The target documentation describes a serial-over-USB connection on USB port 1 that creates a virtual COM port. After flashing and resetting, use that connection to check that the device appears in the development environment.

## Target configuration

The [default configuration](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ORGPAL_PALX/defconfig) enables GPIO, ADC, DAC, I2C, PWM, SPI, serial and filesystem APIs. The target documentation describes managed ADC indexes and notes that its `System.Math` build supports single-precision but not double-precision overloads. Check the [target README](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ORGPAL_PALX/README.md) and the selected firmware before relying on these details.

Consult the board schematic and [target peripheral configuration files](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/ORGPAL_PALX) before wiring; MCU pin names, physical header positions and managed channel numbers are not interchangeable.
