# ST STM32H735G-DK Discovery kit

The [STM32H735G-DK](https://www.st.com/en/evaluation-tools/stm32h735g-dk.html) is a Discovery kit based on the STM32H735. Its nanoFramework firmware target is `ST_STM32H735_DISCOVERY`.

## Firmware and connection

Find stable and preview packages in the [firmware inventory](https://github.com/nanoframework/nf-interpreter#stm32-boards-and-chip-based). Connect the onboard ST-LINK interface and, after checking the target and installed [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher) version, use:

```console
nanoff --update --target ST_STM32H735_DISCOVERY --jtag
```

The current target uses the onboard ST-LINK virtual COM port for the nanoFramework wire protocol. After flashing and resetting, check that the device appears in the development environment. For source builds, see the [STM32 build guide](../building/build-stm32.md).

## Target configuration

The [default configuration](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_STM32H735_DISCOVERY/defconfig) enables GPIO, ADC, DAC, I2C, PWM, SPI, serial, filesystem, networking and 1-Wire APIs. The [target README](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_STM32H735_DISCOVERY/README.md) describes the Ethernet and SD-card configuration, peripheral pins and managed ADC indexes.

The current target documentation lists graphics, CAN and external OCTOSPI NOR flash as not yet supported. Board hardware does not by itself guarantee support in every firmware release.

Some functions share pins or onboard peripherals: for example, the documented 1-Wire pin PA0 is also an ADC input, and I2C4 is shared with onboard devices. Check the board schematic and target configuration before connecting hardware or using functions together.
