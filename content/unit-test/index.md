# .NET **nanoFramework** unit testing

nanoFramework provides the `nanoFramework.TestFramework` unit test package.

## What is nanoFramework.TestFramework

`nanoFramework.TestFramework` provides attributes and assertions for .NET **nanoFramework** tests.

The framework includes multiple elements that are including in a single NuGet!

- `nanoFramework.TestFramework` which contains the test attributes and `Assert` classes.
- `nanoFramework.UnitTestLauncher` which is the engine launching and managing the Unit Tests.
- `nanoFramework.TestAdapter` which is the Visual Studio Test platform adapter, allowing to have the test integration in Visual Studio.

The integration looks like that:

![test integration](../../images/test-integration-vs.jpg)

And the integration will point you up to your code for successful or failed tests:

![test integration failed](../../images/test-integration-vs-failed.jpg)

## Using nanoFramework.TestFramework

Add the [`nanoFramework.TestFramework`](https://www.nuget.org/packages/nanoFramework.TestFramework) NuGet package to your nanoFramework test project. Use compatible test tooling, libraries and firmware; see [running tests](running-tests.md) and [constraints](constraints-limitations.md).

![test NuGet](../../images/test-nuget-test-framework.jpg)

Once you'll build your project, the tests will be automatically discovered:

![test discovered](../../images/test-discovered.jpg)

You can then run all the tests and you'll get the result:

![test success](../../images/test-success.jpg)

Some tests may be skipped, they will appear like this:

![test skipped](../../images/test-skipped.jpg)

## Creating a new Visual Studio NFUnitTest project

You can as well simply create a new Visual Studio NFUnitTest project that will already contains all the needed elements.

![test VS project](../../images/test-project-template.png)

## Running tests in VS Code

The nanoFramework VS Code extension also provides Test Explorer profiles for the emulator and connected devices. Follow the [VS Code testing guide](https://github.com/nanoframework/nf-VSCodeExtension/blob/main/docs/testing.md) for its prerequisites, discovery and run settings; its integration differs from the Visual Studio adapter shown above.

## Detailed usage

You will find the [detailed usage](using-test-platform.md), [how to run the tests](running-tests.md) and the [constraints/limitations](constraints-limitations.md) of the platform in the other documents.

If you are interested into the architecture, please check out [this detailed page](../architecture/unit-test.md).
