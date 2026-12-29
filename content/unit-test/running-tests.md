# Running Unit Tests on .NET **nanoFramework**

You first need to setup your .NET **nanoFramework** Unit Test project. For this, you have 2 options, either you create a `NFUnitTest` project from Visual Studio, either you add a the nanoFramework.TestFramework NuGet to your class library project.

Use a test template, TestFramework package, adapter, class libraries and firmware that support the same stable or generics-preview project family. Do not mix stable and preview libraries; consult the [generics preview prerequisites](https://github.com/nanoframework/nf-interpreter/blob/main/README-GENERICS.md) and the selected test tooling's instructions.

## Setting up through Visual Studio project template

You can as well simply create a new Visual Studio NFUnitTest project that will already contains all the needed elements.

![test VS project](../../images/test-project-template.png)

### Setting up Unit Tests through NuGet

Add the `nanoFramework.TestFramework` NuGet package to your .NET **nanoFramework** test project:

![add test NuGet](../../images/test-nuget-test-framework.jpg)

For the Visual Studio adapter, start with the runsettings file supplied by your selected package. For example, the [v3.0.87 template](https://github.com/nanoframework/nanoFramework.TestFramework/blob/v3.0.87/source/runsettings/nano.runsettings) contains:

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

These settings configure the **host test runner**, not the target device's framework version. Follow the selected package's settings rather than treating `Framework40` as a universal discovery requirement.

In Visual Studio, select **Test > Configure Run Settings > Select Solution Wide runsettings File** and choose the file, including if it is named `nano.runsettings`. Alternatively, a file named `.runsettings` at the solution root can be detected when automatic detection is enabled. Merely placing a file beside an `.nfproj` does not ensure it is selected. See [Visual Studio runsettings configuration](https://learn.microsoft.com/en-us/visualstudio/test/configure-unit-tests-by-using-a-dot-runsettings-file).

VS Code has its own testing integration and settings; see the [VS Code testing guide](https://github.com/nanoframework/nf-VSCodeExtension/blob/main/docs/testing.md).

## Discover the tests

With the compatible Visual Studio adapter installed and the settings selected, build the project to discover its tests:

![test discover](../../images/test-discovered.jpg)

This is automatic and you just need to build. If any issue, you can try the `Rebuild` option, it will force a rediscovery of the tests.

## Running the tests on a real hardware

You'll have to adjust the `.runsettings` file entry `IsRealHardware` to true:

```xml
<IsRealHardware>True</IsRealHardware>
```

Set `<RealHardwarePort>` to the device's port. `COM3` in the v3.0.87 template is an example: replace it with your port, or leave it empty to let the adapter detect devices and use the first available one. Ensure the selected settings file is active before running; the tests are then deployed to the device.

## Running the tests

In Visual Studio, press the play button for all tests or select a test. In case of success, you'll see something like this:

In VS Code, selecting an individual test still runs the full deployed suite internally and reports the selected result; see its [known limitations](https://github.com/nanoframework/nf-VSCodeExtension/blob/main/docs/testing.md#known-limitations).

![test success](../../images/test-success.jpg)

In case one of your test will fail, you'll see this:

![test failed](../../images/test-failed.jpg)

Some tests may be skipped, they will appear like this:

![test skipped](../../images/test-skipped.jpg)

## Test results and code highlighting

Visual Studio can show test results alongside test methods and related code:

![test highlight](../../images/test-code-highlight.jpg)

In case of failure, you'll get the same:

![test failed](../../images/test-integration-vs-failed.jpg)

These indicators are not measured code coverage. The nanoFramework CLR does not support coverage instrumentation; see the [testing limitations](https://github.com/nanoframework/nf-VSCodeExtension/blob/main/docs/testing.md#known-limitations).

## Running the tests in a pipeline

The tests can be run in a pipeline using `vstest.Console.exe` and the `nanoFramework.TestAdapter.dll` from the package. Specify the settings file with `/Settings:path\to\nano.runsettings` and configure the adapter path for the installed package; see [VSTest command-line options](https://learn.microsoft.com/en-us/visualstudio/test/vstest-console-options). The file paths and available runner depend on the build environment.

## Updating the NuGet

When you are updating the NuGet if you've done changes into your `.runsettings` file, you will be prompt to replace the file, depending on the choices you have done, you may want to save your choices and merge them into the new file. We do recommend to use the new file and adjust it.

![replace NuGet](../../images/test-replace-runsettings.jpg)
