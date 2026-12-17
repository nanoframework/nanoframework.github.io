# Philosophy

The widths and encodings on this page refer to the [pinned generics-preview implementation](index.md), not all nanoFramework PE generations.

The PE file format uses descriptive type names to distinguish an index, encoded reference, offset or flag from its underlying integer storage. The raw type specifies the serialized width; the descriptive name specifies how to interpret it. Some names are documentation labels rather than runtime typedefs.

## Table Index

Many PE data structures store Index into a particular table index as a field. This table defines the type names used to store the index and which table it is Index into.

| Name                   | underlying type         | Description                                                                                                            |
| ---------------------- | ----------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| StringTableIndex       | unsigned 16 bit integer | Index into the string table (see: [StringTables](StringTable.md)) for more details)                                    |
| TypeDefTableIndex      | unsigned 16 bit integer | Index into the type definition table                                                                                   |
| TypeRefTableIndex      | unsigned 16 bit integer | Index into the type reference table                                                                                    |
| TypeSpecTableIndex     | unsigned 16 bit integer | Index into the type specification table                                                                                |
| FieldDefTableIndex     | unsigned 16 bit integer | Index into the field definition table                                                                                  |
| MethodDefTableIndex    | unsigned 16 bit integer | Index into the method definition table                                                                                 |
| SigTableIndex / SignatureTableIndex | unsigned 16 bit integer | Index into the signature table (see: [SignatureBlobs](SignatureTable.md) for more details)                |
| GenericParamTableIndex | unsigned 16 bit integer | Index into the generic params table; the separate parameter count is 8 bits                                            |
| MethodSpecTableIndex   | unsigned 16 bit integer | Index into the method specification table                                                                              |

Encoded references also occupy `uint16_t`, but are not ordinary table indexes:

| Name | Raw type | Meaning |
| ---- | -------- | ------- |
| `CLR_EncodedTypeRefOrSpec` | `uint16_t` | TypeRef or TypeSpec tag and index |
| `CLR_EncodedTypeDefOrRef` | `uint16_t` | TypeDef or TypeRef tag and index; newer v2 also uses a special TypeSpec encoding for `Extends` |
| `CLR_TYPEORMETHODDEF` | `uint16_t` | TypeDef or MethodDef tag and index |
| `CLR_EncodedMethodDefOrRef` | `uint16_t` | MethodDef or MethodRef tag and index |

