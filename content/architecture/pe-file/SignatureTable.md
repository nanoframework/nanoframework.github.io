# Signature table

The signature table is a byte blob referenced by metadata records. A `SigTableIndex` is a `uint16_t` byte offset into this blob, not a row number. Producers can reuse an existing matching byte sequence, including one embedded within another signature. Consumers must interpret an offset using the containing field's grammar; signatures are not generally length-prefixed.

This reference distinguishes stable v1 from v2 preview. The v1 sources are in the `main` branch of both `metadata-processor` and `nf-interpreter`; the v2 preview sources are in their `develop` branches. An older v2 generics-preview snapshot also uses `NFMRK2`, so the marker alone does not distinguish it from the current v2 preview format.

Some metadata fields use `0xFFFF` to indicate that no signature is present. This is field-specific; for example, it marks a method with no locals or a generic parameter with no constraints.

## Signature forms

| Use | Stable v1 | V2 preview |
| --- | --- | --- |
| FieldDef / FieldRef | `0x06`, then the field type. | Same. |
| MethodDef / MethodRef | Calling-convention byte, parameter-count byte, return type, then parameter types. | Calling-convention byte, generic-parameter count if the generic bit is set, parameter-count byte, return type, then parameter types. |
| Method locals | One encoded type per local; the method record supplies the count. `0xFFFF` when empty. | Same. |
| TypeSpec | One encoded type, with no field-signature prefix. | Same; the TypeSpec record also carries v2 flags. |
| TypeDef interfaces | Interface-count byte, then one compressed type reference per interface. | Same. |
| Field default | Little-endian `uint16_t` byte length, then the supplied raw bytes. `0xFFFF` when absent. | Same. |
| GenericParam constraints | No GenericParam table. | Constraint-count byte, then one encoded type per constraint. `0xFFFF` when there are none. |
| MethodSpec instantiation | No MethodSpec table. | `0x0A`, generic-argument count byte, then one encoded type per argument. |
| Custom attribute | Constructor values, then a little-endian named-argument count and named values. | Same outer layout; value encodings differ in the cases described below. |

For table layouts, see [MethodDef](MethodDefTableEntry.md), [TypeSpec](TypeSpecTableEntry.md), [GenericParam](GenericParamTableEntry.md), [MethodSpec](MethodSpecTableEntry.md), and [Attribute](AttributeTableEntry.md).

## Type encoding

Signature types use one-byte `NanoCLRDataType` values. They are not the standard ECMA-335 element-type numbers, and custom-attribute serialization uses a separate set of tags.

| Type code | Value | Meaning |
| --- | ---: | --- |
| `DATATYPE_VOID` | `0x00` | `void` |
| `DATATYPE_BOOLEAN` | `0x01` | Boolean |
| `DATATYPE_I1` / `DATATYPE_U1` | `0x02` / `0x03` | Signed / unsigned 8-bit integer |
| `DATATYPE_CHAR` | `0x04` | UTF-16 character |
| `DATATYPE_I2` / `DATATYPE_U2` | `0x05` / `0x06` | Signed / unsigned 16-bit integer |
| `DATATYPE_I4` / `DATATYPE_U4` | `0x07` / `0x08` | Signed / unsigned 32-bit integer |
| `DATATYPE_R4` | `0x09` | 32-bit floating-point value |
| `DATATYPE_I8` / `DATATYPE_U8` | `0x0A` / `0x0B` | Signed / unsigned 64-bit integer |
| `DATATYPE_R8` | `0x0C` | 64-bit floating-point value |
| `DATATYPE_DATETIME` / `DATATYPE_TIMESPAN` | `0x0D` / `0x0E` | `DateTime` / `TimeSpan` |
| `DATATYPE_STRING` / `DATATYPE_OBJECT` | `0x0F` / `0x10` | `String` / `Object` |
| `DATATYPE_CLASS` / `DATATYPE_VALUETYPE` | `0x11` / `0x12` | Class / value type; followed by a compressed type reference |
| `DATATYPE_SZARRAY` / `DATATYPE_BYREF` | `0x13` / `0x14` | Vector array / by-reference type; followed by an encoded element type |
| `DATATYPE_VAR` / `DATATYPE_GENERICINST` / `DATATYPE_MVAR` | `0x15` / `0x16` / `0x17` | V2 generic type parameter / generic instance / generic method parameter |

For a class or value type, the reference is a compressed token formed as `(index << 2) | tag`, where tag `0` is TypeDef, `1` is TypeRef, and `2` is TypeSpec. This is the variable-length signature encoding consumed by `CLR_TkFromStream`, not the 16-bit encoded references used by some table fields. Values through `0x7F` use one byte; values through `0x3FFF` use two bytes, most significant first with `0x80` in the first byte; larger values use four bytes, most significant first with `0xC0` in the first byte. For example, TypeRef index `3` becomes `(3 << 2) | 1 = 0x0D`, encoded as `0D`.

### Stable v1 grammar

The current v1 runtime reads ordinary primitive types, class and value-type references, vectors, and by-reference types. In compact form:

```text
TypeV1 :=
    primitive-or-object
  | DATATYPE_CLASS compressed-type-reference
  | DATATYPE_VALUETYPE compressed-type-reference
  | DATATYPE_SZARRAY TypeV1
  | DATATYPE_BYREF TypeV1
```

Arrays here are single-dimensional zero-based vectors (`SZARRAY`), not arbitrary-rank ECMA arrays. Although the v1 producer source contains some generic serialization branches and the v1 type enum has generic code values, the matching v1 runtime does not parse `VAR`, `MVAR`, or `GENERICINST`. Its method-signature reader also consumes the parameter count immediately after the calling-convention byte and does not skip a generic-parameter count. Do not treat those producer branches as supported v1 signatures.

