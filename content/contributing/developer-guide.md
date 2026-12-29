# Developer Guidelines

This guide covers responsible use of AI assistants and practical tips for managed-to-native development. It is not a complete reference; check the target and tool versions linked below when applying its examples.

## Using AI assistants

You are welcome to use AI assistants or agents when working on .NET **nanoFramework** contributions. AI can help you explore, write and review code, but you remain responsible for everything you submit, including tests and documentation.

Before publishing a contribution:

- **Understand and own the change.** Be prepared to explain what it does, why it is needed, how it works and its trade-offs when asked. Be ready to address review feedback.
- **Review it yourself.** Read the entire change, including generated code, tests, configuration and documentation. Check correctness, security, error handling, compatibility and consistency with the project's conventions. Do not rely solely on an AI-generated review.
- **Verify it.** Run relevant builds and tests, including target-specific or hardware tests where appropriate and available. Check behavior and resource use on constrained devices when relevant. Report what you tested and any limitations or tests you could not run.
- **Protect data and respect licenses.** Do not share secrets, private code or other restricted information with an AI service unless you are authorized to do so. Check that you have the right to contribute the resulting material and that it meets the project's licensing and [Contributor License Agreement](cla.md) requirements.

AI output can be plausible but incorrect, outdated or unsuitable for embedded devices. Verify its claims and dependencies against reliable sources. The usual [contribution workflow](contributing-workflow.md), including human review, applies to AI-assisted changes.

## Quick note about compatibility between managed and native parts

Managed libraries call native methods declared with `MethodImpl(MethodImplOptions.InternalCall)`. Native code can also access managed fields by index, so changes on either side need compatibility review.

Use matching library, firmware and metadata-processor generations.

For v2, the metadata processor generates a native contract hash from native method signatures and managed fields accessed by native code. Adding managed methods or changing their bodies does not change the hash. Adding or reordering static fields can change assembly-wide indexes and the hash. There is no native version to bump; regenerate the stubs and update the native declaration when the contract changes.

The native implementation must preserve the behavior expected by existing managed callers. The hash cannot detect a behavior change in native code, nor does it cover every dependency or prove correctness. A breaking change starts in the C# API: add a new API and a new native method if needed, keep the old API working, and bump the managed package version if its public contract breaks.

For stable v1, the native interface uses a native methods checksum and the `AssemblyNativeVersion` attribute, maintained according to the library's release policy. This is separate from the managed assembly/package version and is not interchangeable with the v2 hash. See [package, assembly and native versions](../architecture/guide-version-checksums.md) and the [versioning policy](versioning-policy.md).

## How to call native code from managed code

Assuming you want to call from nanoframework's mscorlib (source can be found in CoreLibrary repository) C# code (e.g. System.Number class) some implementation you would like to place in it's nanoCLR (source in nf-interpreter repository) C++ code. Follow steps below:

1. Build the nf-CoreLibrary solution without making any changes.
1. Copy these folders somewhere for later use:
   - ```nanoFramework.CoreLibrary\bin\Debug\Stubs```
   - ```nanoFramework.CoreLibrary.NoReflection\bin\Debug\Stubs```
1. Declare your C++ function in your C# class:

   ```csharp
   [MethodImpl(MethodImplOptions.InternalCall)]
   private static extern String FormatNative(
      Object value,
      bool isInteger,
      String format,
      String numberDecimalSeparator,
      String negativeSign,
      String numberGroupSeparator,
      int[] numberGroupSizes);
   ```

1. Add code which calls the function above as you wish.
1. For a stable library, review whether the native interface change requires an `AssemblyNativeVersion` update under that library's release process. Review managed API compatibility separately; see the [versioning policy](versioning-policy.md).
1. Build the solution.
1. Compare the ```nanoFramework.CoreLibrary\bin\Debug\Stubs``` folder's actual state with the saved one. The files which should have changed:
   - ```corlib_native.cpp```
   - ```corlib_native.h```
   - your class's C++ counterpart, ```corlib_native_System_Number.cpp``` in the example

   Do the same with ```nanoFramework.CoreLibrary.NoReflection\bin\Debug\Stubs``` too.
1. Apply the changes you found to the same files under ```nf-interpreter/src/CLR/CorLib```.

   **DO NOT** overwrite the files there! The files under nf-interpreter may have additional declarations, etc.
   Open the file and look for ```#if CONFIG_NF_FEATURE_SUPPORT_REFLECTION``` lines. There could be more of them.
   Copy over the diff meaningfully:
   - changes from the ```nanoFramework.CoreLibrary\bin\Debug\Stubs``` are going inside the ```#if CONFIG_NF_FEATURE_SUPPORT_REFLECTION``` blocks
   - changes from the ```nanoFramework.CoreLibrary.NoReflection\bin\Debug\Stubs``` are going inside the ```#elif !CONFIG_NF_FEATURE_SUPPORT_REFLECTION``` blocks.

   In ```corlib_native.cpp``` also update the generated methods lookup table and native assembly declaration. Stable declarations include the checksum and native version; the newer v2 declaration uses the contract hash and dense slot count. Preserve the generated order and any placeholders required by the selected generation; each variant can have different generated values.
