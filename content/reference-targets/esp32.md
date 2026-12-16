# Espressif ESP32 Series

This page covers the **original ESP32** SoC. For [ESP32-S2](esp32-s2.md), [ESP32-S3](esp32-s3.md) or [ESP32-C3](esp32-c3.md) devices, use the matching family guide instead. Select a target using the actual chip, silicon revision, flash capacity, PSRAM, board wiring and required features; a module or kit name alone does not guarantee compatibility.

- `ESP32_PSRAM_REV0` is a baseline image with PSRAM support; nanoff documents it for original-ESP32 variants with or without PSRAM.
- `ESP32_REV0` is a baseline image without the PSRAM-specific target configuration; `ESP32_BLE_REV0` adds BLE.
- `ESP32_PSRAM_REV3` targets revision 3 original-ESP32 chips with PSRAM support.
- `ESP32_PICO` targets compatible ESP32-PICO boards, including the original ESP32-PICO-KIT and original M5Stack ATOM.
- `ESP32_LILYGO` targets a specific LilyGO Ethernet board configuration, not every LilyGO board.
- `ESP_WROVER_KIT` is an older WROVER-KIT-specific package with display support; check its availability and board wiring.

These are examples, not a universal compatibility list. Check the [current target inventory](https://github.com/nanoframework/nf-interpreter#esp32-modules-and-boards) and [nanoff selection guidance](https://github.com/nanoframework/nanoFirmwareFlasher#esp32-usage-examples) for current images and requirements.

You can check Espressif [Product Selector](https://products.espressif.com/#/product-selector?names=&filter={%22Series%22:[%22ESP32%22]}) for details on all the existing variants, chips, modules and respective development kits.

> **Revision:** nanoff reports the detected silicon revision. A compatible baseline REV0 image can run on later original-ESP32 silicon, but a REV3 image must not be assumed to run on earlier revisions. Check the image's requirements and Espressif's [chip revision documentation](https://docs.espressif.com/projects/esp-chip-errata/en/latest/esp32/_tags/tagsindex.html).

All other images are built with variations of those images. There are variants then exist with or without BLE, with or without screen drivers, etc.

![esp32-devkitc](../../images/reference-targets/esp32-devkitc.jpg)

[ESP32-DevKitC Product page](https://www.espressif.com/en/products/hardware/esp32-devkitc/overview)

![esp32-wrover-kit](../../images/reference-targets/esp32-wrover-kit.jpg)

[ESP32-WROVER-KIT Product page](https://www.espressif.com/en/products/hardware/esp-wrover-kit/overview)

M5Stack products use different SoCs: some original models use the original ESP32, while newer models such as [AtomS3](https://docs.m5stack.com/en/core/AtomS3) use ESP32-S3. Check the exact model in [M5Stack's documentation](https://docs.m5stack.com/en/products?id=core) and select the corresponding SoC and board target.

![M5 Stack](../../images/reference-targets/m5stack.jpg)

![M5 Stick](../../images/reference-targets/m5stick.jpg)

![ATOM](../../images/reference-targets/m5stack_atom.jpg)

## Firmware images (ready to deploy)

| Target           | Firmware                                                                                                                                                                                                                                                                              |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ESP32_PSRAM_REV0 | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_PSRAM_REV0/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_PSRAM_REV0/latest/) |
| ESP32_REV0       | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_REV0/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_REV0/latest/)             |
| ESP32_BLE_REV0   | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_BLE_REV0/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_BLE_REV0/latest/)     |
| ESP32_PSRAM_REV3 | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_PSRAM_REV3/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_PSRAM_REV3/latest/) |
| ESP_WROVER_KIT   | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP_WROVER_KIT/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP_WROVER_KIT/latest/)     |
| ESP32_PICO       | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_PICO/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_PICO/latest/)             |
| ESP32_LILYGO     | [![Latest Version @ Cloudsmith](https://api-prd.cloudsmith.io/v1/badges/version/net-nanoframework/nanoframework-images/raw/ESP32_LILYGO/latest/x/?render=true)](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/detail/raw/ESP32_LILYGO/latest/)         |

Historically, some ESP32 packages included screen-driver names, such as the following. They are not necessarily in the current inventory; confirm the package version, display controller and wiring before using one:

- ESP32_REV0_ILI9342 (driver for M5Stack)
- ESP_WROVER_KIT (ILI9341 driver)
- ESP32_PICO_ST7735S (driver for M5Stick)
- ESP32_PICO_ST7789V (driver for M5Stick C Plus)
- ESP32_PSRAM_REV3_ILI9342
- ESP32_PSRAM_REV3_ILI9341

Current inventory also lists `ESP32_GenericDisplay_REV0` and `ESP32_PSRAM_BLE_GenericGraphic_REV3`. A generic-display image is not proof that a particular display or pinout is preconfigured.

Check the details on the ESP32 pin-out available in nanoFramework in the [ESP32 pin-out documentation](../esp32/esp32_pin_out.md).
