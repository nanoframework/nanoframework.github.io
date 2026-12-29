# Updating File System during Visual Studio code deployment

> [!NOTE]
>
> This document is based on this [Discord Announce](https://discord.com/channels/478725473862549535/481780524864503828/1317131756369088574)

This method complements deploying files during the [flash process using nanoff](https://github.com/nanoframework/nanoFirmwareFlasher?tab=readme-ov-file#deploy-file-to-device-storage). It is intended to facilitate development. For deployments at scale, we recommend the nanoff method.

## Can I update the internal filesystem of an ESP32 (or any other board that supports it) during deployment?

Yes, you can!

To do that, set the property `Build action` to `Content` and `Copy to output directory` to `Copy always`.

![File property tab](../../images/faq/flashing-filesystem-image1.png)

## Folder structure are supported?

Yes, by default deployment maintains the folder structure starting from the project root.

For example, place a file named "favicon.ico" in the project root and set the two properties as described. The internal storage will contain:

```txt
I:\favicon.ico
```

If you put that file in your project's "webapp" folder, the internal storage will follow the same structure:

```txt
I:\webapp\favicon.ico
```

To change the storage path of a file, set `NF_StoragePath` metadata on the file definition in the project file.
To do that, right-click the project entry and select `Unload project`. Visual Studio will open the project file.
In this file, find the `Content` entry for your file and add the `NF_StoragePath` tag as in this example:

```xml
<Content Include="webapp\index.html">
  <CopyToOutputDirectory>Always</CopyToOutputDirectory>
  <NF_StoragePath>I:\newindex.html</NF_StoragePath><!-- now this file will be copied under the root of I:\ and rename the file to newindex.html -->
</Content>
```

## Can I erase all files before deploy?

Not during deployment itself.

You cannot erase the internal storage every time you press `F5` or deploy your code, but you can erase it by reflashing the firmware with the `--masserase` option of the `nanoff` CLI, for example:

```sh
nanoff --platform esp32 --serialport COM3 --update --masserase --target ESP32_S3_BLE
```
