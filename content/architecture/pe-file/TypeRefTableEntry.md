# TypeRefTableEntry (CLR_RECORD_TYPEREF)

The TypeRef Table consists of the following columns:

| Name      | Type                 | Description                                                                                                            |
| --------- | -------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| Name      | StringTableIndex     | Index into [string table](StringTable.md) for the name of the type; `uint16_t`.                                         |
| Namespace | StringTableIndex     | Index into [string table](StringTable.md) for the namespace; `uint16_t`.                                                |
| Scope     | TypeRefOrAssemblyRef | Encoded index into the [TypeRef table](TypeRefTableEntry.md) or the [AssemblyRef table](AssemblyRefTableEntry.md); `uint16_t`. |

The historical and newer v2 records contain these three `uint16_t` values (6 bytes). Stable v1 adds a `uint16_t` padding field after `Scope` (8 bytes).
