# Guidelines for debugging .NET **nanoFramework** class libraries native code

## About this document

This document provides guidelines useful when debugging class libraries native code.
It doesn't care if the developer is using VS Code or other IDE.

Use managed libraries, firmware and tools from compatible generations. For generics, follow the [public preview prerequisites](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md). If an assembly fails to load, check the selected toolchain's native-version and checksum diagnostics as described in [package, assembly and native versions](../../architecture/guide-version-checksums.md).

The current startup sequence is in [`CLRStartup.cpp`](https://github.com/nanoframework/nf-interpreter/blob/main/src/CLR/Startup/CLRStartup.cpp); the execution engine is implemented in [`Execution.cpp`](https://github.com/nanoframework/nf-interpreter/blob/main/src/CLR/Core/Execution.cpp). Follow the source revision used by your firmware when setting breakpoints.

## How does an assembly load successfully

The assemblies with the class libraries and the managed application are loaded at startup from the deployment area in the FLASH memory.
When the `LoadDeploymentAssemblies()` is called the deployment area is sweep and all 'candidate' assemblies are validated. The validation steps are basically checking the start token, a valid header and the CRC32 of the full assembly. Only the ones that pass the complete set of validation make it to the assembly collection.

After this step a call to `g_CLR_RT_TypeSystem.ResolveAll()` happens in which the type system tries to resolve all the assemblies. This means that all the required types and methods (from all the assemblies) are available and in the correct versions.

Next comes the `g_CLR_RT_TypeSystem.PrepareForExecution()` which is only called if all the assemblies could be resolved along with the required types.

## Starting the execution engine

The managed application actually starts to be executed with a call to `g_CLR_RT_ExecutionEngine.Execute()`.
As long the managed code is being executed this will never exit.
When execution ends because of a serious exception or because there is no managed application to execute, the code flow reaches the `CLR_EE_DBG_IS( RebootPending )` line below the call to the execution engine.

## Summarizing

So, by setting break points at, or after, the above calls one can understand and perform a check if the assemblies are being loaded and/or the managed application being executed.
If something goes wrong (for instance) with an assembly failing to load the developer has to go deeper in order to find out the root cause. But that's a matter for another piece of documentation.