These are runtime typedef names, not distinct C++ integer types. See [binary token encodings](#binary-token) and the applicable record's version notes before decoding.

## EmptyIndex Constant

Since table indexes start at zero, zero cannot generally represent "none". The pinned runtime defines `CLR_EmptyIndex` as `0xFFFF`, which is used by fields that support an absent index. Check each field's semantics before treating that value as a sentinel, especially in encoded references.

## Table Kind

The CLR_TABLESENUM enumeration identifies a specific table in the assembly metadata.

The following values apply to the historical and newer v2 revisions. Stable v1 uses values 0x0000-0x0006 for the same first seven tables, followed by Attributes (0x0007), TypeSpec (0x0008), Resources (0x0009), ResourcesData (0x000A), Strings (0x000B), Signatures (0x000C), ByteCode (0x000D), ResourcesFiles (0x000E) and EndOfAssembly (0x000F). Its `Max` is 0x0010; it has no GenericParam or MethodSpec table.

| Name           | Value  | Description                                                                                   |
| -------------- | ------ | --------------------------------------------------------------------------------------------- |
| AssemblyRef    | 0x0000 | Assembly reference table                                                                      |
| TypeRef        | 0x0001 | Type Reference Table                                                                          |
| FieldRef       | 0x0002 | Field Reference table                                                                         |
| MethodRef      | 0x0003 | Method Reference Table                                                                        |
| TypeDef        | 0x0004 | Type Definition Table                                                                         |
| FieldDef       | 0x0005 | Field Definition Table                                                                        |
| MethodDef      | 0x0006 | Method Definition Table                                                                       |
| GenericParam   | 0x0007 | Generic Parameters Table                                                                      |
| MethodSpec     | 0x0008 | Method Specification Table                                                                    |
| TypeSpec       | 0x0009 | Type Specification Table                                                                      |
| Attributes     | 0x000A | Attribute Table                                                                               |
| Resources      | 0x000B | Resources Table                                                                               |
| ResourcesData  | 0x000C | Resource Data Blob Table                                                                      |
| Strings        | 0x000D | String Blob table                                                                             |
| Signatures     | 0x000E | Signature Blob table                                                                          |
| ByteCode       | 0x000F | IL Byte Code Stream Blob Table                                                                |
| ResourcesFiles | 0x0010 | Resource Files Table                                                                          |
| EndOfAssembly  | 0x0011 | End of Assembly Table (Used to quickly find the end of the assembly when scanning assemblies) |
| Max            | 0x0012 | End of enumeration valid enumeration values must be **_less_** than this value                |

## Miscellaneous Types

| Name           | underlying type         | Description                                                    |
| -------------- | ----------------------- | -------------------------------------------------------------- |
| MetadataOffset | unsigned 16 bit integer | Offset from the start of the IL instruction stream blob data   |
| MetadataPtr    | pointer to a const byte | Pointer to the interior of the IL instruction stream blob data |

## Tokens

Tokens identify a table and an index. The historical v2 runtime uses several different encodings; do not apply one tag convention to all fields and streams. See the [runtime token helpers](https://github.com/nanoframework/nf-interpreter/blob/b60a6d6ccda11a0a64c81a3ab00f5adb5de25219/src/CLR/Include/nanoCLR_Types.h) and [producer helpers](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/MetadataProcessor.Core/Utility/CompressTokenHelper.cs).

### Metadata Token

A full runtime metadata token is a 32-bit value: the high byte is the table kind and the low 24 bits are the token data. This does not imply that every on-disk index or encoded reference has 24 usable index bits.

### Binary Token

The following historical v2 16-bit references store the tag in the **most significant** bits and the index in the remaining low bits. Check the relevant field for its empty-value convention before decoding it.

| Encoding | Tag bits | Tag values in order |
| -------- | -------- | ------------------- |
| TypeRef scope | 1 | 0: AssemblyRef; 1: TypeRef |
| TypeDef extends/enclosing | 1 | 0: TypeDef; 1: TypeRef |
| Exception handler class | 1 | 0: TypeDef; 1: TypeRef |
| FieldRef/MethodRef owner | 1 | 0: TypeRef; 1: TypeSpec |
| GenericParam owner | 1 | 0: TypeDef; 1: MethodDef |
| MethodSpec method | 1 | 0: MethodDef; 1: MethodRef |
| Compressed IL field token | 1 | 0: FieldDef; 1: FieldRef |
| Compressed IL type token | 2 | 0: TypeDef; 1: TypeRef; 2: TypeSpec; 3: GenericParam |
| Compressed IL method token | 2 | 0: MethodDef; 1: MethodRef; 2: TypeSpec; 3: MethodSpec |

For a one-bit tag, use `tag = value >> 15` and `index = value & 0x7FFF`; for a two-bit tag, use `tag = value >> 14` and `index = value & 0x3FFF`.

In newer v2 development, TypeDef `Extends` additionally supports TypeSpec with `0xC000 | index`; see [TypeDef](TypeDefTableEntry.md). Stable v1 compressed IL method tokens use one tag bit for MethodDef or MethodRef, not the two-bit v2 encoding. Do not apply the v2 FieldRef/MethodRef owner encoding to v1.

In contrast, `CLR_TkFromStream` decodes a variable-length compressed signature value with its tag in the **low two bits**: 0 is TypeDef, 1 is TypeRef, 2 is TypeSpec, and 3 is the invalid `TBL_Max` sentinel. Its index is `value >> 2`.

## VersionInfo

Many .NET **nanoFramework** PE data structures include a version. The versions, when presented for readability are typically represented as a quad of 4 integer values separated by a '.' (i.e. 1.2.3.4) the following table defines the Version info structure used in the PE file to represent a version.

| Name     | Type                    | Description                                   |
| -------- | ----------------------- | --------------------------------------------- |
| Major    | unsigned 16 bit integer | Major component of the common version quad    |
| Minor    | unsigned 16 bit integer | Minor component of the common version quad    |
| Build    | unsigned 16 bit integer | Build component of the common version quad    |
| Revision | unsigned 16 bit integer | Revision component of the common version quad |

## DataType

The `DataType` enumeration corresponds to the ECMA-335 ELEMENT_TYPE_xxxx, however the
actual numeric values are not the same as the interpreter uses only a reduced
sub-set of the standard values.

| Name        | Description                                                                                |
| ----------- | ------------------------------------------------------------------------------------------ |
| Void        | 0 byte void value                                                                          |
| Boolean     | 1 byte boolean value                                                                       |
| I1          | 8 bit signed integer                                                                       |
| U1          | 8 bit unsigned integer                                                                     |
| CHAR        | 16 bit UTF-16 character                                                                    |
| I2          | 16 bit signed integer                                                                      |
| U2          | 16 bit unsigned integer                                                                    |
| I4          | 32 bit signed integer                                                                      |
| U4          | 32 bit unsigned integer                                                                    |
| R4          | 32 bit IEEE-754 floating point value                                                       |
| I8          | 64 bit signed integer                                                                      |
| U8          | 64 bit unsigned integer                                                                    |
| R8          | 64 bit IEEE-754 floating point value                                                       |
| DateTime    | 8 bytes - Shortcut for System.DateTime                                                     |
| TimeSpan    | 8 bytes - Shortcut for System.TimeSpan                                                     |
| String      | 4 bytes - short cut for reference to System.String                                         |
| Object      | 4 bytes - Shortcut for reference to System.Object                                          |
| Class       | CLASS `<class Token>`                                                                      |
| ValueType   | VALUETYPE `<class Token>`                                                                  |
| SZArray     | Shortcut for single dimension zero lower bound array SZARRAY `<type>`                      |
| ByRef       | BYREF `<type>`                                                                             |
| Var         | VAR Generic parameter in a generic type definition, represented as number (new in v2.0)    |
| GenericInst | GENERICINST Generic type instantiation (new in v2.0)                                       |
| MVar        | MVAR Generic parameter in a generic method definition, represented as number (new in v2.0) |
