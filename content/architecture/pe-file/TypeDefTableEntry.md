# TypeDefTableEntry (CLR_RECORD_TYPEDEF)

The TypeDef table contains entries with the following structure in the [pinned preview](index.md). The packed record is 27 bytes.

| Name                | Type                          | Description                                                                                                                                                                    |
| ------------------- | ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Name                | StringTableIndex              | Index into string table with the name of the type; `uint16_t`. |
| NameSpace           | StringTableIndex              | Index into string table with the name of the namespace containing the type; `uint16_t`. |
| Extends             | CLR_EncodedTypeDefOrRef       | Encoded TypeDef or TypeRef for the base type; `uint16_t`. See the version note below.                                                                                          |
| EnclosingType       | CLR_EncodedTypeDefOrRef       | Encoded TypeDef or TypeRef for the enclosing type; `uint16_t`.                                                                                                                 |
| Interfaces          | SignatureTableIndex           | Index into signature blob table for the interfaces implemented by this type; `uint16_t`. |
| FirstMethod         | MethodDefTableIndex           | Index into [MethodDef table](MethodDefTableEntry.md) for the first method; `uint16_t`. |
| VirtualMethodCount  | uint8_t                       | Count of virtual methods in the type                                                                                                                                           |
| InstanceMethodCount | uint8_t                       | Count of instance methods in the type                                                                                                                                          |
| StaticMethodCount   | uint8_t                       | Count of static methods in the type                                                                                                                                            |
| DataType            | DataType                      | Data type identity for the type; `uint8_t`. |
| FirstStaticField    | FieldDefTableIndex            | Index into [FieldDef](FieldDefTableEntry.md) for the first static field; `uint16_t`. |
| FirstInstanceField  | FieldDefTableIndex            | Index into [FieldDef](FieldDefTableEntry.md) for the first instance field; `uint16_t`. |
| StaticFieldsCount   | uint8_t                       | Count of static fields in the type                                                                                                                                             |
| InstanceFieldsCount | uint8_t                       | Count of instance fields for the type                                                                                                                                          |
| FirstGenericParam   | GenericParamTableIndex        | Index into [GenericParam table](GenericParamTableEntry.md) for the first generic parameter; `uint16_t`. |
| GenericParamCount   | uint8_t                       | Count of generic parameters for the type                                                                                                                                       |
| Flags               | [TypeDefFlags](#typedefflags) | Flags defining intrinsic attributes and access modifiers; `uint16_t`. |

In the historical v2 preview, for `Extends` and `EnclosingType`, the high bit selects TypeDef (0) or TypeRef (1), and the low 15 bits are the index. Check for `0xFFFF` before decoding an absent value.

In newer v2 development, `Extends` also supports a TypeSpec for a generic base: the producer uses `0xC000 | index`, reserving `0xFFFF` for an absent value. It rejects TypeRef indexes that would overlap this encoding. `EnclosingType` retains the one-bit encoding.

Stable v1 has no `FirstGenericParam` or `GenericParamCount` fields; its TypeDef record is 24 bytes rather than the v2 record's 27 bytes. See the pinned [v1](https://github.com/nanoframework/nf-interpreter/blob/c84b3747a180a42b71434068cfbc2ef413dfd30a/src/CLR/Include/nanoCLR_Types.h) and [v2](https://github.com/nanoframework/nf-interpreter/blob/0d008f09a4ccded8674a7643d3617476b4e5604d/src/CLR/Include/nanoCLR_Types.h) definitions.

## TypeDefFlags

The TypeDefFlags enumeration provides a set of flag values for various intrinsic attributes and accessibility traits of a type definition.

| Name              | Value  | Description                                                                        |
| ----------------- | ------ | ---------------------------------------------------------------------------------- |
| None              | 0      | No special attributes or semantics                                                 |
| ScopeMask         | 0x0007 | Mask to extract the accessibility scope values                                     |
| NotPublic         | 0x0000 | Class is not public scope.                                                         |
| Public            | 0x0001 | Class is public scope.                                                             |
| NestedPublic      | 0x0002 | Class is nested with public visibility.                                            |
| NestedPrivate     | 0x0003 | Class is nested with private visibility.                                           |
| NestedFamily      | 0x0004 | Class is nested with family visibility.                                            |
| NestedAssembly    | 0x0005 | Class is nested with assembly visibility.                                          |
| NestedFamANDAssem | 0x0006 | Class is nested with family and assembly visibility.                               |
| NestedFamORAssem  | 0x0007 | Class is nested with family or assembly visibility.                                |
| Serializable      | 0x0008 | Type is serializable                                                               |
| SemanticsMask     | 0x0030 | Mask to extract the bits pertaining to type semantics                              |
| Class             | 0x0000 | Class Semantics (in particular the value of this field is that bits 4 and 5 are 0) |
| ValueType         | 0x0010 | Value type semantics                                                               |
| Interface         | 0x0020 | Interface semantics                                                                |
| Enum              | 0x0030 | Enum semantics                                                                     |
| Abstract          | 0x0040 | Type is abstract                                                                   |
| Sealed            | 0x0080 | Type is sealed                                                                     |
| SpecialName       | 0x0100 | Type is a well known special name                                                  |
| Delegate          | 0x0200 | Type is a delegate                                                                 |
| MulticastDelegate | 0x0400 | Type is a multicast delegate                                                       |
| Patched           | 0x0800 | Flag used by the legacy native assembly reparser when creating a patched type definition. |
| BeforeFieldInit   | 0x1000 | Copied from the source type's `BeforeFieldInit` metadata flag. |
| HasSecurity       | 0x2000 | Source type has security metadata; this flag alone does not establish runtime enforcement. |
| HasFinalizer      | 0x4000 | Producer found a retained parameterless `void Finalize` method on a type other than `System.Object`. |
| HasAttributes     | 0x8000 | Source type has custom attributes. |

The [historical v2 producer](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/MetadataProcessor.Core/Tables/nanoTypeDefinitionTable.cs) sets the last four flags; its managed producer does not set `Patched`. The [legacy reparser](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/native/Tools.Parser/AssemblyReparser.cpp) sets that bit. The stable v1 and newer v2 producers also derive the last four flags from source metadata. Do not infer the full runtime behavior from the presence of a flag.
