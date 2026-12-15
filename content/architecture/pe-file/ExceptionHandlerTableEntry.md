# ExceptionHandlerTableEntry (CLR_RECORD_EH)

The Exception Handler table contains entries for the exception handling blocks within a method. If a method has the `MethodDefFlags::HasExceptionHandlers` flag
set then the last byte of the ByteCode table for the method is the number of Exception handlers for the method. The exception handlers precede the count in the byte code stream (e.g. with a negative offset from the size).

## Important Note

This means that instances of this structure stored in a PE image may be stored at an address that is **NOT** correctly aligned for the structure. Thus consumers should always copy the data into a properly aligned buffer.

Possible future formats could instead add padding to the ByteCode stream; that is not part of the [pinned preview layout](index.md).

| Name                    | Type                 | Description                                                                     |
| ----------------------- | -------------------- | ------------------------------------------------------------------------------- |
| Mode                    | ExceptionHandlerMode | Mode for the exception handler; `uint16_t`. |
| ClassToken([1](#notes)) | TypeDefOrRef         | Class token for the handler; `uint16_t`. |
| FilterStart             | MetadataOffset       | Offset into the IL ByteCode stream for the filter code; `uint16_t`. |
| TryStart                | MetadataOffset       | Offset into the IL ByteCode stream for the starting range this handler covers; `uint16_t`. |
| TryEnd                  | MetadataOffset       | Offset into the IL ByteCode stream for the end of the range this handler covers; `uint16_t`. |
| HandlerStart            | MetadataOffset       | Offset into the IL ByteCode stream for the start of the exception handler; `uint16_t`. |
| HandlerEnd              | MetadataOffset       | Offset into the IL ByteCode stream for the end of the exception handler; `uint16_t`. |

### Notes

1. The Mode, ClassToken and FilterStart form a discriminated union with the mode as the discriminator and the ClassToken and FilterStart sharing the same memory location. That is the ClassToken and FilterStart are representable as a C/C++ anonymous union.
2. The try range is start-inclusive and end-exclusive. The runtime represents the handler range with the same start-inclusive, end-exclusive convention.

## ExceptionHandlerMode

The exception handler mode determines the specific mode for the exception handler, the base type for the enumeration is a uint16_t

| Name     | Value  | Description                                                  |
| -------- | ------ | ------------------------------------------------------------ |
| Catch    | 0x0000 | Exception handler is a catch handler for a specific type     |
| CatchAll | 0x0001 | Exception handler catches all exceptions, regardless of type |
| Finally  | 0x0002 | Exception handler is a Finally block                         |
| Filter   | 0x0003 | Exception handler is a filter block                          |
