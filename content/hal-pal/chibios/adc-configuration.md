# ADC configuration

## About this document

This document describes how to configure the ADC and respective GPIO pins for a STM32 target board based in ChibiOS HAL/PAL.

## Assumptions and design

Available ADC blocks, channels and internal sources vary by STM32 part. Consult the specific MCU datasheet and board schematic.
Each ADC channel can be exposed in one or more GPIO pins. Despite this providing more flexibility to a system designer it poses an additional complication at the time of configuring the ADC.
Considering that the heavy-lifting on the ADC configuration and initial setup is performed by ChibiOS, we've tried to make the remaining configuration as simple as possible, which is pretty much mapping the GPIO pins.

The following example uses the [ST_STM32F769I_DISCOVERY target configuration](https://github.com/nanoframework/nf-interpreter/blob/main/targets/ChibiOS/ST_STM32F769I_DISCOVERY/target_system_device_adc_config.cpp). Its first five entries expose these CN14 inputs. Managed channel numbers are zero-based indexes into the configuration array, not the hardware ADC input numbers.

| Managed channel | Pad | GPIO pin | ADC input |
| :-------------: | :---: | :------: | :-------: |
| 0 | A0 | PA6  | ADC1_IN6  |
| 1 | A1 | PA4  | ADC1_IN4  |
| 2 | A2 | PC2  | ADC1_IN12 |
| 3 | A3 | PF10 | ADC3_IN8  |
| 4 | A4 | PF8  | ADC3_IN6  |

The target also maps these internal sources to ADC1:

| Managed channel | ADC source |
| :-------------: | :--------: |
| 5 | Temperature sensor |
| 6 | VREFINT |
| 7 | VBAT |

## Configurations

The configuration is in `target_system_device_adc_config.cpp` in the reference target folder. Enable `CONFIG_API_SYSTEM_DEVICE_ADC=y` in the target defconfig or a local Kconfig overlay; see [Kconfig target configuration](../../building/kconfig-options.md). The Kconfig bridge maps this to the `API_System.Device.Adc` CMake option.

There is a global `NF_PAL_ADC_PORT_PIN_CHANNEL` array for the ADC controller. On each entry there are the configurations for the ADC block, the GPIO port and pin along with the ADC internal channel reference.
For the internal sources in this target, the GPIO port is `NULL` and the pin value is `0`.
All the naming come from existing ChibiOS defines.

The configuration array will look like:

```C
const NF_PAL_ADC_PORT_PIN_CHANNEL c_AdcPortPinConfig[] = {

    // ADC1
    {1, GPIOA, 6, ADC_CHANNEL_IN6},
    {1, GPIOA, 4, ADC_CHANNEL_IN4},
    {1, GPIOC, 2, ADC_CHANNEL_IN12},
    // ADC3
    {3, GPIOF, 10, ADC_CHANNEL_IN8},
    {3, GPIOF, 8, ADC_CHANNEL_IN6},

    // these are the internal sources, available only at ADC1
    {1, NULL, 0, ADC_CHANNEL_SENSOR},
    {1, NULL, 0, ADC_CHANNEL_VREFINT},
    {1, NULL, 0, ADC_CHANNEL_VBAT},
};
```

There is also a variable with the channel count, like this:
`const int c_AdcChannelCount = ARRAYSIZE(c_AdcPortPinConfig);`

To complete the configuration one has to enable ADC1 and ADC3 for ChibiOS HAL. Remember those were the ADC blocks used in the configuration above. This is done by editing the `mcuconf.h` file inside the target nanoCLR folder. Search for `STM32_ADC_USE_ADC1` and `STM32_ADC_USE_ADC3` and set those to `TRUE`.
