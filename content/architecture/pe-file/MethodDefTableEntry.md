# MethodDefTableEntry (CLR_RECORD_METHODDEF)

The MethodDef table contains entries with the following structure in the [pinned preview](index.md). The packed record is 19 bytes.

| Name              | Type                   | Description                                                                                              |
| ----------------- | ---------------------- | -------------------------------------------------------------------------------------------------------- |
| Name              | StringTableIndex       | Index into [String table](StringTable.md) for the name of the method; `uint16_t`. |
| RVA               | MetadataOffset         | Offset into the IL byte code blob; `uint16_t`. In the historical preview, `0xFFFF` means no body. |
| Flags             | MethodDefFlags         | Flags for the method; `uint32_t`. |
| RetVal            | DataType               | DataType of the return value; `uint8_t`. |
| ArgumentsCount    | uint8_t                | Count of arguments to the method                                                                         |
| LocalsCount       | uint8_t                | Count of local variables for the method                                                                  |
| LengthEvalStack   | uint8_t                | Length of the evaluation stack for the method                                                            |
| Locals            | SigTableIndex          | Index into [Signature table](SignatureTable.md) to describe the locals; `uint16_t`. |
| FirstGenericParam | GenericParamTableIndex | Index into [GenericParam table](GenericParamTableEntry.md) for the first generic parameter; `uint16_t`. |
| GenericParamCount | uint8_t                | Count of generic parameters for the method                                                               |
| Signature         | SigTableIndex          | Index into [Signature table](SignatureTable.md) that describes the method; `uint16_t`. |

## Native methods

The pinned producer writes `0xFFFF` for a method without a body, including a native internal call. The selected runtime does not define `MD_Native` or dense native-slot encoding; those belong to the newer [native contract hash implementation](NativeContractHash.md).

In newer v2 development, the `MD_Native` flag (`0x00008000`) marks a native method and its `RVA` is a dense native slot, not a bytecode offset. Stable v1 has neither generic-parameter field in this record and uses a 16-byte MethodDef record; the v2 records above are 19 bytes.

## Signature Table Usage

The method Def has multiple references to the signature table each describes some aspect of the method in distinct ways. This section describes the sequence of entries in the signature and their meanings for a method definition.

### Locals Signature Table

(TODO: Define allowed sequence chains for local signatures. ECMA uses diagrams for this - consider using SVG here)

### Method Signature

(TODO: Define allowed sequence chains for the method's signature. ECMA uses diagrams for this - consider using SVG here)
