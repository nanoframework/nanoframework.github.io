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

(TODO: Define valid signature table sequences for a TypeSpec)
