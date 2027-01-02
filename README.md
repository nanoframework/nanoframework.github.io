# Welcome to the .NET **nanoFramework** documentation source repository

[![Discord](https://img.shields.io/discord/478725473862549535.svg)](https://discord.gg/gCyBu8T)

![nanoFramework logo](https://github.com/nanoframework/Home/blob/main/resources/logo/nanoFramework-repo-logo.png)

-----

This repo contains the sources that generate the .NET **nanoFramework** documentation website.

## Feedback and documentation

For documentation, providing feedback, issues and finding out how to contribute please refer to the [Home repo](https://github.com/nanoframework/Home).

Join our Discord community [here](https://discord.gg/gCyBu8T).

## Credits

The list of contributors to this project can be found at [CONTRIBUTORS](https://github.com/nanoframework/Home/blob/master/CONTRIBUTORS.md).

## Device documentation

The pipeline imports device Markdown from `nanoFramework.IoT.Device`, then runs `.\Generate-DeviceDocumentation.ps1`. This generates navigation pointing directly to device pages, with `System.*` bindings grouped under System, adds an alphabetical bulleted device list with NuGet badges before the device links to `devicesdetails/index.md`, and updates the category list's local device links. Package IDs come from each binding's NuGet specification, not from its folder name. Nested documentation pages remain individual navigation entries.

Between `docfx metadata` and `docfx build`, the pipeline runs `.\Add-DeviceApiLinks.ps1` to link the API reference (`devices/`) and the device pages (`devicesdetails/`) in both directions. Each binding's `.nfproj` assembly names determine which namespaces and types belong to it. Links on API pages are generated as DocFx overwrite files in `apidoc/devices/`, so the XML documentation is preserved; device pages get an "API reference" section listing their namespaces.

The pipeline also runs `.\Add-ApiRepositoryLinks.ps1` at that point to add source links to the class library (`api/`) and device binding (`devices/`) API pages. Type pages link to the files declaring the type, at the commit that was built. The lookup uses project compile items, including linked files and imported shared projects, and SDK-style default source files. It reads these items statically, so conditional items may include sources from multiple configurations. Namespace pages, and types whose file isn't found, link to the repository. The repository is the Git remote of the clone containing the project that builds the assembly. Links are generated in `apidoc/api/` and added to the existing device overwrites in `apidoc/devices/`.

Edit the overview text above `<!-- devices-list -->` in `devicesdetails/index.md`; the content below that marker is generated. Device descriptions and category badges are maintained in the bindings repository.

The Pester test suites require Pester 5 or later and validate the generated documentation and solution cleanup. Install it with `Install-Module Pester -MinimumVersion 5.0 -Scope CurrentUser`. On Windows, the bundled Pester 3.4.0 can cause a publisher conflict; after verifying the PowerShell Gallery publisher, use `Install-Module Pester -MinimumVersion 5.0 -Scope CurrentUser -Force -SkipPublisherCheck` for a side-by-side installation. In a fresh PowerShell session, run `Import-Module Pester -MinimumVersion 5.0`, then `Invoke-Pester .\Generate-DeviceDocumentation.Tests.ps1, .\Add-DeviceApiLinks.Tests.ps1, .\Add-ApiRepositoryLinks.Tests.ps1`.

The documentation pipeline removes sample and test projects from IoT binding solutions before compiling the API reference; the binding libraries remain in the build. Other class-library solutions retain their existing sample-only cleanup policy. Run the solution-cleanup tests with `Invoke-Pester .\common.Tests.ps1`; they require .NET SDK 9.0.200 or later for `.slnx` support.

## Samples documentation

Edit `samplesdetails/index.md` for the samples overview. The pipeline imports sample documentation from the [Samples repository](https://github.com/nanoframework/Samples) and keeps its nested folder and file navigation using `DocFxTocGenerator`. Unlike the device list, sample packs are not flattened. The overview's edit link points to this repository; imported sample documentation links back to the Samples repository.

## License

The .NET **nanoFramework** contributors grant you a license to the .NET **nanoFramework** documentation and other content in this repository under the [Creative Commons Attribution 4.0 International Public License](https://creativecommons.org/licenses/by/4.0/legalcode),
see the [LICENSE](LICENSE) file, and grant you a license to any code in this repository under the [MIT License](https://opensource.org/licenses/MIT), see the
[LICENSE-CODE](LICENSE-CODE) file.

## Code of Conduct

This project has adopted the code of conduct defined by the [Contributor Covenant](https://contributor-covenant.org/)
to clarify expected behavior in our community.
