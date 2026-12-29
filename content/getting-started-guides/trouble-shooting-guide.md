# Getting Started Trouble Shooting Guide

Here are solutions to some common problems when getting started.

## No devices appear in **Device Explorer** in Visual Studio (View/Other Windows/Device Explorer)

- The **Visual Studio nanoFramework Extension** communicates to the device using serial/COM ports.  The extension must first detect that the COM port is active, and then ping the port for a response to a specific query.  The device drivers for serial ports come in many flavours and versions, and are probably the #1 problem with detecting and communicating with a device.  Install the latest drivers for the USB chipset used by your board.  Check the version using Windows Device Manager.  
- Sometimes unplugging and replugging the USB port will "wake up" a serial device driver
- Try pressing the RESET button on your device to reboot it
- Reflash your device to make sure it has nanoFramework installed
- On the **Device Explorer** enable the **Show Internal Errors** button ![Show Internal Errors](../../images/getting-started-guides/show-internal-errors.png). Check for messages in the Visual Studio Output Window and select **.Net nanoFramework Extension** in the `Show output from:` dropdown. <BR/>![nanoFramework Extension Output Window](../../images/getting-started-guides/nf-extension-output-window.png)
- Toggle the **Disable Device Watchers** button ![Disable Device Watchers](../../images/getting-started-guides/disable-device-watchers.png) on the **Device Explorer** ON then back OFF.  This will cause the extension to rescan all of the COM ports.
- Try a different USB cable, or test cable on a known good device.  Sometimes it is difficult to tell if a cable was only intended to be used for charging and does not carry the signal wires.  Cables over 2M/6FT are to be suspected since those are often power only cables.
- Some STM32 devices need to use two USB cables - one for power and one for serial/COM. See [Getting Started Guide for managed code (C#)](../getting-started-guides/getting-started-managed.md).

## When you attempt to debug you get a deployment error and you see a message "Couldn't find a valid assembly required by mscorlib..." in the Output Window/.NET nanoFramework Extension

The application's managed assemblies and the device firmware may not be compatible. Check the Visual Studio Output window for the assembly name and the specific diagnostic. `nanoFramework.CoreLibrary` supplies `mscorlib`, which is commonly reported because it loads early.

Some versions of the extension report these compatibility problems before deployment (wording and checks vary by tool version):

- **The target has the wrong version for the following assembly(ies):** the firmware's native implementation does not match the managed assembly's requirement. Compare the values reported for the assembly and device using the v1 or v2 guidance below.
- **The target does not have support for the following assembly(ies):** the firmware is missing a required native assembly. Select or build firmware that includes it.
- **The target can't load the following PE file(s), they have the wrong format:** the firmware and PE files use different generations. Use firmware, packages and tools for the same generation.
- **The following assembly reference(s) can't be resolved:** a required managed assembly is missing or its major/minor version does not match. Check that the dependent NuGet packages resolve consistently and rebuild the project.

Use the **Device Capabilities** button ![Device Capabilities](../../images/getting-started-guides/device-capabilities.png) in Device Explorer to inspect the firmware and native assemblies it reports. Make sure the project, firmware, libraries and tools use compatible generations. For generics, follow the [public preview prerequisites](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md); do not mix pre-generics libraries with preview libraries.

### Stable v1

Stable v1 libraries with native code use a native methods checksum and a native version, separate from the managed package version. Compare the required native version and checksum with those reported for the device. Some package descriptions include the required native version and checksum.

If you maintain the library, follow its `AssemblyNativeVersion` policy, regenerate the native stubs as needed, and rebuild and test the matching managed library and firmware.

### V2 generics preview

The newer v2 development toolchain uses a generated **native contract hash** instead of the v1 native-version and checksum workflow. A compatible extension can report the required hash and the hash in the firmware; a mismatch means the managed assembly and native implementation were built for different contracts. If the device has no matching native assembly, use firmware that includes it. Check the selected preview release: older preview revisions can use a different native compatibility mechanism.

Some v2 packages include the required hash in their description and an `nfnc-` hash tag. Check the package metadata and the diagnostic or device capabilities reported by your tool version; not every package or tool necessarily exposes these values in the same way.

When changing native method declarations or included field layouts, regenerate the stubs and rebuild and test the managed library and firmware together. The generated hash can change when the native contract changes; it does not verify native behavior, and CRC32 collisions are possible. Review native behavior separately to preserve compatibility with managed callers.

See [package, assembly and native versions](../architecture/guide-version-checksums.md) and the [versioning policy](../contributing/versioning-policy.md).

## nanoff does not load correct version of firmware

- Clear the cache at [username]\\.nanoFramework\\[device-name] - or just delete all of the cache folders.
- Use the **Device Capabilities** button ![Device Capabilities](../../images/getting-started-guides/device-capabilities.png) in the **Device Explorer** to verify the firmware version that is installed on the device.

## nanoff ends with Ennnn error

- Update your copy of the `nanoff` tool using the command

    ```console
    dotnet tool update nanoff --global
    ```

- Run `nanoff` again, this time with detailed output messages by adding `-v diag` at the end. This will output verbose messages on the progress of the tool execution, hopefully detailing what could be wrong.
- Make sure you have the latest drivers of the serial devices connected. Check the driver manufacturer website as not all of them make available the latest versions through Windows Update.
- Check permissions for the cache folders at [username]\\.nanoFramework.  Deleting the cache files can sometimes fix problems.
- Like the **Device Explorer** the flash utility depends on serial/COM drivers for most devices.  Check that USB cables are not power-only cables (i.e. no signal wires), and that you are using the most recent USB drivers.

## nanoff failed to read from ESP32 flash (E4004)

- This is due to the nanoff will try to read and backup config partition before the actual flash.
- If the chip is flashed with something else before (e.g. Arduino), it will cause a read error and stop the process.
- If you do not need to preserve the existing configuration, add `--nobackupconfig` to the update command to skip its backup. Existing network and device settings may need to be configured again after flashing.
- Use `--masserase` only when a full erase is needed. It erases the flash, including application data and configuration; back up anything you need first.

## nanoff failed to read from ESP32 chip (E4000)

- This is most likely due to the fact that the device needs to be placed manually into boot mode.
- You will have to handle the `reset` button, press the `boot` button, then release the `reset` button. This places the device into boot mode. It is strongly recommended to close Visual Studio during this process.
- The serial port can change! So, make sure you are checking the new port number.
- Once flashed, the device needs to be rebooted manually (press the reset button or disconnect and reconnect the device) to be seen by Visual Studio.
