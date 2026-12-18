# .NET nanoFramework samples

Explore C# examples for .NET **nanoFramework**, from blinking your first LED to connecting a microcontroller to cloud services. These samples demonstrate hardware interfaces, networking, graphics, and runtime features on supported boards.

Each sample's documentation explains its purpose, hardware requirements, and setup. Some sample packs contain several projects, subdirectories, or additional guides. Expand their folders in the navigation to explore all the examples and supporting files.

## Find a sample

Browse the [complete list of samples by category](README.md), or start with one of these areas:

- [Beginner examples](Beginner/README.md): LEDs, buttons, sensors, and other first projects.
- [Blink an LED](Blinky/README.md): a simple application to check your setup and deployment.
- Hardware interfaces: [GPIO](Gpio/README.md), [I2C](I2C/README.md), [SPI](SPI/README.md), [PWM](PWM/README.md), and [serial communication](SerialCommunication/README.md).
- [Networking](Networking/README.md): network connections and communication.
- [Bluetooth](Bluetooth/README.md): Bluetooth Low Energy examples.
- [Azure IoT](AzureSDK/README.md): connecting devices to Azure services.
- [Graphics](Graphics/README.md): drawing and working with displays.
- [Web server](Webserver/README.md): serving content and handling requests on a device.

## Choose a difficulty level

Sample titles use chili icons to indicate complexity:

- **One chili** 🌶️ : beginner-friendly examples, recommended if you are getting started.
- **Two chilies** 🌶️🌶️ : intermediate examples that combine features or require additional setup.
- **Three chilies** 🌶️🌶️🌶️ : advanced examples that may require knowledge of networking, certificates, cloud services, or other technologies.

Check the sample's requirements before choosing it: some examples need a particular board, peripheral, or external service.

## Run a sample

1. Follow the [getting started guide](../content/getting-started-guides/getting-started-managed.md) to set up your development tools and board.
2. Clone or download the [Samples repository](https://github.com/nanoframework/Samples).
3. Open the sample's solution or project and restore its NuGet packages.
4. Follow its documentation to configure pin assignments, connections, and any required services for your hardware.
5. Select your device, build, and deploy the application.

For explanations of GPIO, I2C, SPI, and other hardware interfaces, see the [beginner guides](../content/getting-started-guides/beginner-explained.md).

## Looking for a sensor or device driver?

Examples for individual IoT device bindings are maintained alongside their drivers in the [nanoFramework.IoT.Device repository](https://github.com/nanoframework/nanoFramework.IoT.Device). Browse the [device bindings overview](../devicesdetails/index.md) to find wiring instructions, usage examples, and the NuGet package for a specific peripheral.
