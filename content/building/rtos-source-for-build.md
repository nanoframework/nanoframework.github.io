# Building .NET **nanoFramework** firmware with local RTOS source vs RTOS source from repository

When building .NET **nanoFramework** firmware the developer has two options: either using a local path for the RTOS source code or downloading it from the official repository.
This document aims to give you an brief overview of the differences between these two so you can choose the option that best fits your use scenario.

## Source from official repository

When no local source is configured, the build can fetch the RTOS from the repository configured for the target. For example, ChibiOS uses CMake FetchContent and Git. The first download depends on your internet connection.

Downloaded ChibiOS sources are cached in the build tree. Its FetchContent declarations use `UPDATE_DISCONNECTED ON`; do not assume every build checks or merges upstream changes. Acquisition and update behavior can differ for other platforms.

This option it's great for automated builds or when you don't have (or don't want) the repo cloned to your local storage device.

The configured repository and revision determine which sources are fetched.

An obvious disadvantage is that if the build folder is cleaned (required when switching between target boards) the 'cached' repo will be gone and a full download will occur when the project is next built.

## Source from local clone

Use the source option for the selected platform, for example `-DCHIBIOS_SOURCE_FOLDER="path/to/ChibiOS"` or `FREERTOS_SOURCE_FOLDER` for FreeRTOS. The [tools and repositories template](https://github.com/nanoframework/nf-interpreter/blob/main/config/user-tools-repos.TEMPLATE.json) lists the available local-source options. ChibiOS uses the supplied `SOURCE_DIR` directly rather than copying the clone into the build cache.

This option is preferable when you have a local clone of the repo and you don't want to increase the build time with checks on the repo and downloading it or wish to target a different branch.

The downside is that you have to manage the update process for the RTOS repo yourself.

Another important aspect to consider is the branch or tag that you have to **to _manually_ checkout**. Not doing this is synonym of using the default branch that contains the development files and is not a stable version, which is probably not what you want to use.
So, make sure that you checkout the branch or tag matching the currently supported stable version. In doubt ask in the Discord channel.

Cleaning the build folder does not remove a separate local clone.
