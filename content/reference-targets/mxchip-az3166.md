# MXChip IoT DevKit AZ3166

The MXChip AZ3166 uses an EMW3166 module with an STM32F412RG microcontroller, an onboard Wi-Fi module, an OLED display and sensors. The board is discontinued; see the [target documentation](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/MXCHIP_AZ3166) and [board documentation](https://microsoft.github.io/azure-iot-developer-kit/).

## Firmware and connection

The firmware target is `MXCHIP_AZ3166`. Find its stable and preview packages in the [firmware inventory](https://github.com/nanoframework/nf-interpreter#stm32-boards-and-chip-based). Select the package for this exact board and confirm availability before flashing.

The board provides a DAPLink/SWD debug interface. The current target uses USART6 for the nanoFramework wire protocol; verify the board's serial connection and the debugger or programmer required by your chosen flashing method. The [target sources](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/MXCHIP_AZ3166) and the [STM32 build guide](../building/build-stm32.md) provide further details. After flashing and resetting, check that the device appears in the development environment.

## Target configuration

The [default configuration](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/MXCHIP_AZ3166/defconfig) enables GPIO, I2C, PWM, SPI and serial APIs. It does **not** enable the networking or ADC API. In particular, onboard Wi-Fi hardware does not mean that Wi-Fi is available in this configuration. Display and sensor hardware likewise require compatible firmware and managed drivers; check the selected release and board wiring.
