# Signature table

The signature table is a byte blob referenced by metadata records. `SigTableIndex` is a `uint16_t` offset into this blob, not a row number. The pinned producers can reuse an existing matching byte sequence, including a sequence within another signature, so consumers must use the referenced offset and the grammar for that field rather than assume unique, length-prefixed records.

Some fields use `0xFFFF` as an absent-signature sentinel; for example, the pinned producers use it when there are no local variables. Interpret each index according to its containing record.

## Selected encodings

The following describes the [historical v2 preview producer](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/MetadataProcessor.Core/Tables/nanoSignaturesTable.cs):

| Usage | Serialized sequence |
| ----- | ------------------- |
| Field signature | `0x06`, then the encoded field type. |
| Method signature | Calling-convention byte, generic-parameter count byte when the producer identifies a generic method, parameter-count byte, encoded return type, then each encoded parameter type. |
| Local variables | Encoded type for each local; the method record supplies the local count. |
| MethodSpec | `0x0A`, generic-argument count byte, then encoded argument types. |
| Interface list | Interface-count byte, then encoded type references. |
| Field default | Little-endian `uint16_t` byte count, then the supplied raw bytes. |
| Generic parameter list | A `GENERICINST` serialization tag and one-byte parameter table ID per resolved parameter; this writer does not emit a count. |

For these historical producer calls, empty local-variable, interface, generic-parameter and default-value collections use `0xFFFF` rather than an empty sequence. The generic-parameter writer has an unfinished path when the ID cannot be resolved; its output must not be interpreted as a complete constraints grammar.

## Historical v2 type encodings

The type writer uses one-byte `NanoCLRDataType` values, which are not the ECMA element-type values or the attribute serialization tags. Examples include `DATATYPE_VOID` = `0x00`, `DATATYPE_I4` = `0x07`, and `DATATYPE_SZARRAY` = `0x13`.

For a class or value type, the type byte is followed by a compressed token. The writer forms `(index << 2) | tag`, with tags 0, 1 and 2 for TypeDef, TypeRef and TypeSpec respectively. Values up to `0x7F` use one byte; up to `0x3FFF` use two bytes, most significant first with `0x80` in the first byte; larger values use four bytes, most significant first with `0xC0` in the first byte. For example, TypeRef index 3 becomes `(3 << 2) | 1 = 0x0D`, encoded as `0D`.

For arrays, generic parameters and generic instances, see [TypeSpec](TypeSpecTableEntry.md#signature-table-usage). See [method signatures](MethodDefTableEntry.md#signature-table-usage) and [attribute signatures](AttributeTableEntry.md#signature-table-usage) for concrete examples and their separate counts.

The historical `WriteTypeInfo` prepends `0x00` for an optional modifier and then emits the type; its comment leaves the modifier meaning unresolved. For by-reference types it writes `DATATYPE_BYREF` followed by the element's type. A generic instance contains the encoded generic type, a one-byte argument count and each encoded argument. The array-specific branch writes `DATATYPE_VAR` for a generic parameter element even when that parameter belongs to a method. These are producer behaviors, not claims that all forms are supported by the matching runtime.

The same writer serializes custom attributes separately: constructor values, a little-endian `uint16_t` named-argument count, then sorted named fields and properties. Primitive values use attribute serialization tags rather than CLR type bytes. The historical writer's `System.Type` case stores the type's full name as a string-table ID; the matching runtime has limitations described in [AttributeTableEntry](AttributeTableEntry.md#signature-table-usage).

These are outlines, not a complete grammar. Type encodings, compressed tokens, attribute arguments, modifiers and generic forms require the corresponding producer and runtime source. In particular, the historical MethodSpec writer applies `GetElementType()` to each generic argument, whereas the [newer v2 writer](https://github.com/nanoframework/metadata-processor/blob/83916c23fee35cb01996f63cd62fb35321736425/MetadataProcessor.Shared/Tables/nanoSignaturesTable.cs) passes the argument itself. Do not apply one revision's generic rules to all v2 images.

The [stable v1 producer](https://github.com/nanoframework/metadata-processor/blob/8f68a8715c3286a38a75da9dcc4a2c19edc23dab/MetadataProcessor.Shared/Tables/nanoSignaturesTable.cs) has no v2 GenericParam or MethodSpec tables. For a specific format, check its writer and matching runtime; the `NFMRK2` marker alone does not distinguish the historical and newer v2 implementations.

The remaining signature forms are not yet specified here. In particular, do not use this page as a complete decoder for custom attributes, TypeSpec or generic constraints.
