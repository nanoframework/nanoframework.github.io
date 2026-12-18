# Using Ninja to build .NET **nanoFramework** firmware

## Inside VS Code using CMake Tools

For the interpreter's preset-based build, install Ninja and select a configure preset that specifies `generator: "Ninja"`. Ensure `ninja` is on `PATH`, or set `CMAKE_MAKE_PROGRAM` in that configure preset's `cacheVariables` to the full executable path. See [CMake presets](../cmake-presets.md).

When CMake Tools uses presets, it ignores the `cmake.generator` and `cmake.configureSettings` VS Code settings. The following settings apply only to a non-preset/legacy workflow:

1. Download and place the Ninja executable in a folder.
2. Edit the `settings.json` file that VS Code places inside the .vscode folder
3. Find a line for `"cmake.generator"`. If you don't have one just add it like this: `"cmake.generator": "Ninja",`
4. Find a line for `"cmake.configureSettings"`. This is where the full path to the Ninja executable should be set. Mind the forward slashes.
   If you don't have one just add a block like this: `"cmake.configureSettings": { "CMAKE_MAKE_PROGRAM": "E:/ninja/ninja.exe" },`

And that is it! Hit <kbd>F7</kbd> or click the build configuration options for CMake Tools at the bottom toolbar.

## Performance comparison

A historical test compared NMake and Ninja for a complete build (nanoBooter and nanoCLR) for a STM32F429I_DISCOVERY target with debugger and GPIO enabled. Results vary by machine and configuration.

| Build tool | Time to complete build |
| ---------- | ---------------------- |
| NMake      | 3m 17sec               |
| Ninja      | 1m 19sec               |
