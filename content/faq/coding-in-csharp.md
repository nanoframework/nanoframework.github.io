# Coding in C\#

## Can I use auto-properties in classes

Yes. Ordinary auto-properties such as `public int Value { get; set; }` are supported, including in stable projects; see the [JSON configuration sample](https://github.com/nanoframework/Samples/blob/main/samples/Json/JsonConfigurationStore/Configuration.cs).

## I have a Solution that targets both nanoFramework and standard .NET and would like to share/reuse code in both platforms. I know I can't reference assemblies from one into the other. How can I accomplish this

Your best option is to use a shared project to hold the common code. Put there the classes that are to be used in both platforms. You can go all the way into this reusability by using compiler constants, compiler defines and even partial classes.
For a small example on this check the [ToString sample](https://github.com/nanoframework/Samples/tree/master/samples/ToStringTest) on our samples repo. It's using this technic to share code between a nanoFramework app and a .NET console app.

## I need to debug something in a class library how can I easily replace the NuGet reference with the real project

Add the compatible class library project to your solution, remove its package reference from the consuming project, and add a project reference instead. After debugging, restore the package reference and remove the project reference. Use matching stable or preview dependencies and firmware. The older [NuGet Reference Switcher](https://marketplace.visualstudio.com/items?itemName=RicoSuter.NuGetReferenceSwitcherforVisualStudio2017) is published for Visual Studio 2017; do not assume it supports newer versions.
