# Automatic Firmware Update

Automatic firmware updates are run as part of the build process initiated from the Visual Studio extension for nanoFramework. Please see the following blogpost: <https://www.nanoframework.net/automatic-firmware-updates/?ref=docs>

## What targets are supported by this automatic update?

The [Visual Studio 2022 extension update manager](https://github.com/nanoframework/nf-Visual-Studio-extension/blob/main/VisualStudio.Extension-2022/AutomaticUpdates/UpdateManager.cs) handles compatible STM32 firmware packages. It checks the device and firmware, including the CLR address, before deployment; not every board or transport is guaranteed to work. Although it can select ESP32 packages, automatic ESP32 deployment is not implemented in that source. Check the installed extension version and use the appropriate manual flashing instructions for other targets.

## Can I use this if I have a custom board running my own firmware?

Not at this time. Currently this feature relies on the Cloudsmith API together with our repositories there, where we publish firmware packages. Supporting custom repos would require a standard way to access the packages storage and version querying. If you would like your board to be supported out of the box, feel free to add a PR to .NET nanoFramework nf-Community-Targets repo.

## How to prevent a board from updating if working on a custom firmware?

Disable automatic firmware updates in the nanoFramework Visual Studio extension settings before connecting or building with custom firmware. Do not rely on an artificially high `BUILD_VERSION` to protect it. The updater uses official package feeds, not arbitrary custom firmware repositories.
