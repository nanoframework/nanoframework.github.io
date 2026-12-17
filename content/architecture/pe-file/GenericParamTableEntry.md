# GenericParamTableEntry (CLR_RECORD_GENERICPARAM)

The GenericParam Table (new in v2.0) consists of the following columns:

| Name   | Type             | Description                                                                                                                                          |
| ------ | ---------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| Number | uint16_t         | 2-byte index of the generic parameter, numbered left -to-right, from zero.                                                                           |
| Flags  | uint16_t         | 2-byte bitmask of type GenericParamAttributes                                                                                                        |
| Owner  | CLR_TYPEORMETHODDEF | Encoded TypeDef or MethodDef that owns the generic parameter; `uint16_t`.                                                                         |
| Sig    | SigTableIndex    | Index into the signature table; `uint16_t`. See version notes below.                                                                                  |
| Name   | StringTableIndex | Index into [string table](StringTable.md) giving the parameter name; `uint16_t`.                                                                      |

For the [pinned preview](index.md), the owner's high bit selects TypeDef (0) or MethodDef (1); the low 15 bits are the index. The packed record is 10 bytes.

This table does not exist in stable v1. The v2 development record has the same field widths and order; its `Sig` points to the type constraints (a count followed by the types), or `0xFFFF` if there are none. The historical preview describes `Sig` as the parameter type signature, so do not assume the same contents for both revisions. See the [v2 constraints signature](SignatureTable.md#generic-parameter-constraints) for its complete encoding.
