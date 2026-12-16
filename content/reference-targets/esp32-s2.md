# Espressif ESP32-S2 Series

`ESP32_S2` is the current generic ESP32-S2 image; `ESP32_S2_CAM` is a camera-oriented variant. Select an image for the exact chip and board, checking flash capacity, transport, camera or display wiring, and the published target configuration. USB CDC wiring alone does not establish that an image fits every S2 board.

See the [ESP32 family pinout guide](../esp32/esp32-family-pinouts.md) for S2 GPIOs and current ADC/DAC mapping discrepancies.

Older packages named [`FEATHER_S2`](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/FEATHER_S2/latest/) and [`KALUGA_1`](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/KALUGA_1/latest/) were used for particular boards. Do not assume their display or peripheral configuration is present in `ESP32_S2`; verify any board-specific requirements against the selected firmware and [current inventory](https://github.com/nanoframework/nf-interpreter#esp32_s2-and-esp32_s3-boards). The mapping of the Kaluga display configuration to current images has not been verified.

You can check Espressif [Product Selector](https://products.espressif.com/#/product-selector?names=&filter={%22Series%22:[%22ESP32-S2%22]}) for details on all the existing variants, chips, modules and respective development kits.

## FeatherS2

![FeatherS2](../../images/reference-targets/feathers2.jpg)

[FeatherS2 Product page](https://feathers2.io/)

## TinyS2

![TinyS2](../../images/reference-targets/TinyS2.jpg)

[TinyS2 Product page](https://unexpectedmaker.com/tinys2/)

## ESP32-S2-Kaluga-1 Kit

![ESP32-S2-Kaluga-1 Kit](../../images/reference-targets/esp32-s2-kaluga-1-kit.png)

[ESP32-S2-Kaluga-1 Kit Product page](https://docs.espressif.com/projects/esp-idf/en/latest/esp32s2/hw-reference/esp32s2/user-guide-esp32-s2-kaluga-1-kit.html)

## Firmware images (ready to deploy)

| Target     | Firmware                                                                                                                                                                                                                                                                  |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ESP32_S2 | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_S2/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_S2/latest/) |
| ESP32_S2_CAM | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_S2_CAM/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_S2_CAM/latest/) |

:warning: To update FeatherS2 and TinyS2 with [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher) the boards need to put in **download mode** by holding [BOOT], clicking [RESET] and then releasing [BOOT].
