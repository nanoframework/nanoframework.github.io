# STMicroelectronics STM32F411DISCOVERY

![STM32F411E-DISC0](https://github.com/nanoframework/nf-Community-Targets/blob/main/ChibiOS/ST_STM32F411_DISCOVERY/resources/STM32F411E-DISC0.jpg?raw=true)

-----

[![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images-community-targets/raw/ST_STM32F411_DISCOVERY/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images-community-targets/packages/detail/raw/ST_STM32F411_DISCOVERY/latest/)

Use `ST_STM32F411_DISCOVERY` for this F411 board, not the `ST_STM32F4_DISCOVERY` image for the F407 board.

The STM32F411 Discovery board offers the following features:

* STM32F411VET6 microcontroller featuring 512 KB of Flash memory, 128 KB of RAM in an LQFP100 package
* On-board ST-LINK/V2 with selection mode switch to use the kit as a standalone STLINK/V2 (with SWD connector for programming and debugging)
* Board power supply: through USB bus or from an external 5 V supply voltage
* External application power supply: 3 V and 5 V
* L3GD20, ST MEMS motion sensor, 3-axis digital output gyroscope.
* LSM303DLHC, ST MEMS system-in-package featuring a 3D digital linear acceleration sensor and a 3D digital magnetic sensor.
* MP45DT02, ST MEMS audio sensor, omnidirectional digital microphone
* CS43L22, audio DAC with integrated class D speaker driver
* Eight LEDs:
  * LD1 (red/green) for USB communication
  * LD2 (red) for 3.3 V power on
* Four user LEDs:
  * LD3 (orange), LD4 (green), LD5 (red) and LD6 (blue)
  * Two USB OTG LEDs:
* LD7 (green) VBus and LD8 (red) over-current
* Two pushbuttons (user and reset)
* USB OTG with micro-AB connector
* Extension header for LQFP100 I/Os for a quick connection to the prototyping board and an easy probing

More info about the board can be found at the [product website](https://www.st.com/en/evaluation-tools/32f411ediscovery.html)

## Hardware

The STM32F411E-DISC0 Discovery board contains the following components:

* STM32F411VET6 in LQFP100 package
* ARM® 32-bit Cortex® -M4 CPU with FPU
* 100 MHz max CPU frequency
* VDD from 1.7 V to 3.6 V
* 512 KB Flash
* 128 KB SRAM
* GPIO with external interrupt capability
* 1x12-bit, 2.4 MSPS ADC with 16 channels
* DMA Controller
* Up to 11 Timers (six 16-bit, two 32-bit, two watchdog timers and a SysTick timer)
* USART/UART (3)
* I2C (3)
* SPI/I2S (5)
* SDIO
* USB 2.0 full-speed device/host/OTG controller with on-chip PHY
* CRC calculation unit
* 96-bit unique ID
* RTC

More information about **STM32F411VE** can be found here:

* [STM32F411VE website](https://www.st.com/en/microcontrollers-microprocessors/stm32f411ve.html)
* [STM32F411x reference manual](https://www.st.com/resource/en/reference_manual/dm00119316-stm32f411xc-e-advanced-arm-based-32-bit-mcus-stmicroelectronics.pdf)

## Hardware and firmware features

There are 5 GPIO controllers on the discovery board. The board's pin configuration is in its [board header](https://github.com/nanoframework/nf-Community-Targets/blob/main/ChibiOS/ST_STM32F411_DISCOVERY/board.h).

The [target configuration](https://github.com/nanoframework/nf-Community-Targets/blob/main/ChibiOS/ST_STM32F411_DISCOVERY/defconfig) enables GPIO, ADC, I2C, PWM, SPI and serial APIs. Its current source configures:

* USART1 for the managed serial API; USART2 is reserved for the wire protocol.
* I2C1, I2C3
* SPI1, SPI2
* Five external ADC channels, plus internal sensor, reference and battery channels.

The board also has a user button, four user LEDs, gyroscope, accelerometer/magnetometer, microphone and audio DAC. These are **hardware features**, not a guarantee of corresponding managed drivers in every firmware image. The current native configuration disables I2S; in particular, the presence of the audio DAC does not establish a managed audio API.

On-board devices share I2C1, SPI1 and I2S3 wiring. Check the schematic and the target configuration before reusing those pins; I2C3 and SPI2 are also configured. A sensor may require a separate managed driver.

For more details on what pins the on board sensors can be addressed please refer to the board's [user manual](https://www.st.com/resource/en/user_manual/dm00148985-discovery-kit-with-stm32f411ve-mcu-stmicroelectronics.pdf) and the previous mentioned [header file](https://github.com/nanoframework/nf-Community-Targets/blob/main/ChibiOS/ST_STM32F411_DISCOVERY/board.h) or the corresponding configuration file in the board's root folder.

## MCU Clock usage

On this board there is no LSE (Low Speed External) XTal fitted. When looking at the board's picture you'll see that there is no X3 (right side and above the main MCU). In case an LSE is soldered do not forget to reflect that in the mcuconf.h files.

## Serial port

There is no VCP support for the on board ST-Link/V2. That's why a seperate UART-2-USB adapter/converter has to be connected in order to communicate with Visual Studio. This is done thru nanoFramework's wire protocol which is assigned to USART2. Pins PA2, PA3 and a GND pin are needed to establish a serial connection between the discovery board and Visual Studio.

## Managed helpers

Checkout the [C# managed helpers](https://github.com/nanoframework/nf-Community-Targets/tree/main/ChibiOS/ST_STM32F411_DISCOVERY/managed_helpers) available for this board.
