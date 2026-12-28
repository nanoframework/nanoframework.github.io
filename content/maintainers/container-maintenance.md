# Container maintenance

## Adjusting the Dockerfile images

The Dockerfile source images are located in the platform directories under `.devcontainer` in `nf-interpreter`. For example, `.devcontainer/All/Dockerfile.All.SRC` and `.devcontainer/TI/Dockerfile.TI.SRC` are the source Dockerfiles for All and TI, and their consumer Dockerfiles, `Dockerfile.All` and `Dockerfile.TI`, live alongside them. The repository also has separate source and consumer Dockerfiles for the other platforms, including ChibiOS, ChibiOS-RP, ESP32, FreeRTOS-NXP, and ThreadX.

When changing a dependency or SDK version:

* [ ] Update every source Dockerfile that clones or otherwise uses the changed repository or SDK.
* [ ] Select a new version for each changed image and update its consumer Dockerfile. Do not assume that all image versions move together.
* [ ] Check the matching workflow for each changed image. The workflow reads the version from the consumer Dockerfile and publishes the source image under the repository owner's GHCR namespace. Do not add or change a hard-coded container version in the workflow.
* [ ] Confirm that the workflow is triggered by the consumer Dockerfile change and that the repository variable `PUBLISH_DOCKER_IMAGE` is set to `true`. If needed, use the approved manual workflow dispatch.
* [ ] Verify the published tag, rebuild the affected dev container, and test the affected platform.

Increase the minor version for a normal dependency or SDK update, for example `v1.5` to `v1.6`. Use a major version bump for a genuinely breaking or major change. Different images may have different current versions.

### Worked example: changing the TI SimpleLink SDK

* [X] Update every source Dockerfile that uses the SDK.
  * Update `TI_SL_CC13x2_26x2_SDK_TAG` in the relevant target `CMakeLists.txt`, for example to `4.40.04.04`.
  * Find every `git clone --branch 4.40.04.04 https://github.com/nanoframework/SimpleLink_CC13x2_26x2_SDK.git` in the source Dockerfiles and update the matching clone in the All source Dockerfile, the TI source Dockerfile, and any other affected source Dockerfiles.
  * Some cloned repositories are referenced by almost every image, so check all source Dockerfiles and do not stop after updating All and TI.
* [X] Select a new version for each changed image and update its consumer Dockerfile.
  * For All, change `FROM ghcr.io/nanoframework/dev-container-all:<previous-tag>` to `FROM ghcr.io/nanoframework/dev-container-all:<new-tag>`.
  * For TI, change `FROM ghcr.io/nanoframework/dev-container-ti:<previous-tag>` to `FROM ghcr.io/nanoframework/dev-container-ti:<new-tag>`.
  * Update the consumer Dockerfile for every other changed image using its corresponding `ghcr.io/nanoframework/dev-container-<name>:<tag>` image.
* [X] Check the matching workflows.
  * The [All workflow](https://github.com/nanoframework/nf-interpreter/blob/main/.github/workflows/devcontainer-all.yaml) builds `.devcontainer/All/Dockerfile.All.SRC`, and the [TI workflow](https://github.com/nanoframework/nf-interpreter/blob/main/.github/workflows/devcontainer-ti.yaml) builds `.devcontainer/TI/Dockerfile.TI.SRC`.
  * The workflows read the version from `Dockerfile.All` or `Dockerfile.TI`; they do not contain a hard-coded container version that needs updating.
  * Check the workflow for every other changed platform.
* [X] Publish and verify.
  * Automatic builds run only for a push to `main` that changes a matching consumer Dockerfile, such as `**Dockerfile.All` or `**Dockerfile.TI`. Changing only a `.SRC` file does not trigger a build.
  * Publishing is enabled only when the `PUBLISH_DOCKER_IMAGE` repository variable is set to `true`. The workflow can also be started manually with **Run workflow** when manual publication is approved.
  * Verify the newly published tag in GHCR and rebuild and test each affected dev container.

## Publishing a new package

A newly published package may be private. After its first successful publication:

1. Open the [organization's packages](https://github.com/orgs/nanoframework/packages), select the package, and open **Package settings**.
1. If the package belongs to `nf-interpreter`, select **Connect repository** to associate it with the source repository.
1. Review access settings and, if policy requires it, enable **Inherit access from repository**. This changes permissions, not visibility.
1. Keep the package private if publication policy requires it. Only for a public package, use **Danger Zone > Change visibility**, confirm the package name, and make it public.

**Making a package public cannot be undone.** Public GHCR packages can be pulled anonymously. Verify repository association and tags afterward.
