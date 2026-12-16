# AttributeTableEntry (CLR_RECORD_ATTRIBUTE)

The Attribute table contains entries with the following structure

| Name        | Type           | Description                                                                                |
| ----------- | -------------- | ------------------------------------------------------------------------------------------ |
| OwnerType   | TableKind      | One of `TableKind::TypeDef`, `TableKind::MethodDef`, or `TableKind::FieldDef`; `uint16_t`. |
| OwnerIndex  | TableIndex     | Index into the table specified by OwnerType; `uint16_t`.                                  |
| Constructor | CompressedMethodToken | Compressed method token for the attribute constructor; `uint16_t`.                |
| Data        | SigTableIndex  | Index into the signature table that defines the parts of the attribute; `uint16_t`.        |

## Signature Table Usage

`Data` is a byte offset into the [signature table](SignatureTable.md). The following describes the pinned producers' common outer layout, not the complete ECMA-335 attribute blob format:

1. Constructor argument values in declaration order. The constructor's method signature supplies their count; the blob has no separate fixed-argument count.
2. A little-endian `uint16_t` count of named fields and properties.
3. Named fields, sorted by name, followed by named properties, sorted by name. Each has a one-byte kind (`0x53` field or `0x54` property), a little-endian `uint16_t` string-table ID for its name, and an encoded value.

For common primitive values, the writer emits a one-byte **attribute serialization type**, followed by the value. These tags are not the `NanoCLRDataType` values used in method and TypeSpec signatures. A Boolean uses tag `0x02` and a byte containing `0` or `1`; an `int` uses tag `0x08` and a little-endian signed 32-bit value. A string uses tag `0x0E` and a `uint16_t` string-table ID, not inline UTF-8.

For example, a constructor with one Boolean argument `true` and no named arguments produces `02 01 00 00`. An attribute with no constructor arguments and no named arguments produces `00 00`.

The value encodings and runtime support differ by revision. Stable v1 and the historical v2 writer use `BinaryWriter.Write(char)` for characters; newer v2 writes a `uint16_t`. Newer v2 also has explicit null-string, enum and array handling. The historical v2 runtime's attribute parser rejects named properties in its named-value path; a sequence emitted by a producer is not a guarantee that every reader supports it. Consult the matching [stable v1 writer](https://github.com/nanoframework/metadata-processor/blob/8f68a8715c3286a38a75da9dcc4a2c19edc23dab/MetadataProcessor.Shared/Tables/nanoSignaturesTable.cs), [historical v2 writer](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/MetadataProcessor.Core/Tables/nanoSignaturesTable.cs), [historical v2 reader](https://github.com/nanoframework/nf-interpreter/blob/b60a6d6ccda11a0a64c81a3ab00f5adb5de25219/src/CLR/Core/TypeSystem.cpp) and [newer v2 writer](https://github.com/nanoframework/metadata-processor/blob/83916c23fee35cb01996f63cd62fb35321736425/MetadataProcessor.Shared/Tables/nanoSignaturesTable.cs) for other argument forms.
