# FieldRefTableEntry (CLR_RECORD_FIELDREF)

The historical v2 preview FieldRef record contains the following fields in order. It is packed into 6 bytes.

| Name  | Type              | Description                                                                         |
| ----- | ----------------- | ----------------------------------------------------------------------------------- |
| Name  | StringTableIndex         | Index into the [string table](StringTable.md) for the field name; `uint16_t`. |
| Owner | CLR_EncodedTypeRefOrSpec | Encoded TypeRef or TypeSpec containing the field; `uint16_t`.                 |
| Sig   | SigTableIndex            | Index into the [signature table](SignatureTable.md) for the field type; `uint16_t`. |

In both the historical and newer v2 revisions, the owner's high bit selects TypeRef (0) or TypeSpec (1); the low 15 bits are the index. See [token encodings](Common-PE-Types-and-Enumerations.md#binary-token).

## Version differences

- **Stable v1:** `Name`, `Container`, `Sig`, then a 16-bit padding field; 8 bytes. `Container` is not the v2 TypeRef-or-TypeSpec encoding. The stable producer can encode a TypeDef or TypeRef in it.
- **Newer v2 development:** adds a `Type` string-table index (`uint16_t`) **before** `Name`, making the record 8 bytes. The processor writes the declaring type's name there. `Owner` and `Sig` retain the roles above.

See the pinned [v1 runtime](https://github.com/nanoframework/nf-interpreter/blob/c84b3747a180a42b71434068cfbc2ef413dfd30a/src/CLR/Include/nanoCLR_Types.h), [v1 producer](https://github.com/nanoframework/metadata-processor/blob/8f68a8715c3286a38a75da9dcc4a2c19edc23dab/MetadataProcessor.Shared/Tables/nanoFieldReferenceTable.cs), and [newer v2 producer](https://github.com/nanoframework/metadata-processor/blob/83916c23fee35cb01996f63cd62fb35321736425/MetadataProcessor.Shared/Tables/nanoFieldReferenceTable.cs).
