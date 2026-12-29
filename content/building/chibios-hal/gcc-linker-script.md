# GCC linker script for ChibiOS boards

## About this document

This document describes the GCC linker script for .NET **nanoFramework** boards using ChibiOS HAL/PAL and some explanations on how to customize and adapt it to a new target board.

## Linker script file naming

To make it very clear on what file belongs to what image, the linker script files names carry a suffix of '_booter' for the nanoBooter and '_CLR' for the nanoCLR.

These linker scripts are used by the linker at the link stage and are added to the build on the CMakeLists.txt global to a target board.

When adding a new target board make sure that you set each linker script file to the appropriate target (in CMake, that is).

It's also recommended that each linker script file is located in the respective nanoBooter or nanoCLR folder (these being inside a target board folder, that is).

## Configurations for nanoBooter link script

The nanoBooter image is located at the default boot address of the target Soc/MCU.

It's recommended that that the region length is set to match the FLASH space reserved for the nanoBooter. This adds an extra check because when the build and link occurs, if the image is too large to fit that space an error is generated and corrective actions can be taken.

To illustrate this, look at the non-debug linker script for `ST_NUCLEO64_F091RC`: [`STM32F091xC_booter.ld`](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_NUCLEO64_F091RC/nanoBooter/STM32F091xC_booter.ld). The target also has separate debug linker scripts.

The `flash0` region starts at 0x08000000 and reserves 12 KiB for nanoBooter in this example.

## Configurations for nanoCLR link script

The nanoCLR image is located at the designated address of the available FLASH space, typically right after the space reserved for the nanoBooter.

It's recommended that that the region length is set to match the FLASH space reserved for the nanoCLR. This adds an extra check because when the build and link occurs, if the image is too large to fit that space an error is generated and corrective actions can be taken.

For the same board, see the non-debug [`STM32F091xC_CLR.ld`](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_NUCLEO64_F091RC/nanoCLR/STM32F091xC_CLR.ld).

The `flash` region configuration depends on two factors: the space reserved for nanoBooter image and the space reserved for application deployment.
In this example nanoCLR starts at 0x08003000 and has a maximum size of `256k - 12k - 68k`, reserving 12 KiB for nanoBooter and 68 KiB for application deployment.

In this example the vector table is copied to RAM, so `ram0` starts after its reserved space at 0x200000C0. Its length is `32k - 0xC0 - 48`, also reserving 48 bytes at the end of RAM.

### Tips

- When designing the address map make sure that the address region boundaries **match the FLASH memory blocks**. This is very important in order to be able to perform image updates. This is valid for nanoBooter, nanoCLR and application deployment.

- The link script accepts several number format. Use the one that is convenient for what you are specifying.
Follow some examples. For an absolute address (such as the start of a FLASH block) use the hexadecimal notation like in 0x08000000. When specifying the size of a region use the _k_ and _M_ suffixes, like 16k for a block of 16384 bytes, or 1M. This makes it much easier to copy/paste from the device data sheet.

- It's OK to use mathematical expressions. For example, when setting the available space for the nanoCLR image don't bother with doing the math, just put there 1M - 16k.
