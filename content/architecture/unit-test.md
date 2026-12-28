# Unit Test for nanoFramework architecture

This document gives explanation on how the nanoFramework Unit Test platform is build and how everything is working together. The all up architecture can be described like that:

![unit test architecture](../../images/test-architecture.png)

nanoFramework test platform is relaying on Visual Studio test platform (vstest) and uses the concept of Adapter. You'll fine more details information [here](https://github.com/Microsoft/vstest-docs/blob/master/RFCs/0004-Adapter-Extensibility.md).

In short, vstest offers extensibility for an integration into Visual Studio but as well as in command line for capacity to run on pipelines. We've been building a specific component, `nanoFramework.TestAdapter` for this purpose. It does implement the 2 interfaces described into the detailed information and a third one to use specific parameters like time out, if the tests has to run on real hardware or in the Win32 nanoCLR. The architecture is the exact same if the tests are on the Win32 nanoCLR or done on real hardware. The only difference is the output console which in the case of a real hardware is pulled from the serial debug port.

One interface is `ITestDiscoverer`, which Visual Studio uses to gather tests. vstest calls the adapter for each build and passes the generated DLL or executable and build context. The adapter finds the `.nfproj`, parses C# files for nanoFramework test attributes and returns the discovered tests to vstest.

Start with the runsettings supplied by the selected TestFramework package. The [v3.0.87 template](https://github.com/nanoframework/nanoFramework.TestFramework/blob/v3.0.87/source/runsettings/nano.runsettings) uses `net48` and `x64` for the host runner; those values are not firmware targets. See [running tests](../unit-test/running-tests.md) for Visual Studio settings selection and device configuration.

```xml
<?xml version="1.0" encoding="utf-8"?>
<RunSettings>
   <!-- Configurations that affect the Test Framework -->
   <RunConfiguration>
       <ResultsDirectory>.\TestResults</ResultsDirectory><!-- Path relative to solution directory -->
       <TestSessionTimeout>120000</TestSessionTimeout><!-- Milliseconds -->
       <TargetFrameworkVersion>net48</TargetFrameworkVersion>
       <TargetPlatform>x64</TargetPlatform>
   </RunConfiguration>
   <nanoFrameworkAdapter>
    <Logging>None</Logging>
    <IsRealHardware>False</IsRealHardware>
    <RealHardwarePort>COM3</RealHardwarePort>
    <CLRVersion></CLRVersion>
    <PathToLocalCLRInstance></PathToLocalCLRInstance>
   </nanoFrameworkAdapter>
</RunSettings>
```

Visual Studio will then display them. In this case, they are still not run once discovered except if you've selected this option.

When tests are run, `ITestExecutor` receives the selected test list and deploys or launches it. For hardware, the adapter deploys `UnitTestLauncher`, `mscorlib` and `nanoFramework.TestFramework` with the test assembly, while the Win32 nanoCLR receives the corresponding assemblies and executable as a process. The `UnitTestLauncher` uses reflection to load the test assembly and execute setup, test and cleanup methods.

The `UnitTestLauncher` must be built and deployed in Debug configuration. An optimized build cannot produce the console output that the test adapter needs to read.

The adapter parses the launcher output. For hardware, enable `IsRealHardware` and set `RealHardwarePort` to the connected device's port, or leave it empty to use device detection.

Once the tests finishes to run, the status is returned. Simple string output with the status of the test, the name of the method and the time it run or the exception. `Test passed: MethodName, 1234` or `Test failed: MethodName, Detailed exception`.

This is passed back to vstest and then displayed into Visual Studio.

If the vstest.console.exe is used, the executor will be just a list of dll and exe, the discovery phase is called internally and a list of tests and their status is then returned using the same principal.

## Distributing everything in a transparent way

The `nanoFramework.TestFramework` NuGet package supplies the framework, launcher and Visual Studio adapter. The adapter's nanoCLR setup depends on its version and settings; consult the package and [running-tests guide](../unit-test/running-tests.md). Select the settings file in Visual Studio rather than assuming a file in the project directory is automatically active.

The Visual Studio nanoFramework unit test project template is another way to get started. It adds the NuGet package and a runsettings file to the project.

## Where to look next

The current status and information about usage is available under [Unit Test](../unit-test/index.md).
