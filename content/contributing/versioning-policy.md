# Versioning policy

.NET **nanoFramework** class libraries, native implementations, firmware and PE files have related but distinct versions and compatibility markers. This page explains the v2 native contract hash and the stable v1 native methods checksum and native version.

## The rule in one line

**The native implementation must never break the contract that the managed code was built for.** Bug fixes and improvements are allowed. A breaking change starts in the C# API.

## Summary

| What | Set by | Changes when |
| --- | --- | --- |
| Class-library assembly and NuGet package version | The repository's `version.json` prefix; NBGV generates the height | Bump major/minor for managed binary compatibility changes according to the library policy; the generated height advances with commits |
| v2 native contract hash | Metadata processor | A native method signature or a field layout used by native code changes |
| v1 native methods checksum | Metadata processor | The v1 native methods contract changes |
| v1 `AssemblyNativeVersion` | Library maintainer | Bump according to the library's v1 release policy when the native methods checksum changes |
| Firmware version | Firmware repository/build | According to the firmware repository's release process |
| PE format | Framework generation | v2 PE files (`NFMRK2`) are loaded by nanoCLR 2.x and later |

These values are not interchangeable. The firmware and package versions alone do not prove compatibility. The package and firmware must use the same PE generation, and their native contract markers must match when the library contains native methods.

## Class-library package versions

- The last version component is generated from the repository's commit height by Nerdbank.GitVersioning (NBGV). Do not manually increment it for each build.
- Bump the **minor** version for a managed binary breaking change: a public API change that requires dependent libraries or applications to rebuild. Assembly references are resolved by name and major/minor version, so dependents must be rebuilt against the new package.
- Use a **major** version for a new generation or a major breaking change, following the repository's release policy.
- A change only to native implementation behavior does not require a managed package version bump if the managed contract stays unchanged.

## v2 native contract

The metadata processor computes the native contract hash. It changes when a native method is added, removed or has its signature changed, or when field layout that native code can access changes. Adding managed methods or changing method bodies does not change it.

Static field indexes are assembly-wide. Adding a static field or reordering types that have static fields can change indexes and the hash, even when no native method was edited. Review field access in native code and regenerate affected stubs.

The native code cannot break the contract that published managed code was built against. The hash does not encode behavior: it cannot detect a change to an existing native method's argument meaning, return value, side effects or use of managed fields. Therefore, a matching hash does not make a behavior-breaking native change safe.

| Allowed in native code | Not allowed in native code |
| --- | --- |
| Bug fixes | Changing an existing native method's behavior in a way managed callers can observe |
| Improvements to performance, memory use, code size or robustness | Using managed fields differently from what the managed code expects |
| Support for more targets or peripherals behind the same managed API | Removing or replacing a native method called by already-published managed assemblies |

Existing managed code should not be able to distinguish the new native implementation from the previous one, except that it works better.

### When a breaking change is needed

Start from the C# API:

1. Add a new C# API call. If native support is needed, give it a new `extern` method with its own name and signature; keep the existing native method unchanged.
2. Keep the existing API working. If the public C# API must change or be removed, bump the managed library's minor or major version so dependent assemblies are forced to update.
3. Implement the new native method in the firmware. The generated contract hash changes with the new method; release the new package and firmware together.

Never change an existing native method's behavior and rely on a version number or hash to alert consumers; neither identifies behavior changes.

### When a package or firmware must be rebuilt

| Change | New package | New firmware |
| --- | --- | --- |
| Managed-only change; native hash unchanged | Yes, if the package is distributed | No |
| Native bug fix or improvement; method signatures and fields unchanged | No | Yes |
| Native contract changes because the C# declarations or field layout changed | Yes | Yes; release matching artifacts together |

Enums shared with native code are not represented by the native contract hash. Never renumber existing values; append new values only. When an assembly contract changes, also check assemblies that derive from its types across assembly boundaries and regenerate their stubs as needed.

Libraries with native code carry the required native contract in the NuGet description and `nfnc-0x...` tag. The generated `.nuspec` uses `nfnc-$nativeContractHash$`. Firmware publishes `native_assemblies.json` with the native assemblies and hashes it contains. Compare the package tag with the firmware metadata or Device Explorer capabilities to find compatible artifacts. Class-library CI checks pull requests for native contract changes and flags when the firmware-side native declaration must be updated.

## Stable v1 native version and checksum

The stable v1 toolchain uses a native methods checksum and the `AssemblyNativeVersion` attribute rather than the v2 native contract hash. The checksum describes native methods; the native version is maintained separately by the library maintainer. When changing the v1 native methods contract, regenerate the native stubs and checksum, update the native declaration, and bump `AssemblyNativeVersion` according to that library's release process.

The v1 native version and checksum are separate from the managed package version. Do not compare a v1 checksum or native version to a v2 contract hash. See the [v1 native-version explanation](https://www.nanoframework.net/nuget-assembly-and-native-versions/) for the previous-generation workflow.

## Firmware, libraries and PE format

A library and firmware are compatible only when they use the same PE generation and, for a library with native methods, the firmware contains the corresponding native implementation and matching generation-specific marker. v2 PE files (`NFMRK2`) are loaded by nanoCLR 2.x and later; v1 and v2 PE files cannot be mixed in one deployment. Deployment tools infer the PE format from the device firmware and report format mismatches.

For v2, use the native contract hash to match a package to firmware. For v1, use the native methods checksum and `AssemblyNativeVersion`. A library without native methods does not require a native implementation, but still must use a compatible PE format and assembly references.

See [package, assembly and native versions](../architecture/guide-version-checksums.md) for how the markers are generated and checked, and the [generics preview prerequisites](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md) for selecting a compatible preview toolchain.
