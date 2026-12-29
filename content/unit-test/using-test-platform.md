# Using nanoFramework.TestFramework

The core component to prepare your tests is `nanoFramework.TestFramework`. The examples below use its v3.0.87 API; older aliases may still exist but are obsolete.

## The attributes

The classes and tests methods are recognized using attributes. You'll find the following ones:

- `[TestClass]`: this attribute is used on a class, without this attribute on the calls, the class won't be considered as a a valid Unit Test and the test methods inside will be ignored. You can have as many classes as you want with this attribute. Each class can then contain as many tests methods, setup and cleanup as you want.
- `[TestMethod]`: this attribute is used on any method where you'll have tests running inside. You can have as many methods with this attribute as you want.
- `[Setup]`: this attribute is used on any method. This test will be called first. While you technically have as many of those functions per class, it is recommended to only use 1 per class. Typical usage is to setup hardware you'll need to have running for all the tests methods.
- `[Cleanup]`: this attribute is used on any method. This test will be called last, after the all the tests methods. While you technically have as many of those functions per class, it is recommended to only use 1 per class.

In the [v3.0.87 launcher](https://github.com/nanoframework/nanoFramework.TestFramework/blob/v3.0.87/source/UnitTestLauncher/Program.cs), setup runs once per class before its tests and cleanup runs once after them, rather than around each test. If setup is skipped, the launcher skips the class's tests and cleanup. Other launcher versions may differ.

## Attributes usage

Here is a typical example of how you can use the attributes:

```csharp
using System;
using System.Diagnostics;
using nanoFramework.Runtime.Native;
using nanoFramework.TestFramework;

namespace nanoFramework.TestFramework.Test
{
    [TestClass]
    public class TestOfTest
    {
        [TestMethod]
        public void TestRaisesException()
        {
            Debug.WriteLine("Test will raise exception");
            Assert.ThrowsException(typeof(Exception), ThrowMe);
        }

        private void ThrowMe()
        {
            throw new Exception("Test failed and it's a shame");
        }

        [Setup]
        public void RunSetup()
        {
            Debug.WriteLine("Setup");
        }

        [TestMethod]
        public void TestStringComparison()
        {
            Debug.WriteLine("Test string, Contains, EndsWith, StartWith");
            // Arrange
            string tocontains = "this text contains and end with contains";
            string startcontains = "contains start this text";
            string contains = "contains";
            string doesnotcontains = "this is totally something else";
            string empty = string.Empty;
            string stringnull = null;
            // Assert
            Assert.Contains(contains, tocontains);
            Assert.DoesNotContains(contains, doesnotcontains, "Your own error message");
            Assert.DoesNotContains(contains, empty);
            Assert.IsNull(stringnull);
            Assert.StartsWith(contains, startcontains);
            Assert.EndsWith(contains, tocontains);
        }

        [TestMethod]
        public void MethodWillSkippIfFloatingPointSupportNotOK()
        {
            var sysInfoFloat = SystemInfo.FloatingPointSupport;
            if ((sysInfoFloat != SystemInfo.FloatingPoint.DoublePrecisionHardware) && (sysInfoFloat != SystemInfo.FloatingPoint.DoublePrecisionSoftware))
            {
                Assert.SkipTest("Double floating point not supported, skipping the Assert.Double test");
            }

            double on42 = 42.1;
            double maxDouble = double.MaxValue;
            Assert.AreEqual(42.1, on42);
            Assert.AreEqual(double.MaxValue, maxDouble);
        }

        public void Nothing()
        {
            Debug.WriteLine("Nothing and should not be called");
        }

        [Cleanup]
        public void Cleanup()
        {
            Debug.WriteLine("Cleanup");
        }
    }
}
```

The floating-point example also needs a compatible `nanoFramework.Runtime.Native` package. As shown above, decorate the class and test methods with the corresponding attributes.

Test methods return `void`. Ordinary tests, setup and cleanup methods take no arguments; parameterized tests can accept arguments supplied by `[DataRow]`:

```csharp
[TestMethod]
[DataRow(1, 2, 3)]
[DataRow(5, 6, 11)]
public void Addition(int first, int second, int expected)
{
    Assert.AreEqual(expected, first + second);
}
```

In VS Code, keep each `[DataRow(...)]` attribute on one line for discovery. See the [VS Code testing guide](https://github.com/nanoframework/nf-VSCodeExtension/blob/main/docs/testing.md#datarow-parameterised-tests).

The test *pass* if there is **no** exception happening in the function. If any exception happens in the function, it is considered as *failed*.

## Function visibility

Test, setup and cleanup methods must be `public void`; private or internal methods are not discovered. Parameterized test methods accept the arguments from their data rows.

## Asserting in the test functions

As for most of the famous .NET Unit Test platform, the concept of `Assert` is present as well in .NET **nanoFramework**. You can see in the previous example some of those `Assert` functions. They take one or two arguments and are straight forward to use.

If there is an issue in those Assert function, an exception is raised.

Note that `Assert` functions can accept a custom message. For example: `Assert.AreEqual(42, 43, "My custom message saying that 42 is not equal to 43");`

### Assert.ThrowsException

This checks if a specific function will throw an exception. Usage:

```csharp
Assert.ThrowsException(typeof(ExceptionTypeToCatch), AFunctionToCall);
```

Where:

- `ExceptionTypeToCatch` is the expected exception type, for example `ArgumentException`. The v3.0.87 implementation compares the exact exception type.
- `AFunctionToCall` is an `Action`, so a function you can call to check if an exception is raised.

See the pattern in the previous example.

### Assert.IsTrue and Assert.IsFalse

Simply check if something is True or False

```csharp
bool boola = true;
Assert.IsTrue(boola);
```

### Assert.AreEqual and Assert.AreNotEqual

`Assert.AreEqual` compares expected and actual values; `Assert.AreNotEqual` checks that they differ. For element-by-element collection comparison, use `CollectionAssert.AreEqual` or `CollectionAssert.AreNotEqual`.

```csharp
Assert.AreEqual(elementa, elementb);
```

```csharp
Assert.AreNotEqual(elementa, elementb);
```

### Assert.IsNull and Assert.IsNotNull

Those functions check that an element is null or not null.

```csharp
object objnull = null;
object objnotnull = new object();
Assert.IsNull(objnull);
Assert.IsNotNull(objnotnull);
```

### Assert.IsInstanceOfType and Assert.IsNotInstanceOfType

These functions check the actual type of an object. In v3.0.87 they compare exact types, not base-type assignability.

```csharp
object value = 42;
Assert.IsInstanceOfType(value, typeof(int));
Assert.IsNotInstanceOfType(value, typeof(long));
```

### CollectionAssert.Empty and CollectionAssert.NotEmpty

Use these methods to check that a non-null collection is empty or contains at least one item:

```csharp
int[] empty = new int[0];
int[] values = new int[] { 1 };
CollectionAssert.Empty(empty);
CollectionAssert.NotEmpty(values);
```

In TestFramework v3.0.87, the older `Assert.Empty` and `Assert.NotEmpty` methods are obsolete aliases. The `CollectionAssert` methods reject null collections.

### Assert.AreSame and Assert.AreNotSame

Functions to check that objects are the same or different.

```csharp
object obja = new object();
object objb = new object();
Assert.AreNotSame(obja, objb);
objb = obja;
Assert.AreSame(obja, objb);
```

### Assert for String checking

A set of functions to help checking strings is available. They allow most of the common scenarios, checking that a string contains specific elements, start with, end with as well as not containing some elements.

```csharp
// Arrange
string tocontains = "this text contains and end with contains";
string startcontains = "contains start this text";
string contains = "contains";
string doesnotcontains = "this is totally something else";
string empty = string.Empty;
string stringnull = null;
// Assert
Assert.Contains(contains, tocontains);
Assert.DoesNotContains(contains, doesnotcontains);
Assert.DoesNotContains(contains, empty);
Assert.IsNull(stringnull);
Assert.StartsWith(contains, startcontains);
Assert.EndsWith(contains, tocontains);
```

The string assertions reject null arguments; use `Assert.IsNull` when checking for null.

### Outputting messages from the tests

It's possible to output messages from the Unit Tests using `OutputHelper.Write` and `OutputHelper.WriteLine`. These work exactly as `Debug.Write` and `Debug.WriteLine` so simple or formatted output is available.

```csharp
OutputHelper.WriteLine("This is a message from Unit Test XYZ!");
```

```csharp
OutputHelper.WriteLine($"This is another message from Unit Test XYZ, showing that {someVariable.Length} can be output too.");
```

### Skipping a test

You can skip a test by using `Assert.SkipTest`. You can place an explanation like this:

```csharp
Assert.SkipTest("Double floating point not supported, skipping the Assert.Double test");
```

**Important**: if you skip the `Setup` test, all the class `TestMethod` will be skipped as well. This is a convenient way to skip some specific hardware tests if the current hardware does not support them for example. This will allow to build different classes for different hardware for example and having only the right tests being executed.