### V2 preview grammar

V2 retains the v1 forms and adds generic types and custom modifiers:

```text
TypeV2 :=
    TypeV1
  | DATATYPE_VAR one-byte-position
  | DATATYPE_MVAR one-byte-position
  | DATATYPE_GENERICINST (DATATYPE_CLASS | DATATYPE_VALUETYPE)
      compressed-type-reference one-byte-argument-count TypeV2...
  | ELEMENT_TYPE_CMOD_REQD compressed-type-reference TypeV2
  | ELEMENT_TYPE_CMOD_OPT compressed-type-reference TypeV2
```

`VAR` identifies a type parameter and `MVAR` a method parameter; each is followed by its one-byte position. A generic instance has a `GENERICINST` byte, its generic class or value-type reference, an argument count, and that many recursively encoded type arguments. For nested generic types, the current producer writes enclosing type arguments before the nested type's own arguments. Modifier markers (`CMOD_REQD` and `CMOD_OPT`) are ECMA-style element-type bytes (`0x1F` and `0x20`), followed by the modifier type reference and the modified type.

The v2 preview runtime consumes these forms. The v2 TypeSpec record's flags describe properties of its signature; they are not additional bytes in the signature itself. See [TypeSpec](TypeSpecTableEntry.md#signature-table-usage).

## Method signatures

A method signature begins with a calling-convention byte. The current producer sets `0x20` for `HasThis`, and ORs the calling convention into that byte. In v2, a generic method has the generic bit `0x10` set and is followed by a one-byte generic-parameter count. Both versions then have a one-byte parameter count, the return type, and each parameter type in declaration order. The parameter count excludes the return type and implicit `this`.

For example, a non-generic static `void M(int value)` is `00 01 00 07`: default calling convention, one parameter, `DATATYPE_VOID`, then `DATATYPE_I4`.

A static generic method `T Echo<T>(T value)` in v2 is `10 01 01 17 00 17 00`: generic calling convention, one generic parameter, one method parameter, return `MVAR 0`, and parameter `MVAR 0`.

The v1 producer has a generic-count writing path, but the v1 runtime parser does not consume that count. Generic method signatures therefore belong to v2, not the supported v1 grammar.

## V2-only signatures

### MethodSpec instantiation

The v2 `MethodSpec.Instantiation` points to `0x0A`, a one-byte generic argument count, then the encoded argument types. For example, an instantiation with one `int` type argument is `0A 01 07`. V1 has no MethodSpec table.

### Generic parameter constraints

In v2, `GenericParam.Sig` contains a one-byte constraint count followed by that many encoded types. The index is `0xFFFF` when there are no constraints. This is distinct from the parameter's `Number`, and from any producer helper that writes references to generic-parameter rows. V1 has no GenericParam table.

The v2 producer also has a generic-parameter-reference list encoding: repeated `ELEMENT_TYPE_GENERICINST` (`0x15`) bytes followed by one-byte GenericParam table IDs, with no count; an empty list uses `0xFFFF`. This marker is not `DATATYPE_GENERICINST` (`0x16`), and this list is not the `GenericParam.Sig` constraints grammar. Use it only when the referencing metadata field calls for that producer-specific list.

## Custom attribute signatures

Attribute data has its own value encoding; do not parse its tags as `NanoCLRDataType` values. The shared outer layout is:

1. Constructor argument values in declaration order. Their count comes from the constructor signature; there is no separate fixed-argument count.
2. A little-endian `uint16_t` count of named arguments.
3. Named fields sorted by name, followed by named properties sorted by name. Each entry contains a one-byte kind (`0x53` field or `0x54` property), a little-endian `uint16_t` string-table ID for the name, and its encoded value.

Scalar values begin with an attribute serialization tag. Common tags include Boolean `0x02`, Char `0x03`, I1 `0x04`, U1 `0x05`, I2 `0x06`, U2 `0x07`, I4 `0x08`, U4 `0x09`, I8 `0x0A`, U8 `0x0B`, R4 `0x0C`, R8 `0x0D`, and String `0x0E`. Numeric payloads are written little-endian; strings are string-table IDs, not inline UTF-8. A constructor with one Boolean argument `true` and no named values is `02 01 00 00`.

The current v1 writer explicitly handles scalar primitive values, `System.Type` as a string-table name, and `Object[]` values (a one-byte element count followed by individually tagged values). The v1 runtime's object-array reader accepts numeric and string elements; do not infer support for every ECMA attribute type from the writer's enum.

The v2 writer and runtime additionally handle enum values (`0x55`, compressed enum type reference, underlying primitive tag and value), primitive/string arrays (`0x1D`, element tag, one-byte count and elements), and null strings (`0xFFFF` string ID). `Object[]` continues to use a one-byte count followed by individually tagged elements. The v2 writer rejects null arrays. V1 and v2 runtime parsers both reject named-property assignment even though the producers can serialize named properties.

For table-specific offsets and version notes, see [AttributeTableEntry](AttributeTableEntry.md#signature-table-usage). The current producer and matching runtime sources are [v1 writer](https://github.com/nanoframework/metadata-processor/blob/main/MetadataProcessor.Shared/Tables/nanoSignaturesTable.cs), [v1 runtime parser](https://github.com/nanoframework/nf-interpreter/blob/main/src/CLR/Core/TypeSystem.cpp), [v2 preview writer](https://github.com/nanoframework/metadata-processor/blob/develop/MetadataProcessor.Shared/Tables/nanoSignaturesTable.cs), and [v2 preview runtime parser](https://github.com/nanoframework/nf-interpreter/blob/develop/src/CLR/Core/TypeSystem.cpp).
