# Building .NET **nanoFramework** firmware

.NET **nanoFramework** build system is based in CMake. Please read the instructions specific to each target series.

- [STM32](build-stm32.md)
- [Raspberry Pi Pico (RP2040 and RP2350)](build-pico.md)
- [ESP32](build-esp32.md)
- [NXP](build-nxp.md)
- [Using Dev Container](using-dev-container.md)

⚠️ NOTE about the need to build .NET **nanoFramework** firmware ⚠️

You only need to build it if you plan to debug the CLR, interpreter, execution engine, drivers, add new targets or add new features at native level.
If your goal is to code in C# you just have to flash your MCU with the appropriate firmware image using [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher).
There are available ready to flash firmware images for several targets, please check the [Home](https://github.com/nanoframework/Home#firmware-for-reference-boards) repository.

## About this document

This document describes how to build the required images for .NET **nanoFramework** firmware to be flashed in a SoC or MCU.
The build is based on CMake tool to ease the development in all major platforms.

## Using Dev Container

If you want a simple, efficient way, we can recommend you to use [Dev Container](using-dev-container.md) to build your image. This has few requirements as well like Docker Desktop and Remote Container extension in VS Code but it is already all setup and ready to run!

If you prefer to install all the tools needed on your Windows machine, you should continue this tutorial.

## Prerequisites

You'll need:

- [GNU ARM Embedded Toolchain](https://developer.arm.com/open-source/gnu-toolchain/gnu-rm/downloads)
- [CMake](https://cmake.org/) (minimum version 3.30 for the current interpreter)
- Python and `kconfiglib` as described in [Kconfig options](kconfig-options.md)
- A build tool for CMake to generate the build files to. We recommend [Ninja](https://github.com/ninja-build/ninja). This is lightweight build system, designed for speed and it works on Windows and Linux machines. See [here](cmake/ninja-build.md) how to setup Ninja to build .NET **nanoFramework**.

If you are using VS Code as your development platform we suggest that you use the CMake Tools extension. This will allow you to run the builds without leaving VS Code.

- [Visual Studio Code](https://code.visualstudio.com/)
- [CMake Extension](https://marketplace.visualstudio.com/items?itemName=twxs.cmake)
- [CMake Tools Extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode.cmake-tools)

To fetch sources from the configured repositories, you'll need a Git client. [Fork](https://git-fork.com/) and [GitHub Desktop](https://desktop.github.com/) are graphical options.

## Preparation

It's ***highly*** recommended that run the build outside the source tree. This prevents you from cluttering the source tree with CMake artifacts, temporary files etc.
In fact this is enforced and checked by the CMake script.

In case you need to clean up or start a fresh build all you have to do is simply delete the contents of the build directory.

As a suggestion we recommend that you create a directory named *build* in the repository root and run CMake from there.

## Build a .NET **nanoFramework** firmware image

The build script accepts the a number of parameters (some of them are mandatory). Please check the details about each parameter [here](cmake-presets.md).

> Supported target families include ChibiOS, ThreadX, FreeRTOS and TI-RTOS builds as well as ESP32. Source acquisition depends on the target; see [local and fetched RTOS sources](rtos-source-for-build.md). The first download may take time.

You can specify any generator that is supported in the platform where you are building.
For more information on this check CMake documentation [here](https://cmake.org/cmake/help/v3.23/manual/cmake-generators.7.html?highlight=generator).

## Building from the command prompt

If you are building from the command prompt, just go to the repository root folder and run CMake from there with the appropriate parameters.
The following is a working example:

```text
cmake --preset ST_NUCLEO64_F091RC
cmake --build --preset ST_NUCLEO64_F091RC
```

This builds the ST_NUCLEO64_F091RC target. First configure local tool paths in `config/user-tools-repos.json` as described in [CMake presets](cmake-presets.md) and the [STM32 guide](build-stm32.md).

Any of the build options in the cache variables can be overridden from the CLI like in the example below here we're setting the TOOLCHAIN_PREFIX:

```text
cmake --preset ST_NUCLEO144_F746ZG -DTOOLCHAIN_PREFIX="E:/GNU_Tools_ARM_Embedded/10.3-2021.10"
cmake --build --preset ST_NUCLEO144_F746ZG
```

After successful completion you'll have the build files ready to be used in the target build tool.

## Building from VS Code (using CMake Tools extension)

We've added the required files and configurations to help you launch your build from VS Code.
Follows a brief explanation on the files you might want to tweak.

- In preset mode, the selected configure preset chooses the generator; `cmake.generator` and `cmake.configureSettings` in VS Code settings are ignored. See [Ninja setup](cmake/ninja-build.md).
- launch.json (inside .vscode folder) here you can set up your launch configurations, such as gdb path or OpenOCD configuration. We've made available Gists with launch.json for several of the reference targets. Grab yours from [here](https://gist.github.com/nfbot). :warning: Remember to update paths and other preferences according to your setup and machine configuration. :wink:
- Copy the templates in `config` to `user-tools-repos.json` and `user-prefs.json` to adjust local paths and build preferences. Use the [Kconfig overlay](kconfig-options.md#applying-developer-local-preferences) for target features. Check the [CMake Tools preset documentation](https://github.com/microsoft/vscode-cmake-tools/blob/main/docs/cmake-presets.md).
:warning: Remember to update paths and other preferences according to your setup and machine configuration. :wink:

To launch the build in VS Code check the status bar at the bottom. Select the Configure Preset that you want and click the build button (or hit <kbd>F7</kbd>).

![choose-preset](../../images/building/vs-code-bottom-tolbar-choose-preset.png)

## .NET **nanoFramework** firmware build deliverables

After a successful build you can find the .NET **nanoFramework** image files in the *build* directory. Those are:

- nanoBooter image (not available for ESP32 builds):

  - nanoBooter.bin (raw binary format)
  - nanoBooter.hex (Intel hex format)
  - nanoBooter.lst (source code listing intermixed with disassembly)
  - nanoBooter.map (image map)

- nanoCLR image:

  - nanoCLR.bin (raw binary format)
  - nanoCLR.hex (Intel hex format)
  - nanoCLR.lst (source code listing intermixed with disassembly)
  - nanoCLR.map (image map)

## BUILD_VERSION matching

When working with self built nanoCLR you may get the following message while deploying a new app:

```text
Found assemblies mismatches when checking for deployment pre-check.
```

This is because the BUILD_VERSION value of your custom built nanoCLR doesn't match the one nanoframework.CoreLibrary expects.
`BUILD_VERSION` can be set in `config/user-prefs.json`. Its template uses `"0.9.99.999"`; the root build falls back to `0.0.0.0` if it is not set.
Change that to the one you need at the moment, like `"1.6.1.28"`.

Don't forget to:

- make this change in the local preferences as described [here](cmake-presets.md)
- re-select the CMake target (VSCode bottom line) to reconfigure the build.
- you're better running CMake command: 'delete cache and reconfigure' for this to become effective.
