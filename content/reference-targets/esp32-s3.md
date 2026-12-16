# Espressif ESP32-S3 Series

See the [ESP32 family pinout guide](../esp32/esp32-family-pinouts.md) for S3 hardware GPIOs, firmware defaults and memory/USB pin conflicts.

Choose an image matching the board's **PSRAM interface**, flash capacity and peripheral wiring; GPIO19/20 USB CDC connectivity alone is not sufficient. Current targets include:

- `ESP32_S3_QUAD`: quad PSRAM, display and BLE support.
- `ESP32_S3_OCTAL`: octal PSRAM, display and BLE support.
- `ESP32_S3_MIN`: minimal image with quad PSRAM support, without BLE, UI, touch or display.
- `ESP32_S3_QUAD_CAM` and `ESP32_S3_OCTAL_CAM`: camera variants for the corresponding PSRAM interface.

The board-specific `AtomS3` target is listed alongside the other [M5Stack targets](esp32.md#m5stack-board-targets). Select the image for the actual board rather than assuming a generic S3 image has the same peripheral configuration.

Check the board/module specifications and the [firmware inventory](https://github.com/nanoframework/nf-interpreter#esp32_s2-and-esp32_s3-boards), including image requirements when the board has no PSRAM. [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher#esp32-usage-examples) cannot automatically determine the S3 PSRAM type: its automatic choice defaults to OCTAL (QUAD for early silicon revisions). Explicitly select the correct target when necessary; do not assume automatic selection matches the board.

The current source configurations for MIN, QUAD and OCTAL use a [4 MB partition layout](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ESP32/_IDF/esp32s3/partitions_nanoclr_4mb.csv) and set `CONFIG_SPIRAM_IGNORE_NOTFOUND`. This permits startup without detected PSRAM in those configurations, but does not guarantee that memory-intensive features or every released image work without it. Verify the selected release and board.

You can check Espressif [Product Selector](https://products.espressif.com/#/product-selector?names=&filter=%7B%22Series%22%3A%5B%22ESP32-S3%22%5D%7D) for details on all the existing variants, chips, modules and respective development kits.

## ESP32-S3 Modules

![ESP32-S3-WROOM-1](../../images/reference-targets/ESP32-S3-WROOM-1.png)

[ESP32-S3 Modules List](https://www.espressif.com/en/products/modules?id=ESP32-S3)

## ESP32-S3 Dev Kits

![ESP32-S3-DevKitC](../../images/reference-targets/esp32-s3-devkitc.png)

[ESP32-S3 Dev Kits List](https://www.espressif.com/en/products/devkits?id=ESP32-S3)

## Unexpected Maker S3 boards

![FeatherS3](../../images/reference-targets/feathers3.jpg)

[Unexpected Maker ESP32-S3 Product page](https://esp32s3.com/)

## Firmware images (ready to deploy)

| Target       | Firmware                                                                                                                                                                                                                                                                      |
| ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ESP32_S3_QUAD | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_S3_QUAD/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_S3_QUAD/latest/) |
| ESP32_S3_OCTAL | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_S3_OCTAL/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_S3_OCTAL/latest/) |
| ESP32_S3_MIN | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_S3_MIN/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_S3_MIN/latest/) |
| ESP32_S3_QUAD_CAM | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_S3_QUAD_CAM/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_S3_QUAD_CAM/latest/) |
| ESP32_S3_OCTAL_CAM | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_S3_OCTAL_CAM/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_S3_OCTAL_CAM/latest/) |

:warning: In order to update most of the S3 boards with [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher) the board needs to be put in **download mode** by holding [BOOT], clicking [RESET] and then releasing [BOOT]. In doubt please check the instructions from the respective manufacturer.
