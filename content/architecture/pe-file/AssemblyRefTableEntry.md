# AssemblyRefTableEntry (CLR_RECORD_ASSEMBLYREF)

The assembly Reference table contains references to other assemblies. The runtime will lookup the assembly by name and version when resolving the reference to an assembly header. A reference is satisfied by the assembly with the same name and the same major and minor version numbers (build and revision numbers are not compared).

The format of the AssemblyRefTableEntry is as follows:

| Name    | Type             | Description                                                                                   |
| ------- | ---------------- | --------------------------------------------------------------------------------------------- |
| Name    | StringTableIndex | Index into the string table for the referenced assembly name; `uint16_t`. |
| Version | VersionInfo      | Assembly version: four `uint16_t` components. Major and minor are checked at runtime. |

In the historical and newer v2 revisions, `Name` is a `uint16_t` string index followed immediately by the 8-byte `VersionInfo` (10 bytes total). Stable v1 inserts a `uint16_t` padding field between them (12 bytes total).
