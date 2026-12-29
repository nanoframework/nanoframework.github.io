# ST B-L475E-IOT01A Discovery kit

The [B-L475E-IOT01A](https://www.st.com/en/evaluation-tools/b-l475e-iot01a.html) is an STM32L475VG-based IoT Discovery kit with an onboard Inventek Wi-Fi module. The nanoFramework firmware target is `ST_B_L475E_IOT01A`.

## Firmware and connection

Find stable and preview packages in the [firmware inventory](https://github.com/nanoframework/nf-interpreter#stm32-boards-and-chip-based). Connect the board's ST-LINK interface and, after checking the target and installed [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher) version, use the STM32 JTAG update workflow:

```console
nanoff --update --target ST_B_L475E_IOT01A --jtag
```

After flashing and resetting, check that the device appears in the development environment. The current [serial configuration](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_B_L475E_IOT01A/common/serialcfg.h) uses USART1 for the wire protocol. See the [STM32 build guide](../building/build-stm32.md) for source builds.

## Wi-Fi and limitations

The [default target configuration](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_B_L475E_IOT01A/defconfig) enables networking and Wi-Fi, GPIO, I2C, SPI and serial APIs; ADC, DAC and PWM are not enabled by default.

> [!WARNING]
>
> The current target's Wi-Fi implementation does **not** support TLS or HTTPS. It uses the onboard module for plain sockets; do not send credentials, sensitive data or other traffic requiring confidentiality over an unencrypted connection. See the [target README](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_B_L475E_IOT01A/README.md) for details.

Hardware capabilities and sensors do not guarantee managed API support. Check the selected firmware, [target sources](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/ST_B_L475E_IOT01A) and board schematic before wiring or using peripherals.
