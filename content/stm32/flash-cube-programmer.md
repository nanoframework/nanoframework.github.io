# How To Flash a target using STM32 Cube Programmer

This guide explains how to manually flash firmware using [STM32CubeProgrammer](https://www.st.com/en/development-tools/stm32cubeprog.html).

The procedure programs nanoBooter and nanoCLR into user flash; it does not replace ST's factory system-memory ROM bootloader. Depending on the target, working bootloader and connection, later updates may also be possible with [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher).

## Install the tool

1. Download the appropriate [STM32 Cube Programmer](https://www.st.com/en/development-tools/stm32cubeprog.html) from ST web site and install it in your development machine.

## Flash a JTAG connected board

There are two images to be flashed in the target, one for nanoBooter and another one for nanoCLR.

1. Download a ZIP file for the exact board and revision from the [firmware for reference boards](https://github.com/nanoframework/Home#firmware-for-reference-boards). Unzip the package.

1. Connect the target board to your PC using an USB cable. Note that on most ST development boards there are two micro USB connectors. To follow this guide you'll want to use the one that's providing the JTAG connection through the ST-Link debugger. In doubt, check the PCB for the correct one or the board schematic.

1. Launch the STM32 Cube Programmer that you've just installed and connect to the ST board.

1. Select **ST-LINK** in the interface options and the appropriate SWD or JTAG settings for your probe and board.
    >![USB interface](../../images/stm32/stm32-cube-programmer-select-stlink.jpg)

1. Navigate to the "Erasing and Programming" view.
    >![Erasing and Programming](../../images/stm32/stm32-cube-programmer-programing-menu.jpg)

1. Before programming, choose an erase strategy. A full-chip erase erases all user flash, including existing firmware and stored data, so back up data first and confirm the target and erase scope. If you skip the full-chip erase, explicitly erase every flash sector containing addresses used by either `nanoBooter.hex` or `nanoCLR.hex`. Use the selected target's flash layout and the HEX address ranges to identify the affected sectors, erase them before programming either image, and back up any data stored in them. The "Skip flash erase before programming" check box only skips automatic erasure; it does not erase sectors.
    >![Full chip erase](../../images/stm32/stm32-cube-programmer-full-chip-erase.jpg)

1. Load the `nanoBooter.hex` file from the package by clicking the "Browse" button. Make sure you tick the "Run after programming" and "Skip flash erase before programming" check boxes and hit "Start Program..." button. After the upload completes, the MCU is reset and the nanoBooter image runs. You can check the success of the operation watching for a slow blink pattern on the LED. Congratulations, you now have a board running nanoFramework's booter!
    >![STM32CubeProgrammer load nanobooter](../../images/stm32/stm32-cube-programmer-load-nanobooter.png)

1. Next, load the `nanoCLR.hex` file from the extracted package folder by clicking the "Browse" button. Make sure you tick the "Run after programming" and "Skip flash erase before programming" check boxes and hit "Start Program..." button. After the upload completes, the MCU is reset and the nanoCLR image will run. This time and if all goes as expected, there will be no LED blinking. You can check if the board is properly running .NET **nanoFramework** by looking into the Device Explorer window in VS. You may have to click the "Rescan nanoDevices" button (the magnifying glass icon).

## Flash a DFU connected board

1. Put your device in bootloader mode. This can be accomplished by pressing a certain combination of buttons. It depends on the particular hardware that you are using.

1. Launch the STM32 Cube Programmer that you've just installed and connect to the ST board.

1. Select "USB" in the interface options.
    >![USB interface](../../images/stm32/stm32-cube-programmer-select-usb.jpg)

1. Load the `nnnn.dfu` file by clicking the "Browse" button. Make sure you tick the "Run after programming" check box and hit "Start Program..." button. After the upload completes, the MCU is reset and the nanoCLR image runs.You can check if the board is properly running .NET **nanoFramework** by looking into the Device Explorer window in VS. You may have to click the "Rescan nanoDevices" button (the magnifying glass icon).
