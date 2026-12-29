# External memory

## About this document

This document describes using external memory for the managed heap on a ChibiOS target. See also [CLR managed heap definition](clr-managed-heap.md).

## Memory controller and initialization

Some STM32 devices have an external memory controller such as FSMC or FMC. Check the MCU and board documentation for the supported memory, pin mapping and timing requirements.

A target using external memory must initialize its controller and memory before the CLR uses the managed heap. Provide a target-specific `Target_ExternalMemoryInit()` implementation. The STM32F429I-Discovery nanoCLR calls it after `osKernelInitialize()` and before starting the CLR thread; follow the startup requirements of the target and driver being used.

## STM32F429I-Discovery example

The [ST_STM32F429I_DISCOVERY target](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/ST_STM32F429I_DISCOVERY) has 8 MB of external SDRAM. Its configuration illustrates the required steps:

1. Implement memory-controller initialization in [`target_external_memory.c`](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_STM32F429I_DISCOVERY/target_external_memory.c). The target's [`CMakeLists.txt`](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_STM32F429I_DISCOVERY/CMakeLists.txt) includes this file in `CLR_EXTRA_SOURCE_FILES`.
2. In the [nanoCLR linker script](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_STM32F429I_DISCOVERY/nanoCLR/STM32F429xI_CLR.ld), define the `ext_ram` memory region and assign it to the managed heap:

   ```text
   ext_ram (wx) : org = 0xD0000000, len = 0x596000
   ```

   ```text
   REGION_ALIAS("CLR_MANAGED_HEAP_RAM", ext_ram);
   ```

   The remaining SDRAM is reserved in separate `graphics_ram` and `graphics_vfb` regions. Ensure all regions and their uses do not overlap when adapting the example.
3. Check the generated `nanoCLR.map` after building: `.clr_managed_heap` should be within the intended external RAM region and should not overlap other allocations. Verify the controller initialization and memory operation on the actual board.

The managed heap's region is selected by `CLR_MANAGED_HEAP_RAM`, not by setting `__crt_heap_size__` to zero. The CRT heap is a separate native allocation: size and place it for the target's needs. This reference target uses `ram4` for the CRT heap and sets a nonzero CRT heap size.
