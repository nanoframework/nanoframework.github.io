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

The method definition references separate local-variable and method signatures. The examples below describe the historical v2 preview; the current branch grammars and runtime support are in the [signature table](SignatureTable.md).

### Locals Signature Table

`Locals` points to consecutive encoded types, one for each of the `LocalsCount` local variables, in order. There is no local-signature prefix or count in the blob. The historical producer writes `0xFFFF` when there are no locals.

For example, one `int` local is encoded as `07` (`DATATYPE_I4` in this revision). The count remains in the method record, not in this byte sequence.

### Method Signature

The blob contains a calling-convention byte, an optional generic-parameter count byte, a parameter count byte, the encoded return type, and the encoded parameter types in order. The producer adds `0x20` for `HasThis`, and writes the generic count when Cecil's calling convention equals `Generic` (`0x10`). The parameter count excludes the return type and implicit `this`.

For example, a non-generic static `void M(int value)` is `00 01 00 07`: default calling convention, one parameter, `DATATYPE_VOID`, `DATATYPE_I4`. An instance method has the `HasThis` bit set in its calling-convention byte.

Stable v1 has no supported generic method signatures; the v1 runtime reads the parameter count immediately after the calling-convention byte. V2 preview supports the generic count and type forms described in the [method signature reference](SignatureTable.md#method-signatures). These examples do not specify every allowed calling convention.
