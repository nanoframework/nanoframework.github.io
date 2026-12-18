# C/C++ Coding Style

For C/C++ files (*.c,*.cpp and *.h), use the clang-format major version specified by the [current CI installation template](https://github.com/nanoframework/nf-interpreter/blob/main/azure-pipelines-templates/download-install-llvm.yml) to ensure consistent code styling.
The rules and config files are included in the nf-interpreter repository.

## Using Visual Studio Code

If you are using Visual Studio Code we suggest that you install the [Clang-Format extension](https://marketplace.visualstudio.com/items?itemName=xaver.clang-format).
To have this extension working you need to have the clang-format.exe installed on your system.

LLVM.org doesn't provide a separate installer for this tool so follows a quick and dirty way of getting it.

1. Install the Clang-Format extension.
1. Install a matching LLVM release from the [LLVM releases page](https://github.com/llvm/llvm-project/releases/), checking the CI template for the version used by the target branch.
1. Take note of the path where you choose to install it.
1. Back in VS Code, open the settings and adjust the entry for `clang-format.executable` with the path to the executable. The new setting file will have a new entry with something similar to the following:

```json
"clang-format.executable" : "C:/Program Files/LLVM/bin/clang-format.exe"
```

You might have something slightly different in your setup.
Just remember the following: add that setting, the path that you've copied before, change it to have forward slashes and add the **clang-format.exe** at the end.

After following the above steps successfully you can now right click on any C, C++ or H file and hit 'Format Document'. The VS Code extension will take care that the document is properly formatted according to the coding style guidelines.

When you have the extension installed, you can request VS Code to automatically format a file on save by adding the following to your vscode settings.json file:

```json
{
    "editor.formatOnSave": true
}
```

>**WARNING**: Avoid automatic formatting on third-party files (.h, .c and .cpp). Formatting can introduce many changes that add no value and make it difficult to compare the file with the original or a template when the third-party software is updated.

You can turn clang auto format off and on around code you don't want reformatted.

Typically, turn off clang formatting at the top of the file, below the copyright notice, with:

```c
// clang-format off
```

At the end of the file, remember to turn it back on with:

```c
// clang-format on
```

## Using Visual Studio

If you are using Visual Studio, configure its formatting integration to use the clang-format version required by the target repository. Extension availability and built-in support vary by Visual Studio version.
