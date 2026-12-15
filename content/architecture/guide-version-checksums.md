# Package, assembly and native versions

An application depends on managed assemblies and, for libraries with native code, on native implementations included in the device firmware. Package versions, managed assembly versions, native versions and firmware versions serve different purposes; matching version numbers alone does not establish compatibility.

## What has to match

For a stable project, use a stable-compatible extension or other build tool, firmware and libraries. Generics support is a separate **public preview**: follow the [preview guide](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md) to select compatible preview firmware, Visual Studio extension and NuGet packages. The [VS Code extension](https://github.com/nanoframework/nf-VSCodeExtension) also documents stable and preview project families. Do not mix pre-generics and generics-preview libraries in the same project or solution.

Confirm that the target firmware includes the native components needed by the chosen libraries. The latest firmware or package is not necessarily compatible with every target, channel or generation.

## v1 libraries and firmware

In the stable toolchain, the native implementation is identified by a native version and a native methods checksum. A managed library can specify the required native version with `AssemblyNativeVersion`. This version is separate from the managed assembly and NuGet package versions. The target's available native assemblies and versions can be inspected with **Device Capabilities** in Visual Studio Device Explorer.

The [native-version explanation](https://www.nanoframework.net/nuget-assembly-and-native-versions/) describes how the native version is recorded and published. The current [metadata processor checksum implementation](https://github.com/nanoframework/metadata-processor/blob/main/MetadataProcessor.Shared/Utility/NativeMethodsCrc.cs) and [native stub template](https://github.com/nanoframework/metadata-processor/blob/main/MetadataProcessor.Shared/SkeletonGenerator/SkeletonTemplates.cs) show the generated checksum, lookup table and native version.

The checksum is not a complete proof of native compatibility: it cannot establish that native code behaves correctly or that every managed field layout used by native code is unchanged. Review those changes and test the matching firmware and libraries together.

## v2 generics-preview libraries and firmware

The public preview requires a generics-enabled firmware image, compatible build/deployment tools and corresponding preview libraries. Not every target or library necessarily has a preview build. Check the [preview guide](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md) for availability and Visual Studio installation constraints before migrating.

The [development metadata processor](https://github.com/nanoframework/metadata-processor/blob/83916c23fee35cb01996f63cd62fb35321736425/MetadataProcessor.Shared/Utility/NativeContract.cs) and [development runtime](https://github.com/nanoframework/nf-interpreter/blob/0d008f09a4ccded8674a7643d3617476b4e5604d/src/CLR/Startup/CLRStartup.cpp) implement a **native contract hash** for v2. This replaces the v1 native methods checksum and separate native-version comparison in this implementation. It does not imply that every preview release implements the same mechanism: the [PE format reference](pe-file/index.md) describes an older, explicitly pinned preview layout.

### How the v2 native contract hash works

- The metadata processor computes a CRC32 over the assembly name, the native method names and signatures, and the names, types and indexes of included fields used by generated native stubs. The algorithm is identified by the tag `nfNativeContract/3`. Managed method bodies are not hashed.
- Native methods are sorted by their generated class and method names and assigned dense slots. The PE method record stores the slot, and the generated native lookup table uses the same slot order.
- The processor writes the hash into the PE header and the generated native assembly declaration. Assemblies without native methods receive a zero hash and do not require a native implementation.
- At load time, the runtime compares the PE hash with the registered native assembly's hash. It rejects a mismatch and also rejects a nonzero hash when the firmware has no native implementation for that assembly.

The hash detects many native-interface and field-layout changes, but CRC32 collisions are possible. A match does not prove that native code behaves correctly or that all external dependencies are compatible. See [Native Contract Hash](pe-file/NativeContractHash.md) for the algorithm, exclusions and field-index caveats.

Managed assembly and package versions remain distinct from the native contract hash. A native implementation can change without altering the hash if its contract stays the same, but it must preserve the behavior expected by managed callers.

## Process to update a native assembly

When modifying a library with native code:

1. Select the library, metadata processor, tools and firmware sources for the same generation and compatible release.
1. Build the managed library and regenerate its native stubs. Compare the generated declarations, field indexes and lookup table with the firmware implementation; retain the generated order and, where required by the selected generation, placeholders.
1. Apply the generated changes without overwriting hand-written native code. For v1, follow the repository's `AssemblyNativeVersion` policy. For the v2 hash implementation described above, use the newly generated contract hash and dense table instead of manually choosing a native version.
1. Rebuild the firmware and managed library together. Deploy matching artifacts and test them on the relevant target, including behavior that the checksum or hash cannot verify.

See the [developer guide](../contributing/developer-guide.md#how-to-call-native-code-from-managed-code) for the stub workflow and the [versioning policy](../contributing/versioning-policy.md) for compatibility guidance.
