# Where to buy devices for .NET nanoFramework

These boards are examples for getting started with .NET **nanoFramework**. Firmware support is specific to the board, MCU, memory configuration and sometimes the board revision. Confirm the exact firmware target in the [current firmware inventory](https://github.com/nanoframework/nf-interpreter#net-nanoframework-interpreter-for-reference-boards) and follow its linked board page before buying or flashing.

The links below point to manufacturers, their product information or their store pages. They are not endorsements, and stock, revisions and prices vary by region. A board's advertised hardware features do not guarantee that each feature is exposed by its nanoFramework firmware.

## Good boards to start with

| Board | Firmware target | Why consider it | Product and purchase information |
| --- | --- | --- | --- |
| Raspberry Pi Pico 2 | `PICO2_RP2350` | Low-cost, breadboard-friendly board without wireless; a good first board for GPIO and common wired peripherals. | [Raspberry Pi Pico 2](https://www.raspberrypi.com/products/raspberry-pi-pico-2/?variant=pico-2) |
| Raspberry Pi Pico 2 W | `PICO2_RP2350_W` | Pico 2 with Wi-Fi. The firmware does not expose Bluetooth just because the board has Bluetooth hardware. | [Raspberry Pi Pico 2 W](https://www.raspberrypi.com/products/raspberry-pi-pico-2/?variant=pico-2-w) |
| Espressif ESP32-C3-DevKitM-1 | `ESP32_C3` | Compact, inexpensive Wi-Fi development board with USB and accessible pins. Check board revision and image requirements. | [Espressif product page and distributors](https://www.espressif.com/en/dev-board/esp32-c3-devkitm-1-en) |
| ST NUCLEO-F091RC | `ST_NUCLEO64_F091RC` | A straightforward STM32 board with an onboard ST-LINK debugger/programmer and expansion headers. | [ST product page](https://www.st.com/en/evaluation-tools/nucleo-f091rc.html) · [ST online store](https://estore.st.com/en/nucleo-f091rc-cpn.html) |
| Seeed Studio XIAO ESP32C3 | `XIAO_ESP32C3` | Very small Wi-Fi board with a board-specific firmware package. Compact size may make breadboarding and wiring less convenient. | [Seeed Studio product page](https://www.seeedstudio.com/Seeed-XIAO-ESP32C3-p-5431.html) |

For board-specific setup, pinouts and flashing notes, see the [Pico and Pico 2 guide](../rpipico/rp2040-rp2350.md), [ESP32-C3 guide](../reference-targets/esp32-c3.md), or [NUCLEO-F091RC guide](../reference-targets/st-nucleo64-f091rc.md). For basic prototyping, also consider a data-capable USB cable, compatible headers, a breadboard, jumper wires and 3.3 V-compatible peripherals.

## Integrated boards

These boards include displays, buttons, sensors or other peripherals. Their firmware targets are board-specific; similar-looking models may use different chips or need different firmware.

| Board | Firmware target | Notes | Product and purchase information |
| --- | --- | --- | --- |
| M5Stack Core | `M5Core` | Original ESP32 board with an integrated display and peripherals. | [M5Stack Core documentation](https://docs.m5stack.com/en/core/gray) · [M5Stack Core products](https://shop.m5stack.com/collections/m5-controllers/CORE) |
| M5Stack Core2 | `M5Core2` | Original ESP32 board with touchscreen and additional peripherals. | [M5Stack Core2 documentation](https://docs.m5stack.com/en/core/Core2) · [M5Stack Core products](https://shop.m5stack.com/collections/m5-controllers/CORE) |
| M5Stack StickC | `M5StickC` | Compact original ESP32 board with display and sensors. | [M5Stack StickC documentation](https://docs.m5stack.com/en/core/m5stickc) · [M5Stack Stick products](https://shop.m5stack.com/collections/m5-controllers/STICK) |
| M5Stack StickC Plus | `M5StickCPlus` | Similar form factor to StickC, but with a different display configuration and firmware target. | [M5Stack StickC Plus documentation](https://docs.m5stack.com/en/core/StickC-Plus) · [M5Stack Stick products](https://shop.m5stack.com/collections/m5-controllers/STICK) |
| M5Stack AtomS3 | `AtomS3` | ESP32-S3-based compact board. Do not select an original ESP32 image for it. | [M5Stack AtomS3 documentation](https://docs.m5stack.com/en/core/AtomS3) · [M5Stack Atom products](https://shop.m5stack.com/collections/m5-controllers/ATOM) |

Check the exact model and current stock with M5Stack; product availability changes. See the [M5Stack target notes](../reference-targets/esp32.md#m5stack-board-targets) for target configuration details.

## Other supported boards

These are supported options for particular projects, but may be larger, more expensive or require more setup than the boards above.

| Board | Firmware target | Product and purchase information |
| --- | --- | --- |
| ST STM32F429I Discovery | Depends on board revision; see the [revision guide](../reference-targets/stm32f429i-discovery.md). | [ST product page](https://www.st.com/en/evaluation-tools/32f429idiscovery.html) |
| ST STM32H735G-DK Discovery | `ST_STM32H735_DISCOVERY` | [ST product page](https://www.st.com/en/evaluation-tools/stm32h735g-dk.html) |
| TI CC3220SF LaunchPad | `TI_CC3220SF_LAUNCHXL` | [TI product page](https://www.ti.com/tool/CC3220SF-LAUNCHXL) |
| TI CC1352R1 LaunchPad | `TI_CC1352R1_LAUNCHXL_868` or `TI_CC1352R1_LAUNCHXL_915`; choose the target that matches the board's radio-frequency variant. | [TI product page](https://www.ti.com/tool/LAUNCHXL-CC1352R1) |
| NXP i.MX RT1060 EVK | `NXP_MIMXRT1060_EVK` | [NXP product page](https://www.nxp.com/design/development-boards/i.mx-evaluation-and-development-boards/mimxrt1060-evk-i.mx-rt1060-evaluation-kit:MIMXRT1060-EVK) |

The [reference target board index](../reference-targets/index.md) and [community target boards](../community-targets/index.md) list more devices. Community firmware and support may be maintained by board owners rather than the core team.

## Before you order

- Check the exact manufacturer part number and board revision. A chip or module name alone is not enough to identify a compatible board.
- Confirm that the current firmware inventory lists the matching target and that a firmware package is available for your device.
- Review the board-specific guide for programming/debug interfaces, required drivers, memory variants and known limitations.
- Check electrical levels and pin assignments before connecting peripherals. Many boards use 3.3 V GPIO; a pinout in a chip datasheet does not necessarily match the board header or the managed API mapping.
- For wireless or security-dependent projects, confirm that the selected firmware supports the required protocol. Hardware support alone does not ensure nanoFramework support.
- If local distributors are more convenient, use the manufacturer page to find authorized sellers. Availability and prices change over time.

For help choosing or validating another board, contributions to this page are welcome. Please include the manufacturer part number, matching firmware target and a product or distributor link.