1. You will find that a stub for the function you declared above will be generated with this signature:

   ```cpp
   HRESULT Library_corlib_native_System_Number::
       FormatNative___STATIC__STRING__OBJECT__BOOLEAN__STRING__STRING__STRING__STRING__SZARRAY_I4(CLR_RT_StackFrame &stack)
   ```

1. Now you can implement your function.

## How to handle the C++ parameter values received from a C# call

Lets see the example method discussed in [How to call native code from managed code](#how-to-call-native-code-from-managed-code). The generated (by lib-CoreLibrary solution build, where you declared your needs as an ```extern``` function) C++ stub will have a ```CLR_RT_StackFrame &stack``` parameter.
The values can be accessed as follows:

### ```object value```

```cpp
// get ref to value container
CLR_RT_HeapBlock *value;
value = &(stack.Arg0());

// perform unboxing operation if necessary
CLR_RT_TypeDescriptor desc;
NANOCLR_CHECK_HRESULT(desc.InitializeFromObject(*value));
NANOCLR_CHECK_HRESULT(value->PerformUnboxing(desc.m_handlerCls));

// get the CLR_DataType of the value in container, like DATATYPE_U1 for a Byte or DATATYPE_R8 for Double
CLR_DataType dataType = value->DataType();

// retrieving the real value depends on dataType above
int32_t int32Value = value->NumericByRef().s4;
```

### ```bool isInteger```

```cpp
// get value
bool isInteger;
isInteger = (bool)stack.Arg1().NumericByRef().u1;
```

### ```String format```

```cpp
// get value
char *format;
format = (char *)stack.Arg2().RecoverString();
```

### ```int[] numberGroupSizes```

```cpp
// get ref to value container
CLR_RT_HeapBlock_Array *numberGroupSizes;
CLR_UINT32 numOfElements;
int sixthElement;

numberGroupSizes = stack.Arg6().DereferenceArray();

// Check for a null array and at least six elements before dereferencing.
if (numberGroupSizes == NULL || numberGroupSizes->m_numOfElements <= 5)
{
    NANOCLR_SET_AND_LEAVE(CLR_E_FAIL);
}

// get number of elements
numOfElements = numberGroupSizes->m_numOfElements;

// get the sixth element (index 5)
// cast necessary, because GetElement declared as CLR_INT8*, 
// but the C# code call placed items of Int32 type into array.
sixthElement = *((CLR_INT32 *)numberGroupSizes->GetElement(5));
```

## Returning from C++ function for C# code

Values should be returned via the ```CLR_RT_StackFrame &stack``` parameter.

### String

```cpp
char * ret;
// ... assign value to ret ...

// use helper methods to set return value
NANOCLR_SET_AND_LEAVE(stack.SetResult_String(ret));
```

## Returning with an Exception

```cpp
// see other CLR_E_* defined values
NANOCLR_SET_AND_LEAVE(CLR_E_FAIL);
```

Not sure on the differences, but there is a ```NotImplementedStub``` helper on ```CLR_RT_StackFrame &stack``` parameter may be used too:

```cpp
NANOCLR_SET_AND_LEAVE(stack.NotImplementedStub());
```

## Example managed-native development cycle

The managed-native border crossing development cycle could have significant time penalty.
Without any shortcuts the required steps are:

1. The native code changes should be compiled
2. The native code changes should be downloaded to the device
3. The managed code should be compiled
4. The managed code should be downloaded to the device
5. The code should be executed.

So two builds, two downloads required and two development environments involved.

Below you can find a suggestion which can be used in cases when the physical device's capabilities (lik GPIO ports, etc.) not affected by the development, only it's execution of the nanoCLR (like the number ToString() implementation) required.
It saved me a lot of time.

1. Write your managed code that requires native code support (see [How to call native code from managed code](#how-to-call-native-code-from-managed-code)), but DO NOT declare the native part as an ```extern``` method. Declare it as a "normal" private method instead. Add a simple implementation that supports the current state of your managed code, such as returning a constant that the managed feature expects from the native call. Finish the managed code against this stub. You can also write tests for your code using this "emulated" native behaviour, without leaving the managed code development environment.
2. Replace the stub with the correct ```extern``` declaration. Rebuild solution to get the appropriate corlib changes as described in [How to call native code from managed code](#how-to-call-native-code-from-managed-code).
3. Switch to native code development environment.
4. Add minimal implementation to the ```extern``` counterpart C++ function: just extract parameters from their CLR form to C++ form (see [How to handle the C++ parameter values received from a C# call](#how-to-handle-the-c-parameter-values-received-from-a-c-call)). The goal is: convert the managed-call-specific things into native C++. Forward call with the extracted parameters to a private func with same logical signature. Now you have a "clean" C++ function without any CLR specific parameter handling logic.
5. [Debug once](../building/build-esp32.md#debugging-nanoclr-without-special-hardware). Check that your "clean" C++ function receives all the parameters correctly from the managed call.
6. Implement the body of "clean" C++ function. At this moment you are not depending on managed call so you can write anywhere and with any development method, using tests to call your function without any need to setup extensive CLR objects just to test the code you are just developing. E.g. you can write and debug your code on <https://www.onlinegdb.com/>.
