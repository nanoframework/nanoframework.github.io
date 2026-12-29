# ST Nucleo F412ZG

![F12ZG](https://www.st.com/bin/ecommerce/api/image.PF262641.en.feature-description-include-personalized-no-cpn-medium.jpg)

-----

[![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images-community-targets/raw/ST_NUCLEO144_F412ZG_NF/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images-community-targets/packages/detail/raw/ST_NUCLEO144_F412ZG_NF/latest/)

The board used in this community contribution is the NUCLEO144_F412ZG board from ST. See the [ST product page](https://www.st.com/en/evaluation-tools/nucleo-f412zg.html) for board information and manuals.

Some basic information abstracted from ST:

- STM32F412ZGT6 100MHz Cortex-M4F core microcontroller with 1MB Flash memory, 256KB SRAM
- Adaptive real-time accelerator (ART Accelerator™) allowing 0-wait state execution from Flash memory
- Full access to all GPIO with ST Zio connector (Arduino Uno v3 connectivity support)
- ST morpho extension pin headers for access to all GPIO
- ST-LINK/V2-1 debugger/programmer with SWD connector
- Up to 17 serial communication interfaces: USART, IrDA, I²C, SPI, LIN, CAN, USB, I²S, SDIO
- Flexible board power supply
- USB OTG or FS Device with micro-AB connector
- True random number generator
- CRC calculation unit
- RTC with subsecond accuracy and hardware calendar
- 96-bit unique ID
- Three user LEDs, plus separate power and ST-LINK communication indicators
- User and Reset pushbuttons
- 32.768 KHz crystal oscillator

Since the board has two MicroUSB connectors so you can use one for flashing the nanoFramework firmware and use for debugging purposes on the ST Link side and the other for a connection that can be used against VS to be recognized as a nanoFramework device to run your C# managed application.

## Managed helpers

Checkout the [C# managed helpers](https://github.com/nanoframework/nf-Community-Targets/tree/main/ChibiOS/ST_NUCLEO144_F412ZG_NF/managed_helpers) available for this board.
