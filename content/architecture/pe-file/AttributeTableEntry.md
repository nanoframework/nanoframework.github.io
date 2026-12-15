# AttributeTableEntry (CLR_RECORD_ATTRIBUTE)

The Attribute table contains entries with the following structure

| Name        | Type           | Description                                                                                |
| ----------- | -------------- | ------------------------------------------------------------------------------------------ |
| OwnerType   | TableKind      | One of `TableKind::TypeDef`, `TableKind::MethodDef`, or `TableKind::FieldDef`; `uint16_t`. |
| OwnerIndex  | TableIndex     | Index into the table specified by OwnerType; `uint16_t`.                                  |
| Constructor | CompressedMethodToken | Compressed method token for the attribute constructor; `uint16_t`.                |
| Data        | SigTableIndex  | Index into the signature table that defines the parts of the attribute; `uint16_t`.        |

## Signature Table Usage

(TODO: Define valid signature table sequences for an attribute)
