# Package, assembly and native versions

Much of .NET **nanoFramework** consists of C# classes that call methods in native C++ assemblies. The managed assembly and its native implementation must agree on their interface. This page describes v2 PE files (`NFMRK2`, nanoCLR 2.x and later), which use a generated native contract hash. The previous generation used a native methods checksum and `AssemblyNativeVersion`; see [v1 libraries and firmware](#v1-libraries-and-firmware) at the end.

## What has to match

| What | Rule | Checked by |
| --- | --- | --- |
| An assembly that references another assembly | Same assembly name and same major and minor version numbers | NuGet/MSBuild, deployment tools and nanoCLR at load |
| An assembly with native methods and its native implementation | Same native contract hash | Deployment tools and nanoCLR at load |
| PE files and firmware | PE format must be one the firmware loads; do not mix formats | Deployment tools and nanoCLR at load |

The NuGet package version, firmware version and native contract hash are independent. Matching version numbers alone does not establish compatibility.

## v2 native contract hash

The metadata processor computes the hash from the managed assembly's native interface. It changes when a native `InternalCall` method is added, removed or has its signature changed, or when field layout accessible to native code changes. Native code reads and writes fields by index.

Adding a managed method or class, adding a private helper, or changing a managed method body does not change the hash. Static field indexes are assembly-wide and follow type order in the PE: adding a static field or reordering types with static fields can change indexes and the hash. Assemblies without native methods have a zero hash and need no native implementation.

For the algorithm and exclusions, see [Native Contract Hash](pe-file/NativeContractHash.md).

### How the hash is generated

The metadata processor (MDP) runs after the managed assembly builds. It generates C++ stubs for methods declared with `MethodImplOptions.InternalCall` and emits the native assembly declaration with its hash. For example, the generated declaration in the native assembly source can look like:

```cpp
const CLR_RT_NativeAssemblyData g_CLR_AssemblyNative_nanoFramework_System_IO_Hashing =
{
    "nanoFramework.System.IO.Hashing",
    0x639F123B,
    method_lookup,
    ARRAYSIZE(method_lookup)
};
```

The hash is also embedded in the Portable Executable (PE) file and published in the NuGet package description and tags. `method_lookup` contains entries for native methods in native-slot order; adding a managed-only method does not add an entry.

### Updating a native assembly

1. Build the managed assembly so MDP generates the updated stubs and hash.
2. Copy the relevant stub changes and new hash into the corresponding `nf-interpreter` native files. Do not overwrite those files; they may contain platform or conditional code not present in the generated stubs.
3. Implement the native method and test the managed assembly with firmware containing the matching native declaration.

There is no native version to bump for v2. If the hash in the firmware declaration does not match the assembly's hash, deployment tools report the mismatch and nanoCLR refuses to load the assembly.

**The native implementation must never break the contract that the managed code was built for.** Bug fixes and improvements are allowed when managed callers cannot observe a behavior change other than the improvement. The hash covers native signatures and fields, not method behavior, so it cannot detect changed argument meaning, return values, side effects or use of managed fields.

If a breaking change is needed, start from the C# API: add a new API and a new native method if needed, keep the old API working, and bump the managed library version if its public API breaks. The new native method changes the hash. See the [versioning policy](../contributing/versioning-policy.md).

## Assembly references and minor versions

Assembly references are resolved by name and by the referenced assembly's major and minor version. Build and revision numbers are not compared. A minor version bump therefore signals a managed binary breaking change: dependent libraries and applications must be rebuilt against the new package. Native implementation changes do not use a managed package version bump when they preserve the managed contract.

## NuGet package versions and native tags

Class-library repositories use Nerdbank.GitVersioning (NBGV). The repository's `version.json` sets the version prefix, while NBGV generates the commit height for package versions. The height increases with commits; it is not necessarily a build number that starts at 1 or increases by exactly 1. Update the version prefix for a managed breaking change according to the library's release policy.

Packages for libraries with native code include the required native contract hash in their description and an `nfnc-0x...` tag. For example:

- Description: *This package requires a target with mscorlib native contract hash 0x532E6934.*
- Tag: `nfnc-0x532E6934`

The package `.nuspec` files generate this tag with `nfnc-$nativeContractHash$`. The class-library checksum template in `nf-tools` relies on this tag to find the native contract hash in published packages.

Packages carrying the same native tag were built against the same native contract. Compare the package's tag with the native assembly hash in the target firmware to find compatible artifacts.

Class-library pull request CI compares the generated hash with the latest published package and flags a change that requires the corresponding native declaration in `nf-interpreter` to be updated before package release.

## Firmware versions and native assemblies

Firmware versions are independent of assembly versions. Each firmware package publishes a `native_assemblies.json` containing the native assembly names and hashes, target name and nanoCLR version. The device reports the same native assembly information; Visual Studio Device Explorer's **Device Capabilities** view also displays it.

## v1 libraries and firmware

The previous generation used a native methods checksum and a separate native version:

- nanoCLR 1.x firmware and v1 PE files use the native methods checksum and `AssemblyNativeVersion`. A library maintainer set the `AssemblyNativeVersion` attribute and bumped it when the checksum changed, following that library's release process.
- nanoCLR 2.x and later load v2 PE files (`NFMRK2`) and use the native contract hash. They do not load v1 PE files.
- Deployment tools infer the PE format from the device's nanoCLR version. They prevent mixed-format deployments and report when libraries and firmware belong to different generations.
- A v1 checksum or native version is not comparable to a v2 contract hash. Use the marker and tooling appropriate for the firmware generation.

For the previous-generation workflow, see the [native-version explanation](https://www.nanoframework.net/nuget-assembly-and-native-versions/).
