# HAL architecture

## About this document

This document introduces the hardware abstraction layer (HAL) and platform abstraction layer (PAL) used by .NET **nanoFramework** native firmware.

## Role of the layers

The HAL and PAL provide native interfaces between the CLR and target-specific hardware, RTOS and SDK implementations. For example, the PAL exposes interfaces for time, GPIO, events and block storage; the selected target and platform supply the implementations and configuration used by its firmware. These interfaces are native firmware interfaces, not the managed C# APIs themselves. A managed library can call native implementations through [interop](nanoclr-stub-args.md).

The exact division of responsibilities varies by platform. Each RTOS platform has its own HAL/PAL implementation, drivers, pin maps and transports. ChibiOS, ESP32 and ThreadX implementations are not shared between platforms.

## Finding an implementation

- The interpreter's [HAL headers](https://github.com/nanoframework/nf-interpreter/tree/main/src/HAL/Include) define common contracts and configuration types; [PAL headers](https://github.com/nanoframework/nf-interpreter/tree/main/src/PAL/Include) include time, GPIO, events and block-storage interfaces.
- The [ChibiOS targets](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS) contain board-specific files and shared implementations. For example, the [wire-protocol transport](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/_common/WireProtocol_HAL_Interface.c) selects the configured serial or USB driver.
- Target configuration chooses available native APIs and features. See [Kconfig target configuration](../building/kconfig-options.md) and the target's `defconfig`.

## Adapting a target

Start with a supported target for the same MCU and RTOS. Check its board configuration, pin assignments, native driver implementations and build files before changing them. For storage, the target registers devices and their block-storage interfaces; the [F091 example](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_NUCLEO64_F091RC/target_BlockStorage.c) registers its flash driver. The [memory map](memory-map-structure.md) and target linker scripts determine where firmware and deployment regions reside.

Use the [HAL/PAL guides](../hal-pal/index.md) for target-specific examples, including ADC and the managed heap. Verify behavior on the actual board: enabled configuration alone does not establish that a peripheral or transport works for every target.
