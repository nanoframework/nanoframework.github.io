# TypeSpecTableEntry (CLR_RECORD_TYPESPEC)

In the [pinned preview](index.md), the TypeSpec table describes composite types, including arrays and generic instantiations.

| Name | Type          | Description                                                      |
| ---- | ------------- | ---------------------------------------------------------------- |
| Sig  | SigTableIndex | Index into [signature table](SignatureTable.md) for the TypeSpec |

`Sig` is stored as `uint16_t`. This historical v2 record is 2 bytes. Stable v1 has a 4-byte record containing the signature index followed by a 16-bit padding field.

The newer v2 development record is also 4 bytes, but its second `uint16_t` is **flags**, not padding:

| Flag | Value | Meaning |
| ---- | ----- | ------- |
| `TS_Closed` | `0x0001` | No `VAR` or `MVAR` in the signature |
| `TS_OverOwnParameters` | `0x0002` | Generic instance over its own parameters in order |
| `TS_HasVar` | `0x0004` | Signature contains a type parameter |
| `TS_HasMVar` | `0x0008` | Signature contains a method parameter |
| `TS_DepthMask` | `0x0070` | Three-bit generic-instance nesting depth |
| `TS_GenericInstance` | `0x0080` | Signature is a generic instance |
| `TS_Array` | `0x0100` | Signature is an array |
| `TS_ByRefOrPointer` | `0x0200` | Signature is by-reference or a pointer |

See the [v2 runtime definition](https://github.com/nanoframework/nf-interpreter/blob/0d008f09a4ccded8674a7643d3617476b4e5604d/src/CLR/Include/nanoCLR_Types.h) and [producer](https://github.com/nanoframework/metadata-processor/blob/83916c23fee35cb01996f63cd62fb35321736425/MetadataProcessor.Shared/Tables/nanoTypeSpecificationsTable.cs).

## Signature Table Usage

`Sig` points directly to one encoded type, with no field-signature `0x06` prefix. In the historical v2 producer, common forms include:

| Type | Encoded sequence |
| ---- | ---------------- |
| Array | `DATATYPE_SZARRAY`, then the element type. |
| Type or method parameter | `DATATYPE_VAR` or `DATATYPE_MVAR`, then its one-byte position. |
| Generic instance | `DATATYPE_GENERICINST`, encoded generic type, one-byte argument count, then the encoded argument types. |
| By-reference type | `DATATYPE_BYREF`, then the element type. |

For example, `int[]` is `13 07` in this revision (`DATATYPE_SZARRAY`, `DATATYPE_I4`). A class or value type includes a compressed TypeDef/TypeRef/TypeSpec reference; see [signature type encodings](SignatureTable.md#historical-v2-type-encodings).

Stable v1 can encode arrays but has no v2 generic type forms. Newer v2 handles additional cases, including nested generic arguments and modifiers. The historical writer emits `DATATYPE_VAR` for an array element that is a generic parameter, even for a method parameter; consult the matching writer for edge cases rather than assuming these outlines are a complete grammar.
