# How To Create a .dfu file

This is a legacy DfuSe-format workflow using [ST DfuSe tools](https://www.st.com/en/development-tools/stsw-stm32080.html). For current programming options see [STM32CubeProgrammer](flash-cube-programmer.md) and its [USB DFU interface documentation](https://www.st.com/resource/en/user_manual/um2237-stm32cubeprogrammer-software-description-stmicroelectronics.pdf).

- Install the DFUSE tools
- Download the devices firmware update .zip file
- Back up any data before erasing or programming flash.

## Step one

- Locate the devices Device_BlockStorage.c file.
  - E.g. the Netduino 3 file is located in the [nf-Community-Targets repository](https://github.com/nanoframework/nf-Community-Targets/blob/main/ChibiOS/NETDUINO3_WIFI/common/Device_BlockStorage.c).
- Find the block-region start address, number of blocks and bytes per block. Obtain the actual nanoBooter and nanoCLR load addresses separately from the exact target's linker map or supplied addressed HEX/DFU files; a region boundary alone does not establish the nanoCLR address.

Example:

```c
const BlockRegionInfo BlockRegions[] =

{
    {
        0x08000000,                         // start address for block region
        4,                                  // total number of blocks in this region
        0x4000,                             // total number of bytes per block
        ARRAYSIZE_CONST_EXPR(BlockRange1),
        BlockRange1,
    },
}
```

For this example, the four blocks span `4 * 0x4000 = 0x10000` bytes, from `0x08000000` up to (but excluding) `0x08010000`. One block ends at `0x08004000`. Neither calculation by itself proves where nanoCLR belongs.

- Start the STDFU File Manager and select the "I want to generate a .dfu file ...." radio button.
- Select the "Multi BIN" button and select the nanoBooter.bin file from the firmware update .zip file. Enter its verified load address in the format expected by the tool.
- Press the "Add to List" button.
- Next select the nanoCLR.bin file and enter its separately verified load address. Do not infer this address from the example block size.
- Press the "Add to List" button.
- Press the "Generate" button.

## Step two

- Start the DFUSE Demo Application.
- Locate the .dfu file generated above.
- Click the "Choose" button then  the "Update" button.
- Toggle the devices power.
- That's all, we are done!
