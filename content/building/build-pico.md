# Building firmware for Raspberry Pi Pico targets

This guide builds native .NET **nanoFramework** firmware for Raspberry Pi Pico boards. For C# application development alone, use a compatible prebuilt image as described in the [Pico guide](../rpipico/rp2040-rp2350.md).

Pico targets use **ChibiOS**, but differ from STM32 targets in their board presets, source dependencies and UF2 flashing. The instructions below describe the current `main` branch of [nf-interpreter](https://github.com/nanoframework/nf-interpreter); other revisions may use different target names or build settings.

## Select a target

Choose the preset matching your board:

| Board | CMake configure and build preset |
| --- | --- |
| Raspberry Pi Pico | `PICO_RP2040` |
| Raspberry Pi Pico W | `PICO_RP2040_W` |
| Raspberry Pi Pico 2 | `PICO2_RP2350` |
| Raspberry Pi Pico 2 W | `PICO2_RP2350_W` |

These are source-build preset names; check [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher#raspberry-pi-pico-usage-examples) for available published firmware and its target names. Wi-Fi targets fetch additional dependencies, including the CYW43 driver.

## Set up the Pico dev container

1. Install VS Code, the Dev Containers extension and a supported container engine. On Windows, use WSL as described in [Using Dev Container](using-dev-container.md).
2. Clone `nf-interpreter` and open its root folder in VS Code:

   ```sh
   git clone https://github.com/nanoframework/nf-interpreter.git
   code nf-interpreter
   ```

3. If `config/user-prefs.json` does not already exist, copy `config/user-prefs.TEMPLATE.json` to that name. Keep any existing local preferences.
4. Configure `config/user-tools-repos.json`. If you already have this file, adapt its `user-tools-repos` preset instead of overwriting your settings. For a new file, this minimal configuration uses the sources and tools provided by the Pico container:

   ```json
   {
     "version": 4,
     "configurePresets": [
       {
         "name": "user-tools-repos",
         "hidden": true,
         "cacheVariables": {
           "TOOL_SRECORD_PREFIX": "/usr/bin",
           "CHIBIOS_SOURCE_FOLDER": "/sources/ChibiOs",
           "FATFS_SOURCE": "/sources/fatfs",
           "LITTLEFS_SOURCE": "/sources/littlefs",
           "LWIP_SOURCE": "/sources/lwip",
           "MBEDTLS_SOURCE": "/sources/mbedtls"
         }
       }
     ]
   }
   ```

   The generic container template also contains paths for other platforms. Do not retain paths to tools or repositories that are absent from this container.
5. Run **Dev Containers: Reopen in Container** and select **nanoFramework-ChibiOS-RP**. Its current configuration builds the image from the source Dockerfile, so the first setup downloads tools and repositories and can take time.

The Pico container includes the Arm GCC toolchain, CMake, Ninja, Python with kconfiglib, and the .NET tooling used for UF2 packaging. It uses a ChibiOS source tree with RP support; it does not need the STM32 Cube packages or the Pico SDK for this build.

> **Container access:** The current container configuration uses `--privileged`, mounts `/dev` and explicitly maps `/dev/ttyUSB0`. Review these permissions before use. If that device does not exist and you only need to build, remove its `--device` mapping from your local container configuration and reopen or rebuild the container. A connected board is not required for compilation.

## Configure and build

In the container terminal, from the interpreter repository root, select the preset for your board. For example, for the original Pico:

```sh
cmake --preset PICO_RP2040
cmake --build --preset PICO_RP2040
```

In VS Code, you can instead select the same **Configure Preset** in CMake Tools and choose **Build** or press <kbd>F7</kbd>. With presets enabled, the preset chooses Ninja; the `cmake.generator` and `cmake.configureSettings` VS Code settings are ignored.

Target features and APIs are selected through the board's `defconfig` and the optional [Kconfig overlay](kconfig-options.md#applying-developer-local-preferences), not by changing the old CMake API switches. The supplied presets use the shared `build` directory; when changing boards, start with a clean build directory so that cached settings and outputs from another target are not reused.

After a successful build, check that `build/nanoBooter.bin`, `build/nanoCLR.bin` and `build/nanoCLR.uf2` exist. The UF2 combines nanoBooter and nanoCLR for the selected target. The build generates it using the repository's `bin2uf2` tool and `dotnet`; `picotool` is not required for this step.

## Flash the combined UF2

> **Warning:** Flashing changes device flash. Back up any required configuration and application data first. The combined UF2 pads the gap between nanoBooter and nanoCLR with `0xFF`, including the configuration region, so existing configuration can be lost. Do not assume application deployment or filesystem data will be preserved.

1. Verify the UF2 was built with the preset for the connected board.
2. Hold **BOOTSEL** while connecting the Pico over USB. It appears as a USB mass-storage drive, typically named `RPI-RP2` or `RP2350`.
3. Copy `build/nanoCLR.uf2` to that drive. The board reboots after the transfer. If the build runs in a container without USB drive access, copy the UF2 to the host first and perform the transfer there.
4. Reconfigure the device as needed, then use the [managed getting-started guide](../getting-started-guides/getting-started-managed-vscode.md) to deploy an application.

## Building without the container

Install CMake 3.30 or later, Ninja, Git, Python with kconfiglib, an Arm `arm-none-eabi` GCC toolchain, and a .NET SDK capable of building `net8.0` applications with the .NET 8 runtime. The current [UF2 tool project](https://github.com/nanoframework/nf-interpreter/blob/main/CMake/Scripts/bin2uf2/bin2uf2.csproj) targets `net8.0`. Put the compiler on `PATH` or set `ARM_GCC_PATH` to its `bin` directory.

Copy the preference templates as above and configure `user-tools-repos.json` for your machine. Set optional local source paths only when they exist; otherwise omit them or set them to `null` to allow the build to fetch its dependencies. The current RP build fetches the ChibiOS `master` branch when no local tree is specified, whereas the Pico container supplies its own tree. Use the same configure and build commands above. See [local RTOS sources](rtos-source-for-build.md) and [CMake presets](cmake-presets.md).

## Troubleshooting

- **Preset not found:** Open the interpreter root and check that both local preset files exist and contain presets named `user-prefs` and `user-tools-repos`. Use `cmake --list-presets` to inspect available targets.
- **Arm compiler not found:** Check `ARM_GCC_PATH` or `PATH` in the environment running CMake, then reconfigure.
- **UF2 generation fails:** Check that `dotnet --list-sdks` lists a suitable SDK and `dotnet --list-runtimes` includes .NET 8. Review the build error, including any restore failure; the firmware binaries alone are not the combined UF2.
- **Container fails before opening:** Check the container logs and the `/dev/ttyUSB0` mapping described above.
