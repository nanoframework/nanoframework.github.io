# Memory Map Structure

Firmware maps flash and RAM according to the board, boot arrangement and build configuration. There is no single address map for all .NET **nanoFramework** targets. Use the selected target's linker scripts, storage configuration and generated map files as the source of truth.

## Common regions

| Region | Typical purpose |
| --- | --- |
| Boot firmware | nanoBooter or platform-specific boot arrangement. |
| nanoCLR | Native runtime, selected native assemblies and drivers. |
| Managed deployment | Flash storage for deployed managed assemblies and application data. |
| Configuration/files | Optional target configuration or filesystem regions. |
| RAM | Native stacks, heaps, system data and the CLR managed heap. |

- **Boot firmware:** Some targets reserve flash for nanoBooter; other platforms use a different boot arrangement.
- **nanoCLR:** Native runtime, selected libraries and drivers. Its flash region and RAM requirements are target-specific.
- **Managed deployment:** Storage for deployed managed assemblies, distinct from the native runtime image. See [packaging and deployment](deployment.md).
- **Configuration and file storage:** Some targets reserve separate flash regions for device configuration or a filesystem. They are not present or laid out identically on every board.
- **RAM:** Runtime data, native stacks and heaps, and the CLR managed heap share available RAM according to the linker and startup configuration. Some boards also use external RAM.

Flashing or erasing an image can overwrite configuration, deployment or other data. Check the target's flash layout and the selected tool's erase behavior, and back up data before flashing.

## Example: STM32 F091

In the non-debug `ST_NUCLEO64_F091RC` configuration, the [nanoBooter linker script](https://github.com/nanoframework/nf-interpreter/blob/c84b3747a180a42b71434068cfbc2ef413dfd30a/targets/ChibiOS/ST_NUCLEO64_F091RC/nanoBooter/STM32F091xC_booter.ld) reserves 12 KiB at `0x08000000`. The [nanoCLR script](https://github.com/nanoframework/nf-interpreter/blob/c84b3747a180a42b71434068cfbc2ef413dfd30a/targets/ChibiOS/ST_NUCLEO64_F091RC/nanoCLR/STM32F091xC_CLR.ld) places nanoCLR at `0x08003000` and reserves 68 KiB for deployment starting at `0x0802F000`. Its `config` region has zero length. These values are an example, not defaults for other boards or debug linker scripts.

By contrast, the [Pico RP2040 linker script](https://github.com/nanoframework/nf-interpreter/blob/c84b3747a180a42b71434068cfbc2ef413dfd30a/targets/ChibiOS/PICO_RP2040/nanoCLR/RP2040_CLR.ld) defines separate configuration, deployment and LittleFS regions. Always check the selected target and firmware revision before using addresses.

## Inspecting or changing a map

1. Find the target's nanoBooter and nanoCLR linker scripts and the CMake configuration that selects them. Some targets use alternative debug scripts or platform-specific partition files.
2. Check the storage driver's block ranges and erase-block boundaries as well as linker addresses. A linker region alone does not establish how a flashing tool erases it.
3. After building, inspect `nanoCLR.map` and, where applicable, `nanoBooter.map` for actual section placement. See the [ChibiOS linker-script guide](../building/chibios-hal/gcc-linker-script.md).
4. For managed heap placement and external memory initialization, see [CLR managed heap](../hal-pal/chibios/clr-managed-heap.md) and [external memory](../hal-pal/chibios/external-memory.md). Verify the layout and startup on the target hardware.
