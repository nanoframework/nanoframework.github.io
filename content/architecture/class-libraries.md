# Class Libraries

## About this document

This document describes the design and organization of .NET **nanoFramework** class libraries, explains some of the design choices, and describes how to add a new class library. The examples below relate to ChibiOS, the current reference implementation for .NET **nanoFramework**.

## Libraries

The following is a selected library inventory, not an exhaustive compatibility matrix. Assembly selection is now performed with Kconfig symbols from `Kconfig.apis` and target defconfigs. Passing `-DAPI_xxx=ON` directly does not select an assembly: `NF_Kconfig.cmake` reads symbols from `.config` and writes the CMake cache with `FORCE`, overriding command-line cache values.

Some API symbols are hidden or automatically selected by dependencies. Configure the selectable symbols for the chosen target, hardware and RTOS rather than setting every symbol manually. Installing a managed NuGet package does not itself add its native implementation to firmware.

Use Kconfig symbols from `Kconfig.apis`; do not pass `-DAPI_xxx=ON`. Symbol names are uppercase with underscores in `.config` and defconfigs. Some APIs are hidden and selected by dependencies, while others are only available on the relevant RTOS or hardware.

| Class library | NuGet package | Native selection / availability |
| --- | --- | --- |
| Base Class Library (`mscorlib`) | [CoreLibrary](https://www.nuget.org/packages/nanoFramework.CoreLibrary/) | Always included |
| Base Class Library (without Reflection) | [CoreLibrary.NoReflection](https://www.nuget.org/packages/nanoFramework.CoreLibrary.NoReflection/) | Always included variant; reflection is disabled by target configuration |
| `nanoFramework.Device.Bluetooth` | [Package](https://www.nuget.org/packages/nanoFramework.Device.Bluetooth/) | `CONFIG_API_NANOFRAMEWORK_DEVICE_BLUETOOTH` |
| `nanoFramework.Device.Can` | [Package](https://www.nuget.org/packages/nanoFramework.Device.Can/) | `CONFIG_API_NANOFRAMEWORK_DEVICE_CAN` |
| `nanoFramework.Device.OneWire` | [Package](https://www.nuget.org/packages/nanoFramework.Device.OneWire/) | `CONFIG_API_NANOFRAMEWORK_DEVICE_ONEWIRE` |
| `nanoFramework.Graphics` | [Package](https://www.nuget.org/packages/nanoFramework.Graphics/) | `CONFIG_API_NANOFRAMEWORK_GRAPHICS` |
| `nanoFramework.GiantGecko.Adc` | [Package](https://www.nuget.org/packages/nanoFramework.GiantGecko.Adc/) | `CONFIG_API_NANOFRAMEWORK_GIANTGECKO_ADC` when ThreadX is selected |
| `nanoFramework.M5Stack` | [Package](https://www.nuget.org/packages/nanoFramework.M5Stack/) | No independent API symbol; follow the package and target dependencies |
| `nanoFramework.Hardware.Esp32` | [Package](https://www.nuget.org/packages/nanoFramework.Hardware.Esp32/) | `CONFIG_API_HARDWARE_ESP32`; available with ESP32 |
| `nanoFramework.Hardware.Esp32.Rmt` | [Package](https://www.nuget.org/packages/nanoFramework.Hardware.Esp32.Rmt/) | `CONFIG_API_NANOFRAMEWORK_HARDWARE_ESP32_RMT`; available with ESP32 |
| `nanoFramework.Hardware.GiantGecko` | [Package](https://www.nuget.org/packages/nanoFramework.Hardware.GiantGecko/) | `CONFIG_API_HARDWARE_GIANTGECKO`; available with ThreadX |
| `nanoFramework.Hardware.Stm32` | [Package](https://www.nuget.org/packages/nanoFramework.Hardware.Stm32/) | `CONFIG_API_HARDWARE_STM32`; available with ChibiOS |
| `nanoFramework.Hardware.TI` | [Package](https://www.nuget.org/packages/nanoFramework.Hardware.TI/) | `CONFIG_API_NANOFRAMEWORK_HARDWARE_TI`; available with TI SimpleLink |
| `nanoFramework.ResourceManager` | [Package](https://www.nuget.org/packages/nanoFramework.ResourceManager/) | `CONFIG_API_NANOFRAMEWORK_RESOURCEMANAGER` |
| `nanoFramework.Runtime.Events` | [Package](https://www.nuget.org/packages/nanoFramework.Runtime.Events/) | Hidden; auto-selected by APIs that require it |
| `nanoFramework.Runtime.Native` | [Package](https://www.nuget.org/packages/nanoFramework.Runtime.Native/) | Always included |
| `nanoFramework.Networking.Sntp` | [Package](https://www.nuget.org/packages/nanoFramework.Networking.Sntp/) | Included when networking is enabled; hidden and auto-selected when `System.Net` and `NF_NETWORKING_SNTP` are enabled |
| `nanoFramework.TI.EasyLink` | [Package](https://www.nuget.org/packages/nanoFramework.TI.EasyLink/) | `CONFIG_API_NANOFRAMEWORK_TI_EASYLINK`; available with TI SimpleLink |
| `System.Device.Adc` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.Adc/) | `CONFIG_API_SYSTEM_DEVICE_ADC` |
| `System.Device.Dac` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.Dac/) | `CONFIG_API_SYSTEM_DEVICE_DAC` |
| `System.Device.I2c` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.I2c/) | `CONFIG_API_SYSTEM_DEVICE_I2C` |
| `System.Device.I2c.Slave` | Separate [nanoFramework.System.Device.I2c.Slave package](https://www.nuget.org/packages/nanoFramework.System.Device.I2c.Slave/) | `CONFIG_API_SYSTEM_DEVICE_I2C_SLAVE`; requires `CONFIG_API_SYSTEM_DEVICE_I2C` |
| `System.Device.I2s` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.I2s/) | `CONFIG_API_SYSTEM_DEVICE_I2S` |
| `System.Device.Gpio` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.Gpio/) | `CONFIG_API_SYSTEM_DEVICE_GPIO`; enabled by default |
| `System.IO.FileSystem` | [Package](https://www.nuget.org/packages/nanoFramework.System.IO.FileSystem/) | `CONFIG_API_SYSTEM_IO_FILESYSTEM`; requires an available storage backend |
| `System.IO.Ports` | [Package](https://www.nuget.org/packages/nanoFramework.System.IO.Ports/) | `CONFIG_API_SYSTEM_IO_PORTS` |
| `System.IO.Streams` | [Package](https://www.nuget.org/packages/nanoFramework.System.IO.Streams/) | No independent API symbol; follow the package and target dependencies |
| `System.Device.Pwm` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.Pwm/) | `CONFIG_API_SYSTEM_DEVICE_PWM` |
| `System.Device.Spi` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.Spi/) | `CONFIG_API_SYSTEM_DEVICE_SPI` |
| `System.Device.WiFi` | [Package](https://www.nuget.org/packages/nanoFramework.System.Device.WiFi/) | `CONFIG_API_SYSTEM_DEVICE_WIFI` |
| `System.Device.UsbStream` | [UsbClient package](https://www.nuget.org/packages/nanoFramework.System.Device.UsbClient/) | `CONFIG_API_SYSTEM_DEVICE_USBSTREAM` |
| `Windows.Storage` and `Windows.Storage.Streams` (legacy) | [Storage](https://www.nuget.org/packages/nanoFramework.Windows.Storage/) and [Streams](https://www.nuget.org/packages/nanoFramework.Windows.Storage.Streams/) | Legacy APIs; require the corresponding target storage features |
| `nanoFramework.System.Collections` | [Package](https://www.nuget.org/packages/nanoFramework.System.Collections/) | `CONFIG_API_NANOFRAMEWORK_SYSTEM_COLLECTIONS` |
| `System.Math` | [Package](https://www.nuget.org/packages/nanoFramework.System.Math/) | `CONFIG_API_SYSTEM_MATH`; enabled by default |
| `System.Net` | [Package](https://www.nuget.org/packages/nanoFramework.System.Net/) | `CONFIG_API_SYSTEM_NET` |
| `System.Net.Http` | [Package](https://www.nuget.org/packages/nanoFramework.System.Net.Http/) | No native code |
| `System.Net.Http.Client` | [Package](https://www.nuget.org/packages/nanoFramework.System.Net.Http.Client/) | No native code |
| `System.Net.Http.Server` | [Package](https://www.nuget.org/packages/nanoFramework.System.Net.Http.Server/) | No native code |
| `System.Net.Sockets.UdpClient` | [Package](https://www.nuget.org/packages/nanoFramework.System.Net.Sockets.UdpClient/) | No native code |
| `System.Net.Sockets.TcpClient` | [Package](https://www.nuget.org/packages/nanoFramework.System.Net.Sockets.TcpClient/) | No native code |
| `System.Runtime.Serialization` | [Package](https://www.nuget.org/packages/nanoFramework.System.Runtime.Serialization/) | Hidden; selected when reflection and binary serialization are enabled |
| `System.Text` | [Package](https://www.nuget.org/packages/nanoFramework.System.Text/) | `CONFIG_API_NANOFRAMEWORK_SYSTEM_TEXT` |
| `System.Text.RegularExpressions` | [Package](https://www.nuget.org/packages/nanoFramework.System.Text.RegularExpressions/) | No native code |
| `System.Threading` | [Package](https://www.nuget.org/packages/nanoFramework.System.Threading/) | No native code |

## Other libraries

| Class Library                     | Version                                                                                                                                                                                 |
| --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AMQP Net Lite                     | [![NuGet](https://img.shields.io/nuget/v/AMQPNetLite.nanoFramework.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/AMQPNetLite.nanoFramework/)                   |
| AMQP Net Lite (micro)             | [![NuGet](https://img.shields.io/nuget/v/AMQPNetMicro.nanoFramework.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/AMQPNetMicro.nanoFramework/)                 |
| nanoFramework.Azure.Devices       | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.Azure.Devices.Client.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.Azure.Devices.Client/) |
| nanoFramework.Aws.IoTCore.Devices | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.Aws.IoTCore.Devices.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.Aws.IoTCore.Devices/)   |
| nanoFramework.Logging             | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.Logging.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.Logging/)                           |
| nanoFramework.Json                | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.Json.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.Json/)                                 |
| nanoFramework.m2mqtt              | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.m2mqtt.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.m2mqtt/)                             |
| nanoFramework.SignalR.Client      | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.SignalR.Client.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.SignalR.Client/)             |
| nanoFramework.TestFramework       | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.TestFramework.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.TestFramework/)               |
| nanoFramework.WebServer           | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.WebServer.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.WebServer/)                       |
| nanoFramework.DependencyInjection | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.DependencyInjection.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.DependencyInjection/)   |
| nanoFramework.Hosting             | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.Hosting.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.Hosting/)                           |

## Board Support Packages libraries

| Class Library              | Version                                                                                                                                                                 |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| nanoFramework.M5Stack      | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.M5Stack.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.M5Stack/)           |
| nanoFramework.M5Stick      | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.M5StickC.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.M5StickC/)         |
| nanoFramework.M5StickCPlus | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.M5StickCPlus.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.M5StickCPlus/) |
| nanoFramework.M5Core2      | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.M5Core2.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.M5Core2/)           |
| nanoFramework.AtomLite     | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.AtomLite.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.AtomLite/)         |
| nanoFramework.AtomMatrix   | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.AtomMatrix.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.AtomMatrix/)     |
| nanoFramework.Fire         | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.Fire.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.Fire/)                 |
| nanoFramework.MagicBit     | [![NuGet](https://img.shields.io/nuget/v/nanoFramework.MagicBit.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/nanoFramework.MagicBit/)         |

## Distribution strategy

To ease the burden of distributing and updating the class libraries we've choose to use Nuget to handle all this. It has the added benefit of dealing with the dependency management, version and such.

So, for each class library, there is a Nuget package that includes the assembly and documentation files. The Nuget package takes care of making sure that the required dependency(ies) and correct version(s) are added to a managed (C#) project, making a developer's life much easier.

## How to add a new class library

Follow the procedure to add a new class library to a .NET **nanoFramework** target image.

The example is for adding System.Device.Gpio library.

1. In Visual Studio start a new project for a .NET **nanoFramework** C# Class library. [Source code available on GitHub](https://github.com/nanoframework/System.Device.Gpio)

1. Implement all the required methods, enums, properties in that project. It's recommended that you add XML comments there (and enable the automated documentation generation in the project properties).

1. Add the NuGet packaging project to distribute the managed assembly and documentation. We have a second NuGet package that includes all the build artefacts, generated stubs, dump files and such. This is to be used in automated testing and distribution of follow-up projects or build steps.

1. Upon a successfully build of the managed project the skeleton with the stubs should be available in the respective folder. Because .NET **nanoFramework** aims to be target independent, the native implementation of a class library can be split in two parts:

    - Declaration and common code bits (these always exist) inside the `src` folder. This is the place where the stubs must be placed:
      - Common [System.Device.Gpio](https://github.com/nanoframework/nf-interpreter/tree/main/src/System.Device.Gpio).
    - The specific implementation bits that are platform dependent and that will live 'inside' each platform RTOS folder:
      - ChibiOS [System.Device.Gpio](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/_nanoCLR/System.Device.Gpio).
      - ESP32 FreeRTOS [System.Device.Gpio](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ESP32/_nanoCLR/System.Device.Gpio).
      - TI-RTOS [System.Device.Gpio](https://github.com/nanoframework/nf-interpreter/tree/main/targets/TI_SimpleLink/_nanoCLR/System.Device.Gpio).

1. Add the CMake as a module to the [modules folder](https://github.com/nanoframework/nf-interpreter/tree/develop/CMake/Modules). The name of the module should follow the assembly name (Find**System.Device.Gpio**.cmake). Mind the CMake rules for the naming: start with _Find_ followed by the module name and _cmake_ extension. The CMake for the [System.Device.Gpio module](https://github.com/nanoframework/nf-interpreter/blob/main/CMake/Modules/FindSystem.Device.Gpio.cmake).

1. Add the API selection symbol to [Kconfig.apis](https://github.com/nanoframework/nf-interpreter/blob/main/Kconfig.apis). Follow the naming and dependency conventions used for existing assemblies. For System.Device.Gpio, the selectable symbol is `CONFIG_API_SYSTEM_DEVICE_GPIO=y` rather than an old CMake cache variable.

1. Add the assembly and native files to the native assembly build configuration. Follow the existing native assembly entries and their target-specific dependencies; do not rely on a command-line CMake option.

1. Update the target defconfig or user Kconfig overlay to select the API, for example `CONFIG_API_SYSTEM_DEVICE_GPIO=y`. Run CMake again so `NF_Kconfig.cmake` regenerates the cache and `nf_config.h`.

1. If the API requires enabling hardware or SoC peripherals in the target HAL/PAL make the required changes to the appropriate files.
    For System.Device.Gpio in ChibiOS there is nothing to enable because the GPIO subsystem is always enabled.
    In contrast, for the System.Device.Spi, the SPI subsystem has to be enabled at the _halconf.h_ file and also (at driver level) in _mcuconf.h_ the SPI peripherals have to be individually enabled (e.g. `#define STM32_SPI_USE_SPI1 TRUE`).

        > Kconfig choices may also select required HAL/PAL options. Check dependencies and symbols in `Kconfig.apis` and the platform Kconfig files instead of copying old CMake cache variables.

1. Adding APIs can increase static RAM usage and reduce the memory available to the managed heap. Check the target's linker map and follow the [managed heap guidance](../hal-pal/chibios/clr-managed-heap.md); do not assume the heap is controlled by a manually adjustable CMake value.

1. Some APIs depend on others. For example, System.Device.Gpio requires nanoFramework.Runtime.Events to generate pin-change interrupts. Express that requirement in Kconfig dependencies or select conditions, or by the existing assembly dependency mechanism, rather than relying on a CMake command-line `API_` variable.

## How to include a class library in the build

To include a class library in a target image, set its Kconfig API symbol in the target defconfig or `config/user-kconfig.conf`, for example `CONFIG_API_SYSTEM_DEVICE_GPIO=y`. Reconfigure CMake and rebuild. Do not pass `-DAPI_System.Device.Gpio=ON`.
To exclude a class library, set the API symbol to `n` or leave it unselected when it is not required by another symbol or target dependency.
