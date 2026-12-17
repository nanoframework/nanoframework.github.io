# FieldDefTableEntry (CLR_RECORD_FIELDDEF)

The FieldDef Table consists of the following columns:

| Name         | Type             | Description                                                                                |
| ------------ | ---------------- | ------------------------------------------------------------------------------------------ |
| Name         | StringTableIndex | Index into [string table](StringTable.md) for the name of the field; `uint16_t`. |
| Sig          | SigTableIndex    | Index into [signature table](SignatureTable.md) describing the field type; `uint16_t`. |
| DefaultValue | SigTableIndex    | Index into [signature table](SignatureTable.md) describing the initial value; `uint16_t`. |
| Flags        | uint16_t         | Flags defining intrinsic attributes and access modifiers for the field                     |

These are the four fields of the historical v2 preview and stable v1 records, each 8 bytes. The newer v2 development record adds a `Type` string-table index (`uint16_t`) before `Name`, holding the declaring type's name; the resulting record is 10 bytes. See the [v2 producer](https://github.com/nanoframework/metadata-processor/blob/83916c23fee35cb01996f63cd62fb35321736425/MetadataProcessor.Shared/Tables/nanoFieldDefinitionTable.cs).
