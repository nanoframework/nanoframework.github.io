# Troubleshooting device connection

Sometimes, you may have problem with a device. You may have hard time to find it, hard time to flash it and after flash you may not find it in the Visual Studio extension. So this article is for you and will give you elements to figure out the root cause.

This example will use an ESP32 device but it works in a similar way for other devices.

## Assumptions

We assume you have properly installed the .NET nanoFramework flash tool called `nanoff`. If not, go to the [nanoFirmwareFlasher repository](https://github.com/nanoframework/nanoFirmwareFlasher).

We also assume you have properly installed the Visual Studio Extension. If not the case, then go to the [getting started managed guide](./getting-started-managed.md).

And finally, we assume you have a tool to watch port serial traffic like `putty`. If you don't have any, go to the [PuTTY download page](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html).

## Finding the serial port of your device

The main trick here is to run 2 times the following command: `nanoff --listports`

### Finding ports on Windows

The first time it will look like this on Windows:

![list ports empty](../../images/getting-started-guides/trb-listports.png)

Then once you plug your device and rerun the command, you will see your port:

![list ports found](../../images/getting-started-guides/trb-listports-found.png)

In this case, the com port is `COM3` on Windows. Bravo!

In case you don't see anything at all, then make sure you have the proper drive installed. If you don't have the proper driver installed, you'll get in the device explorer an error. If all is properly installed, you'll also be able to find the port:

![Finding COM Port](../../images/getting-started-guides/getting-started-find-com-port.gif)

### Finding ports on Linux/MacOS

And like this on MacOS/Linux with no device plugged in:

![list ports empty](../../images/getting-started-guides/trb-listports-mac.png)

Once you plug the device, you'l get the port details:

![list ports found](../../images/getting-started-guides/trb-listports-found-mac.png)

We'll use the tty one, so `/dev/tty.usbserial-531F00209021`. The naming can be very different depending on the device you are using. In all the cases, make sure the latest drivers are installed.

In case you won't find your device, it's recommended to install `lsusb`. On Debian/Ubuntu, use `sudo apt-get install usbutils`; on macOS, `brew install lsusb` is an option.

Then similar to using the nanoff command, unplug your device and run `lsusb` to list the connected devices. Run it a second time with the device connected to figure out what it is and which drivers are required. The result will looks like this:

![lsusb empty](../../images/getting-started-guides/trb-lsusb.png)

And with the added device:

![lsusb empty](../../images/getting-started-guides/trb-lsusb-found.png)

You can refer to the hardware found and then to the vendor to find out what drivers are needed.

## My device flashes but I can't find it in Visual Studio extension

You've flashed the device successfully using `nanoff` but you don't see it in the Visual Studio Extension.

First, check [this troubleshooting guide](./trouble-shooting-guide.md)!

Still nothing? OK, let's debug the device itself.

### Special ESP32

ESP32 devices at boot time will output quite a lot of things. For this, you need to connect your deviceESP32 with the proper serial port (in the previous example `COM3` for Windows and `/dev/tty.usbserial-531F00209021` for Linux/Mac) with a baud rate of 115200.

![putty config](../../images/getting-started-guides/trb-config-putty.png)

Connect and reset the device using its EN or RESET button, as described by its board documentation. BOOT selects download mode on many boards and is not interchangeable with reset. You'll get a result like this:

![putty ESP32 outcome](../../images/getting-started-guides/trb-esp32-boot.png)

If your device is ok, you should see all green, no red lines. If you have red lines, it may be related to an issue, that can point you on something broken in your device. If the device reboots all the time, you'll get this screen over and over, it then means the device can be out of order or you have a problem with the image.

If at this point all is good for your device, go to the next step.

### Finding if nanoFramework booted

To know if your device boots properly, use putty or equivalent and open the serial port your device is connected to with the baud rate of `921600`, this is the baud rate used by `Console.WriteLine` or `Debug.WriteLine` and whenever you have exceptions or equivalent raised by the CLR.

![putty config](../../images/getting-started-guides/trb-putty-921600.png)

On a serial wire-protocol connection, you may see `NFPKTV1` when the firmware communicates. This indicates protocol activity, not that managed deployment or application startup succeeded. The port and baud rate depend on the target and firmware. To restart the device, use its EN or RESET button; consult the board instructions for entering download mode.

![putty config](../../images/getting-started-guides/trb-nano-booted.png)

Don't worry about the possible scramble characters before, they are the ones from the boot of the device itself. Some devices like ESP32 are quite chatty (see previous section), some devices like STM32 are very quite!

Close PuTTY or the other serial terminal before using Device Explorer or deploying, so it releases the port. Then check discovery and deployment using [this troubleshooting guide](./trouble-shooting-guide.md).

### Devices with multiple serial ports

Some devices, such as certain ESP32-S3 boards, expose both USB and UART interfaces. The interface used for flashing and debugging depends on the board and firmware; consult the board documentation.

If you are not sure which port to use, plug one, try to flash on it, if it doesn't work, use the other one.

If flashing or discovery fails with both interfaces connected, check the board's boot-mode and port instructions and disconnect any interface that interferes with your setup.
