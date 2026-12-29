# Silicon Labs Giant Gecko SL_STK3701A

The SL_STK3701A is a Silicon Labs EFM32 Giant Gecko GG11 starter kit. Its nanoFramework target uses ThreadX; see the [target sources](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ThreadX/SiliconLabs/SL_STK3701A).

## Choose the firmware for the board revision

The [target README](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ThreadX/SiliconLabs/SL_STK3701A/README.md) identifies the revisions as follows:

| Board revision | Debug connector | Firmware target |
| --- | --- | --- |
| Rev C | USB-C | `SL_STK3701A` |
| Rev B | Micro USB | `SL_STK3701A_REVB` |

Confirm the board revision and check the [firmware inventory](https://github.com/nanoframework/nf-interpreter#silicon-labs-giant-gecko-boards) for the corresponding package. Do not select an image solely by the product family.

## Flashing and connection

Connect the onboard J-Link interface and follow the [nanoff Giant Gecko examples](https://github.com/nanoframework/nanoFirmwareFlasher#silabs-giant-gecko-usage-examples). For a rev C board, the documented update command is:

```console
nanoff --update --target SL_STK3701A
```

For rev B, select `SL_STK3701A_REVB` instead. After flashing and resetting, check that the device appears in the development environment. The target README describes setting the virtual COM port baud rate for rev C; the [rev B configuration](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ThreadX/SiliconLabs/SL_STK3701A/defconfig_REVB) specifies 115200 baud.

## Peripherals

The default configurations enable GPIO, ADC, I2C, PWM, SPI, serial and USBStream APIs. Consult the [target README](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ThreadX/SiliconLabs/SL_STK3701A/README.md) for managed channel numbers and expansion-header mappings. Some functions share pins: expansion-header PC1 is listed for both PWM and I2C, and PE11 for both ADC and SPI. Check the selected firmware and board schematic before using these functions together.
