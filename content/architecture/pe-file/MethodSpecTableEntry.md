# MethodSpecTableEntry (CLR_RECORD_METHODSPEC)

The MethodSpec Table (new in v2.0) consists of the following columns:

| Name          | Type                | Description                                                                                                                                                                                                                                                 |
| ------------- | ------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Method        | CLR_EncodedMethodDefOrRef | Encoded MethodDef or MethodRef that this instantiation refers to; `uint16_t`. |
| Instantiation | SigTableIndex       | Index into [signature table](SignatureTable.md) holding the instantiation signature; `uint16_t`. |
| Container     | TypeSpecTableIndex  | Producer's index into the TypeSpec table for the containing type; `uint16_t`. |

For the [pinned preview](index.md), the method's high bit selects MethodDef (0) or MethodRef (1); the low 15 bits are the index. The packed record is 6 bytes. Although the runtime declaration describes `Container` as a signature index, both the pinned producer and runtime use it as a TypeSpec table index.

Stable v1 has no MethodSpec table. The v2 development runtime retains these three fields and the 6-byte record. Its producer writes `0xFFFF` for `Container` when the declaring type has no TypeSpec. The `Instantiation` signature is described in the [v2 MethodSpec signature](SignatureTable.md#methodspec-instantiation); use the corresponding producer and runtime when interpreting this field.
