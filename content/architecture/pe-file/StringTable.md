# String table

The string table stores strings used by an assembly's metadata and bytecode. This page compares the source revisions listed in [versions and scope](index.md#versions-and-scope); it is not a guarantee about every preview release.

## Local strings and indexes

The pinned producers write local strings as UTF-8 bytes followed by a zero byte. A local `StringTableIndex` is a `uint16_t` **byte offset** from the beginning of the assembly's string table, not a row number. Offset zero contains the empty string.

For example, a local blob containing the empty string followed by `A` and `é` can be represented as:

| Offset | Bytes | Value |
| ------ | ----- | ----- |
| `0` | `00` | Empty string |
| `1` | `41 00` | `A` |
| `3` | `C3 A9 00` | `é` |

This example shows locally stored strings, not necessarily what the producer chooses for those values in a real assembly. The newer v2 producer can reuse a suffix of another local string, so offsets need not point to the beginning of a separately emitted entry.

## Shared strings and versions

The producer can use predefined shared-string IDs instead of emitting a local string. IDs are assigned downwards from `0xFFFF`; the matching runtime resolves them against its own shared-string data. Consequently, `0xFFFF` is **not** a universal absent-string marker: interpret it according to the containing field and format revision.

Stable v1 and the historical v2 preview use string-table version 1. In these producers, the documented bytecode-writer path disables shared constants for string literals. The newer v2 development producer and runtime use version 2; the producer can use shared IDs for IL literals, keeps assembly names local, and handles the `0xFFFF` null-attribute-string sentinel specially. The runtime validates `stringTableVersion` in the assembly header. Use a matching producer and runtime; `NFMRK2` alone does not identify the shared table or its encoding.

## Sources

- Stable v1 [string writer](https://github.com/nanoframework/metadata-processor/blob/8f68a8715c3286a38a75da9dcc4a2c19edc23dab/MetadataProcessor.Shared/Tables/nanoStringTable.cs) and [runtime lookup](https://github.com/nanoframework/nf-interpreter/blob/c84b3747a180a42b71434068cfbc2ef413dfd30a/src/CLR/Core/StringTable.cpp).
- Historical v2 [string writer](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/MetadataProcessor.Core/Tables/nanoStringTable.cs), [UTF-8 serialization](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/MetadataProcessor.Core/Endianness/nanoBinaryWriter.cs) and [runtime lookup](https://github.com/nanoframework/nf-interpreter/blob/b60a6d6ccda11a0a64c81a3ab00f5adb5de25219/src/CLR/Core/StringTable.cpp).
- Newer v2 [string writer](https://github.com/nanoframework/metadata-processor/blob/83916c23fee35cb01996f63cd62fb35321736425/MetadataProcessor.Shared/Tables/nanoStringTable.cs) and [runtime lookup](https://github.com/nanoframework/nf-interpreter/blob/0d008f09a4ccded8674a7643d3617476b4e5604d/src/CLR/Core/StringTable.cpp).
