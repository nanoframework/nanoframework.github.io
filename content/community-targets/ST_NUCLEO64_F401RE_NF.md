# ST Nucleo 64 F401RE NF

![ST Nucleo 64_F401RE NF](https://www.st.com/bin/ecommerce/api/image.PF260000.en.feature-description-include-personalized-no-cpn-medium.jpg)

-----

[![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images-community-targets/raw/ST_NUCLEO64_F401RE_NF/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images-community-targets/packages/detail/raw/ST_NUCLEO64_F401RE_NF/latest/)

The board used in this community contribution is the NUCLEO64_F401RE board from ST. See the [ST product page](https://www.st.com/en/evaluation-tools/nucleo-f401re.html) and manual UM1724. The board used here is revision C (MB1136 C-02), configured to use ST-LINK MCO as the 8 MHz HSE clock; X2 is mounted for LSE. This is reflected in the nanoBooter and nanoCLR `mcuconf.h` files. If enabling LSE for RTC, adjust `board.h` accordingly. Verify the clock and wiring against the schematic of your board revision.

I prepared a custom made a 4-wire jumper to USB cable by cutting off one end (Type A part) and figuring out the required D+, D-, 5V and GND. These need to be connected as follows:

USB V5  ->  Can be ignored
USB GND ->  GND on CN7
USB D-  ->  PA11 on CN10 (outer row 7th pin from top)
USB D+  ->  PA12 on CN10 (outer row 6th pin from top)

Flash the matching image using [STM32CubeProgrammer](../stm32/flash-cube-programmer.md) or [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher). As a legacy alternative, the older STM32 ST-LINK Utility provides a Printf via SWO viewer: set the frequency to match `mcuconf.h` (84 MHz for this configuration) and stimulus port to 0, then start it. A reset may be needed. The ST-LINK Utility is not recommended for new designs; follow ST's current tool guidance.

We can now fire up Visual Studio and view the Device explorer window the board should be visible there as well. Select the board (if not done already) and hit the device capabilities button. The board specifics can than be seen in the output window.

Now you can start your adventure in the nanoFramework world and use one of the samples and adjust to the board specific features. Try to make a sample of yourself and publish it, for example, on [Hackster.IO](https://www.hackster.io) to show your achievement.

For your convenience I've listed below the features and on what pins they can be found to help you out for an easy start.

## Arduino header pins

* D0 = COM2 RX
* D1 = COM2 TX
* D2 - D9  can be used for an intermix of GPIO and PWM
* D14 = I2C1 SDA
* D15 = I2C1 SCL
* A0 - A5 for Analog signal, please be aware the MCU has only one 12-bit ADC.

## Connector CN7

* 1 = SPI3 SCK
* 2 = SPI3 MISO
* 3 = SPI3 MOSI

## Connector CN10

* 26 = SPI2 MOSI
* 28 = SPI2 MISO
* 30 = SPI2 SCK

**NOTE: This configuration was successfully tested on a NUCLEO64_F401RE board.**

## Managed helpers

Checkout the [C# managed helpers](https://github.com/nanoframework/nf-Community-Targets/tree/main/ChibiOS/ST_NUCLEO64_F401RE_NF/managed_helpers) available for this board.
