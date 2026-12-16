# STMicroelectronics 32F429IDISCOVERY

![stm discovery](../../images/reference-targets/stm32f429i-disco.jpg)

[Product page](https://www.st.com/en/evaluation-tools/32f429idiscovery.html)

## Features

- STM32F429ZIT6 mcu
- 2 Mbytes of internal Flash memory
- 256 Kbytes of internal RAM
- 64-Mbit (8 MiB) external SDRAM, shared between the managed heap and graphics reservations
- 2.4" QVGA TFT LCD
- Two user LEDs: LD3 (green), LD4 (red)
- Two push-buttons (user and reset)
- USB OTG with micro-AB connector
- Simple extension header exposing most of the mcu pins
- On-board ST-LINK; interface and virtual COM support vary by board revision

## Firmware images (ready to deploy)

The ready to use firmware images provided include support for the class libraries and features marked bellow.

Check the **MB1075 revision on the sticker on the underside** before selecting an image:

| Board revision | Firmware target | Deployment/debug transport |
| --- | --- | --- |
| E01 or later (STM32F429I-DISC1) | [Core `ST_STM32F429I_DISCOVERY`](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ST_STM32F429I_DISCOVERY/latest/) | ST-LINK virtual COM port connected to USART1 |
| B01, C01 or D01 | [Community `ST_STM32F429I_DISCOVERY_B01`](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images-community-targets/packages/detail/raw/ST_STM32F429I_DISCOVERY_B01/latest/) | Board's USB OTG connector, CN6, as USB CDC; ST-LINK is used for flashing |

See the [E01+ target](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/ST_STM32F429I_DISCOVERY) and [older-board target](https://github.com/nanoframework/nf-Community-Targets/tree/main/ChibiOS/ST_STM32F429I_DISCOVERY_B01) for revision-specific details. Do not select an image from the board family name alone.

The table below describes the core E01+ image, not necessarily every community firmware release.

|        Gpio        |        Spi         |        I2c         |        Pwm         | Adc |       Serial       |       Events       |        SWO         | Networking |     Large Heap     |
| :----------------: | :----------------: | :----------------: | :----------------: | :-: | :----------------: | :----------------: | :----------------: | :--------: | :----------------: |
| :heavy_check_mark: | :heavy_check_mark: | :heavy_check_mark: | :heavy_check_mark: | :heavy_check_mark: | :heavy_check_mark: | :heavy_check_mark: | :heavy_check_mark: |            | :heavy_check_mark: |

[![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ST_STM32F429I_DISCOVERY/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ST_STM32F429I_DISCOVERY/latest/)
