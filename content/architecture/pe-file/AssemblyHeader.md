# AssemblyHeader (CLR_RECORD_ASSEMBLY)

The AssemblyHeader structure contains a number of verification markers and CRCs to validate the legitimacy of the assembly at runtime. Additionally, the Assembly header contains the location information for the MetadataTables and BLOB storage areas.

This layout is for the [pinned generics-preview producer and runtime](index.md). The header uses 4-byte packing and is 128 bytes long; metadata table records use 1-byte packing.

| Name                                            | Type                          | Description                                               |
| ----------------------------------------------- | ----------------------------- | --------------------------------------------------------- |
| [Marker](#marker)                               | `uint8_t[8]`                  | Id marker for an assembly                                 |
| [HeaderCRC](#headercrc)                         | `uint32_t`                    | CRC32 of the AssemblyHeader structure itself              |
| [AssemblyCRC](#assemblycrc)                     | `uint32_t`                    | CRC32 of the assembly contents after the header           |
| [Flags](#flags)                                 | [AssemblyHeaderFlags](#flags) | Flags for the assembly; `uint32_t`                        |
| [NativeMethodsChecksum](#nativemethodschecksum) | `uint32_t`                    | Checksum used to match native code                        |
| [Version](#version)                             | `VersionInfo`                 | Version: four `uint16_t` components                      |
| [AssemblyName](#assemblyname)                   | `StringTableIndex`            | String table index for the assembly's name; `uint16_t`    |
| [StringTableVersion](#stringtableversion)       | `uint16_t`                    | String table version                                      |
| [StartOfTables](#startoftables)                 | `uint32_t[18]`                | Array of offsets into the PE file for the metadata tables |
| [PaddingOfTables](#paddingoftables)             | `uint8_t[20]`                 | Table padding values and alignment bytes                  |

## Field Details

The following sections describe the individual fields of the AssemblyHeader structure.

### Marker

The marker occupies eight bytes. The pinned preview recognizes the NUL-terminated ASCII string `NFMRK2`; the remaining marker byte is padding. The marker identifies the format generation.

| Version | Marker   | Description                                                |
| ------- | -------- | ---------------------------------------------------------- |
| 1.0     | 'NFMRK1' | Marker for version 1.0                                     |
| 2.0     | 'NFMRK2' | Marker for version 2.0 (after adding support for generics) |

### HeaderCRC

ANSI X3.66 32 bit CRC for the AssemblyHeader. This is computed assuming the HeaderCRC is 0.

### AssemblyCRC

32-bit CRC for the assembly contents immediately following the complete 128-byte header through the end of the assembly.

### Flags

The flags property are meant to contain a bit flags value. They are not used in .NET **nanoFramework** and were kept for historical reasons and structure compatibility.

### NativeMethodsChecksum

The pinned producer writes the native methods checksum here. It is used to check compatibility with the native assembly registered in the firmware. This is **not** the newer [native contract hash](NativeContractHash.md) algorithm.

The newer v2 development header instead stores `nativeContractHash` at this position; it still has 18 table offsets. The stable v1 header stores a native methods checksum, a native-method patch offset, 16 table offsets and a patched-method count. Its header is 124 bytes rather than 128 bytes. Those patch fields are not present in the historical or newer v2 header.

### Version

The **_Version_** field holds the assembly's version number, as opposed to the version of the AssemblyHeader structure itself. It is used to check [assembly references](AssemblyRefTableEntry.md). The native methods checksum is checked separately.

### AssemblyName

[String Table](StringTable.md) index for the name of the assembly

### StringTableVersion

Should be equal to 1

### StartOfTables

Fixed array of offsets to the table data for each of the different tables. The entries in this array are offsets from the start of the assembly header itself (e.g. the file seek offset if the PE image is from a file)

| Name                                                 | .NET **nanoFramework** Source Element Name | Description                                                                                                                                                        |
| ---------------------------------------------------- | ------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [AssemblyRef](AssemblyRefTableEntry.md)              | CLR_RECORD_ASSEMBLYREF                     | Table of Assembly references                                                                                                                                       |
| [TypeRef](TypeRefTableEntry.md)                      | CLR_RECORD_TYPEREF                         | Reference to a type in another assembly                                                                                                                            |
| [FieldRef](FieldRefTableEntry.md)                    | CLR_RECORD_FIELDREF                        | Reference to a field of a type in another assembly                                                                                                                 |
| [MethodRef](MethodRefTableEntry.md)                  | CLR_RECORD_METHODREF                       | Reference to a method of a type in another assembly                                                                                                                |
| [TypeDef](TypeDefTableEntry.md)                      | CLR_RECORD_TYPEDEF                         | Type definition for a type in this assembly                                                                                                                        |
| [FieldDef](FieldDefTableEntry.md)                    | CLR_RECORD_FIELDDEF                        | Field definition for a type in this assembly                                                                                                                       |
| [MethodDef](MethodDefTableEntry.md)                  | CLR_RECORD_METHODDEF                       | Method definition for a type in this assembly                                                                                                                      |
| [GenericParam](GenericParamTableEntry.md)            | CLR_RECORD_GENERICPARAM                    | Generic parameter definition (new in v2.0)                                                                                                                         |
| [MethodSpec](MethodSpecTableEntry.md)                | CLR_RECORD_METHODSPEC                      | Method specification (new in v2.0)                                                                                                                                 |
| [TypeSpec](TypeSpecTableEntry.md)                    | CLR_RECORD_TYPESPEC                        | TypeSpecifications (signatures) used in this assembly                                                                                                              |
| [Attributes](AttributeTableEntry.md)                 | CLR_RECORD_ATTRIBUTE                       | Attribute types defined in this assembly                                                                                                                           |
| [Resources](ResourcesTableEntry.md)                  | CLR_RECORD_RESOURCE                        | Resource items in a resource file bound to this assembly                                                                                                           |
| [ResourcesData](ResourcesTableEntry.md)              | \<blob>                                    | Blob table data for the resources                                                                                                                                  |
| [Strings](StringTable.md)                            | \<blob>                                    | Blob table data for the strings                                                                                                                                    |
| [Signatures](SignatureTable.md)                      | \<blob>                                    | Blob table data for the metadata signatures                                                                                                                        |
| [ByteCode](Common-PE-Types-and-Enumerations.md)      | \<blob>                                    | Blob table data for the IL byte code instructions                                                                                                                  |
| [ResourcesFiles](ResourcesTableEntry.md)             | CLR_RECORD_RESOURCE_FILE                   | Resource files descriptors for resource files bound to this assembly                                                                                               |
| [EndOfAssembly](Common-PE-Types-and-Enumerations.md) | \<N/A>                                     | Technically, this is not a table. Instead this entry contains the offset to the end of the assembly, which is useful for finding the next assembly in a DAT region |

### PaddingOfTables

For every table, a number of bytes that were padded to the end of the table to align the next table to a 32bit boundary. The start of each table is aligned to a 32bit boundary, and ends at a 32bit boundary.
The padding values are in the range [0-3]. The runtime declaration rounds the storage for 17 actual tables up to 20 bytes; the producer writes 18 values including the end marker and two alignment bytes. For a table before EndOfAssembly, the unpadded size is:

`TableSize = StartOfTables[ tableindex + 1 ] - StartOfTables[ tableindex ] - PaddingOfTables[ tableindex ]`
