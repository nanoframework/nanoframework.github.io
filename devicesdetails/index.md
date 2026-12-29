# .NET nanoFramework IoT device bindings

Device bindings are C# libraries for communicating with sensors, displays, motors, and other peripherals from a .NET **nanoFramework** application. They build on interfaces such as [GPIO](../content/getting-started-guides/gpio-explained.md), [I2C](../content/getting-started-guides/i2c-explained.md), [SPI](../content/getting-started-guides/spi-explained.md), [PWM](../content/getting-started-guides/pwm-explained.md), and [serial ports (UART)](../content/getting-started-guides/uart-explained.md), so you can use a device without implementing its communication protocol yourself.

Each device page contains a description, wiring information, and usage examples. Browse the [list and category of devices](README.md) to find a peripheral by function, or use the alphabetical list below. The NuGet badge next to each device links to the package to install in your .NET **nanoFramework** project.

## How is this different from .NET IoT?

Many bindings are adapted from the [.NET IoT project](https://github.com/dotnet/iot) and use similar APIs, but target a different runtime and hardware:

| | .NET nanoFramework | .NET IoT |
| --- | --- | --- |
| Hardware | Resource-constrained microcontrollers, such as ESP32 and STM32 boards. | Boards capable of running full .NET and an operating system, such as a Raspberry Pi running Linux. |
| Runtime | The .NET nanoFramework runtime runs managed C# applications on supported microcontrollers without a desktop/server operating system. | The full .NET runtime runs applications on a supported operating system. |
| Device packages | Install the individual `nanoFramework.Iot.Device.*` packages you need. | Device bindings are generally distributed together in `Iot.Device.Bindings`. |
| Hardware access | Uses the .NET nanoFramework implementations of `System.Device.*` APIs and board-specific pin configuration. | Uses .NET IoT hardware access libraries, including `System.Device.Gpio`, and operating-system drivers. |
| Compatibility | Bindings are adapted to the APIs and memory constraints of .NET nanoFramework. | Bindings can use the broader API surface of full .NET. |

Similar names and namespaces do not make the packages interchangeable. Use the .NET **nanoFramework** NuGet packages linked below, and check each binding's examples and your board's pin configuration when porting code.

For a worked example on both platforms, see [Compare .NET nanoFramework with .NET IoT](../content/getting-started-guides/dotnet-iot-core-vs-nanoframework.md).

## Getting started

1. Choose a binding from the list below or the [device categories](README.md).
2. Install its NuGet package in your .NET **nanoFramework** application.
3. Follow the device page's wiring instructions and sample code, adapting bus and pin assignments to your board.

Binding sources and additional samples are available in the [nanoFramework.IoT.Device repository](https://github.com/nanoframework/nanoFramework.IoT.Device).

<!-- devices-list -->
