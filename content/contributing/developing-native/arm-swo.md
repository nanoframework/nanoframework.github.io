# Using ARM Cortex-M Single Wire Output (SWO)

## About this document

This document describes how to use Cortex-M SWO to output data from .NET **nanoFramework**.

## Prerequisites

You'll need:

- Target board with SWO pin free _and_ configured in it's reset state (meaning not used by GPIO or any other peripheral and not configured in any alternate mode).
- If using a stock board it's also convenient to check the schematics if any hardware changes are required.
  - [STM F429I_DISCOVERY](../../../images/STM32F429I-DISCOVERY-solder-bridge-for-swo.jpg) board requires solder bridge SB9 to be soldered
  - [STM F769I-DISCO](../../../images/STM32F769I-DISCO-solder-bridge-for-swo.jpg) board requires a 0 Ohm resistor on R92 (or just soldering the pads together)
- Software capable of driving and displaying data from an SWO source. The procedure below uses the legacy [ST-LINK Utility](https://www.st.com/en/development-tools/stsw-link004.html); ST marks it as not recommended for new designs.
- For a ChibiOS target that supports SWO, enable `CONFIG_CHIBIOS_SWO_OUTPUT=y` in its defconfig or the developer-local `config/user-kconfig.conf` overlay. Reconfigure and build the target preset. See [Kconfig target configuration](../../building/kconfig-options.md#applying-developer-local-preferences).

## Outputting SWO with ST-LINK Utility

- **Step 1**: Load the target flash with a .NET **nanoFramework** image build with SWO option
- **Step 2**: On ST-Link menu choose ST-Link -> Printf via SWO viewer

![st-link-menu-print-swo](../../../images/st-link-menu-print-swo.png)

- **Step 3**: After the SWO viewer window loads, set the System clock to match the target and the Stimulus port to `0`.

![st-link-menu-print-swo](../../../images/st-link-swo-window-settings-01.png)

- **Step 4**: Click the Start button and watch the output in the main window area.

![st-link-menu-print-swo](../../../images/st-link-swo-window-after-boot-01.png)
