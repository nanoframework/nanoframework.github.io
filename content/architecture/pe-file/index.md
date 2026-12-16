# .NET **nanoFramework** PE File Format

The .NET **nanoFramework** PE data format is based on the ECMA-335 specification. Specifically sections II.22 - II.24.
Due to the constraints of the systems .NET **nanoFramework** targets the PE file format is not an exact match/implementation of the ECMA-335 specification. .NET **nanoFramework** PE file format is essentially an extended subset of the format defined in ECMA-335.

## Versions and scope

Stable v1 sources are in the `main` branch, and v2 preview sources are in the `develop` branch, in both the metadata processor and interpreter repositories. The format depends on the matching producer and runtime revision, not just the marker:

| Implementation | Marker | Sources |
| -------------- | ------ | ------- |
| Stable v1 (`main` branch) | `NFMRK1` | [Runtime](https://github.com/nanoframework/nf-interpreter/blob/main/src/CLR/Include/nanoCLR_Types.h), [metadata processor](https://github.com/nanoframework/metadata-processor/tree/main) |
| V2 preview (`develop` branch) | `NFMRK2` | [Runtime](https://github.com/nanoframework/nf-interpreter/blob/develop/src/CLR/Include/nanoCLR_Types.h), [metadata processor](https://github.com/nanoframework/metadata-processor/tree/develop) |
| Historical v2 generics preview (archival) | `NFMRK2` | [Runtime](https://github.com/nanoframework/nf-interpreter/blob/b60a6d6ccda11a0a64c81a3ab00f5adb5de25219/src/CLR/Include/nanoCLR_Types.h), [metadata processor](https://github.com/nanoframework/metadata-processor/blob/558a7baace6b15bbf9f634cc04c3451f060206f5/MetadataProcessor.Core/nanoAssemblyBuilder.cs) |

Some PE pages retain historical v2 preview layouts for comparison; they are not the current v2 preview contract. The `NFMRK2` marker alone does not distinguish the historical snapshot from current v2 preview. Check each page's version notes before applying a layout. Current signature grammars and their runtime support are documented in the [signature table reference](SignatureTable.md). V2 preview also uses a [native contract hash](NativeContractHash.md) and dense native slots.

## Major differences from ECMA-335

- The number and size of the metadata tables is limited in .NET **nanoFramework** to keep the overall memory footprint as low as possible.
- The Windows PE32/COFF header, tables and information is stripped out.
- Switch instruction branch table index is limited to 8 bits.
- Ordinary table-index fields are 16 bits, while encoded references reserve bits for a table tag. Full metadata tokens and the different compact encodings are described in [Common PE Types and Enumerations](Common-PE-Types-and-Enumerations.md#tokens).
- Some IL operands use compact 16-bit tokens, so the IL instruction stream differs from standard .NET IL.
- Resources are handled in a very different manner with their own special table in the assembly header.

## File Data Structure

The PE file starts with an [Assembly header](AssemblyHeader.md) which is the top level structure of every .NET **nanoFramework** PE file. On disk the AssemblyHeader structure is at offset 0 of the .PE file. On the device the AssemblyHeader is aligned at a 32 bit boundary within a well known ROM/FLASH region (the Deployment region) with the first assembly at offset 0 of the region. Immediately following the assembly header is the metadata table data. Since there are no fixed requirements that an assembly requires all possible tables or what the number of entries in each table will be, the exact size and location of the start of each table's data is entirely described within the header including the end of the assembly, which is used to compute the start location of any subsequent assemblies in memory.

```text
+-----------------+ <--- Aligned to 32 bit boundary in memory
| AssemblyHeader  |
+-----------------+
| Metadata        |
+-----------------+
| { padding }     |
+-----------------+ <--- Aligned to 32 bit boundary in memory
| AssemblyHeader  |
+-----------------+
| Metadata        |
+-----------------+
| { padding }     |
+-----------------+ <--- Aligned to 32 bit boundary in memory
|  ...            |
```

## Structures for the other table entries

- [AssemblyRef Table](AssemblyRefTableEntry.md)
- [Attribute Table](AttributeTableEntry.md)
- [ExceptionHandler Table](ExceptionHandlerTableEntry.md)
- [FieldDef Table](FieldDefTableEntry.md)
- [FieldRef Table](FieldRefTableEntry.md)
- [MethodDef Table](MethodDefTableEntry.md)
- [MethodRef Table](MethodRefTableEntry.md)
- [Resources Table](ResourcesTableEntry.md)
- [Signature Table](SignatureTable.md) (complete v1 and v2 reference)
- [String Table](StringTable.md)
- [TypeDef Table](TypeDefTableEntry.md)
- [TypeRef Table](TypeRefTableEntry.md)
- [TypeSpec Table](TypeSpecTableEntry.md)
- [GenericParam Table](GenericParamTableEntry.md) (new in v2.0)
- [MethodSpec Table](MethodSpecTableEntry.md) (new in v2.0)
- [Common PE Types and Enumerations](Common-PE-Types-and-Enumerations.md)
- [Native Contract Hash](NativeContractHash.md) (newer v2 implementation)

    > Note 1: Historical and newer v2 metadata table records use 1-byte packing; their assembly header uses 4-byte packing. Stable v1 has different record padding.
    > Note 2: the documentation for the PE file format was taken from the original one at .NET Micro Framework.
