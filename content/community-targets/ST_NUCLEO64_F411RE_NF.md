# ST Nucleo 64 F411RE NF

-----

[![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images-community-targets/raw/ST_NUCLEO64_F411RE_NF/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images-community-targets/packages/detail/raw/ST_NUCLEO64_F411RE_NF/latest/)

The board used in this community contribution is the NUCLEO-F411RE from ST. Further information is in user manual UM1724 and on the [ST product page](https://www.st.com/en/evaluation-tools/nucleo-f411re.html). The board used here is revision C, as shown on the board's lower backside sticker. The board MB1136 C-02 is configured to use ST-LINK MCO as clock input for HSE so we have an HSE of 8 MHz. Plus X2 is mounted we do have an LSE as well. This is reflected in the mcuconf.h in both nanoBooter and nanoCLR paths. If it is chosen to activate LSE as this is a more accurate clock for RTC then board.h file needs to be adjusted accordingly to use 32768 frequency for LSE.

Serial port 2 (USART2) is used to communicate thru the ST-Link connector, so only one Mini-USB cable is used to start the nanoFramework adventure.

The nanoFramework firmware can be flashed using the nanoFramework Firmware Flasher (nanoff) in the package manager console. If you are not familiar with nanoff look on <https://github.com/nanoframework/nanoFirmwareFlasher> for more info.

For manual flashing, use [STM32CubeProgrammer](https://www.st.com/en/development-tools/stm32cubeprog.html). The older [ST-LINK Utility](https://www.st.com/en/development-tools/stsw-link004.html) is not recommended for new designs; its Printf via SWO viewer can still be used with existing installations. Set the frequency to match `mcuconf.h` (96000000 in this configuration) and stimulus port to 0. If the board does not appear, reset or power-cycle it and try again.

In Visual Studio and with nanoFramework extension being installed, open the Device Explorer window and the board should be visible. Select the board and press the Device Capability button. The board specifics should be visible in the output window.

Now you can start your adventure in the nanoFramework world and use one of the samples and adjust to the board specific features. Try to make a sample of yourself and publish it, for example, on [Hackster.IO](https://www.hackster.io) to show your achievement.

For your convenience listed below are the features currently set and on what pins they can be found to help you out for an easy start.

## Arduino header pins

* D0, D1 can not be used as serial connection is used for nanoFramework communication. Plus the required solder bridges are not fitted by default.

* D2 - D10 can be used for an intermix of GPIO and PWM
* D11 - D13 are setup and configured for SPI1 however the on board LED (LD2) is connected to D13 as well and might be of influence. In that case solder bridge SB21 needs to be removed.
* D14 = I2C1 SDA
* D15 = I2C1 SCL
The [target ADC configuration](https://github.com/nanoframework/nf-Community-Targets/blob/main/ChibiOS/ST_NUCLEO64_F411RE_NF/target_system_device_adc_config.cpp) maps the analog pins as follows. The managed index is the value passed to `AdcController.OpenChannel`, not the STM32 hardware input number.

| Arduino pin | MCU pin | STM32 ADC input | Managed index |
| --- | --- | --- | --- |
| A0 | PA0 | ADC1 IN0 | 0 |
| A1 | PA1 | ADC1 IN1 | 1 |
| A2 | PA4 | ADC1 IN4 | 2 |
| A3 | PB0 | ADC1 IN8 | 3 |
| A4 | PC1 | ADC1 IN11 | 4 |
| A5 | PC0 | ADC1 IN10 | 5 |

## Connector CN7

* 1 = SPI3 SCK
* 2 = SPI3 MISO
* 3 = SPI3 MOSI
* 17 = USART1 TX
* 21 = USART1 RX

## Connector CN10

* 12 = USART6 RX
* 14 = USART6 TX
* 26 = SPI2 MOSI
* 28 = SPI2 MISO
* 30 = SPI2 SCK

**NOTE: This configuration was successfully tested on a NUCLEO64_F411RE board.**

## Managed helpers

Checkout the [C# managed helpers](https://github.com/nanoframework/nf-Community-Targets/tree/main/ChibiOS/ST_NUCLEO64_F411RE_NF/managed_helpers) available for this board.
