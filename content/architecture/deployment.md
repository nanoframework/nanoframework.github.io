# Packaging, versioning and deployment

## About this document

This document describes how your application and the .NET **nanoFramework** components required for your application are packaged and deployed to a hardware device. It also describes the versioning system used to relate the packages.

Use a consistent generation of firmware, managed libraries and build/deployment tools. The generics-enabled v2 firmware and libraries are a **public preview**, not an automatic upgrade for stable projects. The [preview prerequisites](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md) describe the compatible firmware, Visual Studio extension and NuGet packages; see the [VS Code extension documentation](https://github.com/nanoframework/nf-VSCodeExtension) for its project-family support.

## Components

For the purpose of this description, the general [architecture](index.md) of a .NET **nanoFramework** application is presented in a different way.

![Software components and flash memory](../../images/architecture-deployment-components.png)

The .NET **nanoFramework** makes it possible to write your application and class libraries in .NET and hides the device dependent implementation details as much as possible. Your application typically consists of a .NET application and perhaps one or more class libraries. If you have special requirements that are not covered by the .NET **nanoFramework** and make use of native/device specific libraries, your application can include a library component that has an implementation that is partly .NET and partly native.

The .NET **nanoFramework** itself is split into multiple components that can be selected for use in an application. Many components have an implementation that is partly .NET and partly native. The native implementation uses third party libraries for some of the functionality. Some part of the native implementation is device specific as it has to use the appropriate SDK to interact with the microcontroller.

Ultimately your application has to be deployed to the device, by writing the software to the flash memory of the microcontroller. The content of the flash memory can be divided into four sections: a booter that is used to start up the device and that is independent of the application, a section that is reserved for the .NET **nanoFramework** runtime (CLR), a section where the application will be deployed and some space to store extra files. The latter is only available for devices where the flash memory is sufficiently large.

## Packaging and distribution of the nanoFramework components

Each of the .NET **nanoFramework** components has a class library as .NET implementation. The library is compiled to a .dll file for use in development environments and a [.pe file](pe-file.md) that can be run on the device. Each library is distributed as a [NuGet package](class-libraries.md).

![Managed components are distributed via NuGet](../../images/architecture-deployment-managed-components.png)

You select the NuGet packages required for your application and class libraries. The packages will ultimately be deployed to the device as part of your application. Framework class libraries that are not necessary for your application are not deployed to the device and do not take up space in flash memory.

The native implementation of the .NET **nanoFramework** components are not packaged individually. Instead a selection of components is combined with the third party and device specific libraries into a single package. That package is deployed to the device as nanoFramework CLR. It is in other documentation also referred to as *target*, as it determines what functionality your application can use.

![Native components are packaged as runtime](../../images/architecture-deployment-clr-deployment.png)

For each device there are one or more of such packages. The selection of the components depends on the capabilities of a device. E.g., the native component of the nanoFramework.Device.Can component is omitted if the device does not have hardware support for a Can bus. The nanoFramework.Device.Bluetooth is only included for devices that have a sufficient amount of flash memory.

If your application does not have a native component, you'll use one of the pre-packaged runtimes/targets. There are both [reference](../reference-targets) and [community](../community-targets) targets. The targets are made available from an [online repository](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images/packages/) and should be deployed to the device using the [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher) tool. The *nanoff* tool also makes sure that an appropriate booter is present.

Apart from the *.bin* file that is deployed to the device, the package containing the runtime may also contains additional (device dependent) information that is used in the deployment process. Such as the partition of the flash memory in sections for the runtime, managed code and additional files.

## Native application component or custom runtime

In the .NET **nanoFramework** architecture all native components have to be part of a runtime/target, and a device can only have one runtime installed. If your application has a native component, or if you don't want to use a pre-packaged runtime but want to make your own selection of components to include, you'll have to create an application-specific runtime. It should be deployed to the device using the [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher) tool.

![Native application components are packaged as runtime](../../images/architecture-deployment-clr-deployment.png)

Once a native component of your application is part of the runtime, it is treated in the same way as the native .NET **nanoFramework** components. The framework does not make a distinction between framework and non-framework native components.

## Packaging and distribution of the .NET application and libraries

The .NET components of your application and the .NET **nanoFramework** framework components included via NuGet packages can be deployed to the device in three phases of the development cycle.

The first stage is during the development of the class libraries. The .NET **nanoFramework** framework supports (unit) testing of class libraries (not applications). The [test platform](../unit-test) deploys the [.pe files](pe-file.md) of the class libraries and a unit test launcher to the device and executes the tests.

![Deployment of class libraries for testing](../../images/architecture-deployment-application-test.png)

The second stage is during the development of the integrated application. The .NET **nanoFramework** framework supports debugging of an application. The debugger that is part of the Visual Studio extension deploys the [.pe files](pe-file.md) of the application and all referenced class libraries to the device and runs the application.

![Deployment of class libraries for debugging](../../images/architecture-deployment-application-debug.png)

The last stage is the deployment of the final application. As part of the build process the application and referenced class libraries are packaged in an application.bin package. That package should be deployed to the device with the [nanoff](https://github.com/nanoframework/nanoFirmwareFlasher) tool. The tool also allows for the deployment of additional files, if the device supports that.

![Deployment of the final application](../../images/architecture-deployment-application-final.png)

The *nanoff* tool supports the deployment of the runtime/target and application in one go or in separate operations. Separate operations are required for testing and debugging: the test platform and debugger only deploy an application, the runtime and additional files should already be present on the device.

Deployment can involve flash erase and write cycles. Endurance depends on the device and flash region; consult the target's documentation and consider the expected number of development and production updates.

## Component versioning and consistency checks

A deployed application consists of many elements: the managed application components, referenced .NET **nanoFramework** class libraries, and a runtime with native application and framework components. The elements cannot be independently selected. The managed application depends on specific versions of the managed framework components. For each component the managed implementation is based on a specific version of the native component. A runtime contains a specific version of each native component. As native components share libraries and SDKs, a runtime cannot be composed of components of arbitrary versions.

The various elements are selected and incorporated at different moments in the build and deployment process, so the is no automatic guarantee that the element versions match in the deployed application and runtime. The framework uses a versioning system to enable the verification of the consistency of the components in the application and runtime.

![Version-based references between components](../../images/architecture-deployment-versioning.png)

Before deploying, the managed and native implementations must match:

| Element | Required match |
| --- | --- |
| Managed assemblies | The PE format must match the firmware generation. Do not mix PE formats. |
| Assembly references | A reference is resolved by an assembly with the same name and the same major and minor version numbers. |
| Native methods | An assembly with native methods must have a native counterpart in the runtime with the matching native version and checksum for v1, or the matching native contract hash for v2. |
| Native components | The firmware must include every native component required by the application. |

The Visual Studio extension preview and nf-debugger deployment compatibility code check the PE format, ensure the PE files are not a mix of formats, verify native counterparts and their hashes, and resolve assembly references before deployment. At load time, the runtime rejects a native assembly whose hash does not match the firmware declaration and prevents the application from running when an assembly reference cannot be resolved. The stable extension checks the native methods checksum against the value reported by the device.

*nanoff* does not perform these deployment compatibility checks; it flashes the files it is given. Always select packages compatible with the target firmware and verify the runtime native components before flashing. A mismatch can prevent deployment or application loading.

## Interdependency of tools and runtimes

The description so far may give the impression that the .NET **nanoFramework** tools that support the packaging and deployment are independent of the packages the tools work with. That is not the case, there are a few interdependencies.

All tools except *nanoff* (and *nanoff* for additional files) do not write directly to the flash memory of a device. Instead they use a limited part of the [wire protocol](wire-protocol.md) to send the *.pe*-files to the device, and the (already deployed) runtime writes to flash memory. The tool and the deployed runtime have to have the same perception that part of the wire protocol; (breaking) changes in the protocol may lead to incompatibility of tools and runtimes. Fortunately the wire protocol is very stable and changes are few and far between.

The *nanoff* tool has some hard-coded logic to select the most suitable pre-packaged runtime/target for a particular device. The runtime package does not contain sufficient information to link the (device manufacturer's specific) description that a device provides to the *nanoff* tool to the suitability of the runtime. E.g., a runtime may target a particular model of microcontroller, but if the microcontroller is part of a development kit, *nanoff* may receive an identification of the kit when querying the device instead of an identification of the microcontroller. If new pre-packaged runtimes/targets become available, the *nanoff* tool may require an update. The selection mechanism can always be bypassed by explicitly specifying the runtime/target to deploy.
