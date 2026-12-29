# C# Coding Style

For non code files (xml etc) our current best guidance is consistency. When editing files, keep new code and changes consistent with the style in the files. For new files, it should conform to the style for that component. Last, if there's a completely new component, anything that is reasonably broadly accepted is fine.

The general rule we follow is "use Visual Studio defaults". For details check the [Naming Guidelines](https://learn.microsoft.com/en-us/dotnet/standard/design-guidelines/naming-guidelines) of .NET guide.

1. We use [Allman style](https://en.wikipedia.org/wiki/Indent_style#Allman_style) braces, where each brace begins on a new line. Even a single line statement block should go with braces and nested in other statement blocks that use braces.
2. We use four spaces of indentation (no tabs).
3. We use `_camelCase` for internal and private fields and use `readonly` where possible. Prefix static fields with `s_` and thread static fields with `t_`. When used on static fields, `readonly` should come after `static` (i.e. `static readonly` not `readonly static`).
4. We avoid `this.` unless absolutely necessary.
5. We always specify the visibility, even if it's the default (i.e.
   `private string _foo` not `string _foo`). Visibility should be the first modifier (i.e.
   `public abstract` not `abstract public`).
6. Namespace imports should be specified at the top of the file, *outside* of
   `namespace` declarations and should be sorted alphabetically.
7. Avoid more than one empty line at any time. For example, do not have two
   blank lines between members of a type.
8. Add an extra empty line after a closing bracket `}` except if another closing bracket follows or another instruction like `else` follows.
9. Avoid spurious free spaces.
   For example avoid `if (someVar == 0)...`, where the dots mark the spurious free spaces.
   Consider enabling "View White Space (Ctrl+E, S)" if using Visual Studio, to aid detection.
   Tip: use `Ctrl+K, Ctrl+D` in Visual Studio to clean up indentation and extra spaces.
10. If a file happens to differ in style from these guidelines (e.g. private members are named `m_member`
   rather than `_member`), the existing style in that file takes precedence.
11. We only use `var` when it's obvious what the variable type is (i.e. `var stream = new FileStream(...)` not `var stream = OpenStandardInput()`).
12. We use language keywords instead of BCL types (i.e. `int, string, float` instead of `Int32, String, Single`, etc) for both type references as well as method calls (i.e. `int.Parse` instead of `Int32.Parse`).
13. We use PascalCasing to name all our constant local variables and fields. The only exception is for interop code where the constant value should exactly match the name and value of the code you are calling via interop.
14. We use ```nameof(...)``` instead of ```"..."``` whenever possible and relevant.
15. Fields should be specified at the top within type declarations. Constants come first, then fields, starting with static fields; constructors follow the fields. Keep member order clear and consistent.
16. Always add intellisense (the /// comments) on all the public elements, including the return type, the params.
17. Use the *exception* to describe exceptions in the intellisense comment and **avoid** adding text to the exception you raise. This will save space on the PE code. But **do** use them is contributing to the one of the tool like nanoff.
18. Don't forget the header, the 2 lines simplified version can be used.
19. Try to avoid abbreviations and use longer names where it makes sense. Well-known abbreviations such as HTTP are acceptable. When using abbreviations, follow the naming pattern: for example, use `HttpSomething` for a function named `Something` that uses `HTTP`. This also applies to namespaces, classes, properties and variable names.

We have provided an EditorConfig file `.editorconfig` at the root of each repository that contains the code style rules. If a repository does not yet have the `.editorconfig` file, it should be copied from the [project source template directory](https://github.com/nanoframework/.github/blob/main/VS%20templates%2Bconfig/.editorconfig). Which should be kept up to date. Note that there is also a spelling exclusion file along with it: spelling_exclusion.dic.

The EditorConfig also configures the Visual Studio spell checker. The spell checker is not enabled by default; it can be turned on or off by a button on the toolbar (the button with text *abc* and a green checkmark) or via the menu *Edit | Advanced | Toggle Spell Checker*. At the moment it can analyse the C#, C++ and Markdown files that are open in the IDE. Code files typically contain jargon that is not recognised, e.g., the name of a communication protocol. If the spell checker flags such a word, choose to ignore it. The word will be added to the `spelling_exclusion.dic` file at the root of the repository.

## Example File

This small example illustrates naming, visibility, documentation and braces without relying on generics or desktop-only APIs.

```C#
// Licensed to the .NET Foundation under one or more agreements.
// The .NET Foundation licenses this file to you under the MIT license.

using System;
namespace Example
{
    /// <summary>
    /// Counts accepted items.
    /// </summary>
    public class ItemCounter
    {
        private const int MaximumRetries = 3;

        private static int s_instanceCount;

        private readonly int _initialCount;
        private int _count;

        /// <summary>
        /// Initializes a new instance of the <see cref="ItemCounter"/> class.
        /// </summary>
        public ItemCounter(int initialCount)
        {
            _initialCount = initialCount;
            _count = initialCount;
            s_instanceCount++;
        }

        /// <summary>
        /// Gets the number of accepted items.
        /// </summary>
        public int Count => _count;

        /// <summary>
        /// Counts a non-null item.
        /// </summary>
        /// <param name="item">The item to count.</param>
        /// <exception cref="ArgumentNullException">The item is null.</exception>
        public void Add(object item)
        {
            if (item == null)
            {
                throw new ArgumentNullException();
            }

            _count++;
        }
    }
}
```
