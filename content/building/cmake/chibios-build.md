# CMake file for building ChibiOS from sources

## About this document

This document describes the purpose and workflow for the CMake configuration files to build ChibiOS from the repository sources.
Building ChibiOS from sources might be needed when debugging a .NET **nanoFramework** feature that interacts with it.

## Purpose

The purpose of the configuration files collections is to create a CMake package for ChibiOS and build it.

## Reasoning

The sources can be fetched from the configured Git repository or used directly from a local tree. Select a ChibiOS board preset; its Kconfig defconfig selects the RTOS. To use a local tree, set `CHIBIOS_SOURCE_FOLDER` in the local tools configuration or pass it to CMake. See [local RTOS sources](../rtos-source-for-build.md).

_Note: when specifying the location of a local clone make sure that the correct branch is checked out._

## Workflow

ChibiOS HAL is based on _boards_. The collection of supported boards and the respective configurations live in hal/boards directory.
.NET **nanoFramework** includes an overlay for ChibiOS where supported boards can be added, under `targets/ChibiOS/_nf-overlay/os/hal/boards`.

A .NET **nanoFramework** target can also include the ChibiOS board definitions. This is the advisable approach for OEM boards.
In this case the board.c and board.h files have to be included right in the target directory.

When configuring, CMake searches for board definition files (`board.c` and `board.h`) for `TARGET_BOARD` in this order:

1. The nanoFramework overlay: `targets/ChibiOS/_nf-overlay/os/hal/boards/<TARGET_BOARD>`.
2. The target folder: `targets/ChibiOS/<TARGET_BOARD>`.
3. Community targets: `targets-community/ChibiOS/<TARGET_BOARD>`.

For locations 2 and 3, when the folder exists but omits `board.c` or `board.h`, CMake takes the missing file from the official ChibiOS `os/hal/boards/<TARGET_BOARD>` directory. If CMake cannot find the board, configuration fails.

After successfully finding the board support, CMake checks `TARGET_SERIES` in the list of supported series to determine the series for later use. Please check [FindCHIBIOS.cmake](https://github.com/nanoframework/nf-interpreter/blob/main/CMake/Modules/FindChibiOS.cmake) for details.
The finder handles both ST and RP vendors; consult the selected target for its supported configuration.

The _FindCHIBIOS.cmake_ includes the specifics for the target series and the respective GCC options.
The file naming logic is:

- CHIBIOS_**STM32F0xx**_sources.cmake: common source files for the series (with the series name in bold)
- CHIBIOS_**STM32F0xx**_GCC_options.cmake: GCC options for the series (with the series name in bold)

When adding a new vendor/series/board follow these general guidelines:

1. When in doubt try to follow the make files of the repo. They'll give you all the details that you need in order to replicate that in the CMake files.
2. Check if the series file exists. If not, create it and add the source files and include directories.
3. Check if the target series name is contained in the `CHIBIOS_SUPPORTED_SERIES` list. If not add the series name there.
4. Check if the linker file name is listed in the series file. If not, add it.
