# MethodRefTableEntry (CLR_RECORD_METHODREF)

The MethodRef table contains entries with the following structure

| Name      | Type                | Description                                                                         |
| --------- | ------------------- | ----------------------------------------------------------------------------------- |
| Name      | StringTableIndex         | Index into [string table](StringTable.md) for the method name; `uint16_t`. |
| Owner     | CLR_EncodedTypeRefOrSpec | Encoded TypeRef or TypeSpec containing the method; `uint16_t`. |
| Sig       | SigTableIndex            | Index into [signature table](SignatureTable.md) for the method signature; `uint16_t`. |

For the [pinned preview](index.md), the owner's high bit selects TypeRef (0) or TypeSpec (1); the low 15 bits are the index. `0xFFFF` means no owner. See [token encodings](Common-PE-Types-and-Enumerations.md#binary-token).

The newer v2 development runtime uses the same three-field, 6-byte layout and owner encoding. Stable v1 instead uses `Name`, `Container`, `Sig`, and a `uint16_t` padding field, for 8 bytes; do not decode its `Container` as a v2 TypeRef-or-TypeSpec reference.
