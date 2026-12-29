# STM NUCLEO144 F439ZI board

![STM NUCLEO144 F439ZI board](../../images/community-targets/nucleo144-f439zi.jpg)

-----

[![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images-community-targets/raw/ST_NUCLEO144_F439ZI/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images-community-targets/packages/detail/raw/ST_NUCLEO144_F439ZI/latest/)

The board used in this community contribution is the NUCLEO144 F439ZI board from STM. Further information and manuals are available on the [ST product page](https://www.st.com/en/evaluation-tools/nucleo-f439zi.html).

Some basic information abstracted from ST:

- STM32 microcontroller in LQFP144 package
- External SMPS to generate Vcore logic supply (only available on '-P' suffixed boards)
- Ethernet compliant with IEEE-802.3-2002 (depending on STM32 support)
- USB OTG or full-speed device (depending on STM32 support)
- 3 user LEDs
- User and reset push-buttons
- 32.768 kHz crystal oscillator
- Board connectors:
  - USB with Micro-AB
  - SWD
  - Ethernet RJ45 (depending on STM32 support)
  - ST Zio connector including Arduino™ Uno V3
  - ST morpho
- Flexible power-supply options: ST-LINK USB VBUS or external sources
- On-board ST-LINK/V2-1 debugger/programmer with USB re-enumeration capability: mass storage, virtual COM port and debug port

## Flashing and debugging

This board has two micro USB connectors. One is exposing the embedded ST-Link interface that is used for flashing the nanoFramework firmware and for performing debugging on the nanoCLR code. The second is used to connect the device with Visual Studio allowing to deploy and debug your C# managed applications.

## Floating point

The current [community target defconfig](https://github.com/nanoframework/nf-Community-Targets/blob/main/ChibiOS/ST_NUCLEO144_F439ZI/defconfig) does not enable `System.Math`. Check the configuration of the exact firmware image before relying on its math APIs or floating-point support.

## Managed helpers

Checkout the [C# managed helpers](https://github.com/nanoframework/nf-Community-Targets/tree/main/ChibiOS/ST_NUCLEO144_F439ZI/managed_helpers) available for this board.
