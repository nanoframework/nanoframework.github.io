# Espressif ESP32-C3 Series

Choose an image for the **ESP32-C3**, not another ESP32 family. Current generic targets include `ESP32_C3` and the smaller `ESP32_C3_MIN` (without BLE, UI, touch or display support). Check the board's flash capacity, connection method and the selected image's requirements before flashing; these names do not guarantee compatibility with every C3 board.

For hardware GPIOs, firmware defaults and USB pin conflicts, see the [ESP32 family pinout guide](../esp32/esp32-family-pinouts.md).

Use [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher#esp32-usage-examples) to inspect the device and available targets. Check Espressif's [chip revision guidance](https://docs.espressif.com/projects/esp-chip-errata/en/latest/esp32c3/01-chip-identification/index.html) and the [firmware inventory](https://github.com/nanoframework/nf-interpreter#esp32-risc-v-boards) rather than assuming old REV2/REV3 image names apply to every release.

You can check Espressif [Product Selector](https://products.espressif.com/#/product-selector?names=&filter={%22Series%22:[%22ESP32-C3%22]}) for details on all the existing variants, chips, modules and respective development kits.

## ESP32-C3-DevKitM-1

![ ESP32-C3-DevKitM-1](../../images/reference-targets/esp32-c3-devkitm-1-v1.png)

[ESP32-C3-DevKitM-1 Product page](https://docs.espressif.com/projects/esp-idf/en/latest/esp32c3/hw-reference/esp32c3/user-guide-devkitm-1.html)

## ESP32-C3-DevKitC-02

![ESP32-C3-DevKitC-02](../../images/reference-targets/esp32-c3-devkitc-02-v1.png)

[ESP32-C3-DevKitC-02 Product page](https://docs.espressif.com/projects/esp-idf/en/latest/esp32c3/hw-reference/esp32c3/user-guide-devkitc-02.html)

## Seeed Studio XIAO ESP32C3

![Seeed Studio XIAO ESP32C3](../../images/reference-targets/xiao_esp32c3.jpg)

[Seeed Studio XIAO ESP32C3 Product page](https://www.seeedstudio.com/Seeed-XIAO-ESP32C3-p-5431.html)

## Firmware images (ready to deploy)

| Target        | Firmware                                                                                                                                                                                                                                                                        |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ESP32_C3 | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_C3/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_C3/latest/) |
| ESP32_C3_MIN | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_C3_MIN/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_C3_MIN/latest/) |
| XIAO_ESP32C3  | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/XIAO_ESP32C3/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/XIAO_ESP32C3/latest/)   |

`XIAO_ESP32C3` is a board-specific package; check its available version and configuration before choosing it instead of a current generic image.
