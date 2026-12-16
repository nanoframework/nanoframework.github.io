# AttributeTableEntry (CLR_RECORD_ATTRIBUTE)

The Attribute table contains entries with the following structure

| Name        | Type           | Description                                                                                |
| ----------- | -------------- | ------------------------------------------------------------------------------------------ |
| OwnerType   | TableKind      | One of `TableKind::TypeDef`, `TableKind::MethodDef`, or `TableKind::FieldDef`; `uint16_t`. |
| OwnerIndex  | TableIndex     | Index into the table specified by OwnerType; `uint16_t`.                                  |
| Constructor | CompressedMethodToken | Compressed method token for the attribute constructor; `uint16_t`.                |
| Data        | SigTableIndex  | Index into the signature table that defines the parts of the attribute; `uint16_t`.        |

## Signature Table Usage

`Data` is a byte offset into the [signature table](SignatureTable.md). The following describes the common outer layout used by the current stable v1 and v2 preview producers, not the complete ECMA-335 attribute blob format:

1. Constructor argument values in declaration order. The constructor's method signature supplies their count; the blob has no separate fixed-argument count.
2. A little-endian `uint16_t` count of named fields and properties.
3. Named fields, sorted by name, followed by named properties, sorted by name. Each has a one-byte kind (`0x53` field or `0x54` property), a little-endian `uint16_t` string-table ID for its name, and an encoded value.

For common primitive values, the writer emits a one-byte **attribute serialization type**, followed by the value. These tags are not the `NanoCLRDataType` values used in method and TypeSpec signatures. A Boolean uses tag `0x02` and a byte containing `0` or `1`; an `int` uses tag `0x08` and a little-endian signed 32-bit value. A string uses tag `0x0E` and a `uint16_t` string-table ID, not inline UTF-8.

For example, a constructor with one Boolean argument `true` and no named arguments produces `02 01 00 00`. An attribute with no constructor arguments and no named arguments produces `00 00`.

Value encodings and runtime support differ by branch. V1 writes characters as 16-bit values; v2 also writes a `uint16_t` but adds explicit null-string, enum and array encodings. Both the v1 and current v2 runtime parsers reject named-property assignment, even though their producers can serialize named properties. The complete branch-specific value rules are in [Custom attribute signatures](SignatureTable.md#custom-attribute-signatures); consult the matching producer and runtime rather than assuming every emitted value is accepted.
