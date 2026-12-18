# Versioning policy

.NET **nanoFramework** class libraries, native implementations, firmware and NuGet packages have related but distinct versions. Maintain compatibility with already published managed code, and follow the versioning and release process of the repository being changed.

## Stable and generics-preview components

Stable projects and the generics-enabled public preview require compatible firmware, libraries and tooling. Do not mix pre-generics and preview libraries in a project or solution. See the [generics preview prerequisites](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md) for the Visual Studio extension, firmware and NuGet requirements; the [VS Code extension](https://github.com/nanoframework/nf-VSCodeExtension) documents its project families.

The newer v2 development implementation uses a generated [native contract hash](../architecture/pe-file/NativeContractHash.md) and dense native slots. This does not replace the stable native-version and checksum workflow or describe every preview build.

## Class libraries

- Follow the repository's versioning configuration and review managed API changes for compatibility with dependent assemblies.
- Treat changing or removing an existing public API as a potential breaking change; coordinate the required version and dependent-library updates with maintainers.
- The package version does not by itself prove compatibility with a particular device. Check the target's included native assemblies and the required native versions.

## Native code

Keep the behavior expected by existing managed callers. Bug fixes and improvements should not silently change the meaning of parameters, return values, side effects or fields used by native code. Where an incompatible change is necessary, coordinate changes to the managed API, native implementation, library and firmware.

For stable libraries, maintain `AssemblyNativeVersion` according to the library's release process and update the generated native checksum, lookup table and declarations when needed. These are separate from the managed package version. See [package, assembly and native versions](../architecture/guide-version-checksums.md) and the [developer guide](developer-guide.md#how-to-call-native-code-from-managed-code).

For the newer v2 implementation, regenerate the native stubs and use the generated contract hash and slot table with matching firmware. The hash covers native signatures and included field layouts rather than native behavior; collisions are possible. Coordinate and test changes even when the hash remains unchanged.

The checksum does not validate native behavior or all field-layout dependencies. Review those dependencies, regenerate stubs and test the matching managed and native changes together. Never assume that a native-only change or a managed-only change automatically requires no compatibility review.

## Firmware and class libraries

Select packages and firmware for the same generation and compatible release channel, and ensure the target includes every required native component. A newer stable firmware image cannot be assumed to support a generics-preview package, and a preview image cannot be assumed to support a pre-generics library. Availability and compatibility vary by target and package.

When diagnosing a mismatch, compare the package's native requirements with the native assemblies reported by the target, then use the diagnostics for the selected extension or test adapter. See the [troubleshooting guide](../getting-started-guides/trouble-shooting-guide.md).

## PE format

Use the PE format and toolchain required by the selected firmware generation. The [PE format reference](../architecture/pe-file/index.md) describes a pinned generics-preview implementation rather than every stable or preview release.
