# Container maintenance

## Adjusting the Dockerfile images

In `nf-interpreter`, image source Dockerfiles are per platform, for example `.devcontainer/All/Dockerfile.All.SRC` and `.devcontainer/TI/Dockerfile.TI.SRC`. Consumer Dockerfiles live alongside them.

1. Update the relevant source Dockerfiles and check all affected images when changing a shared dependency or SDK version.
2. Select a new version for each changed image and update its consumer Dockerfile: All uses `ghcr.io/nanoframework/dev-container-all:<tag>` and TI uses `ghcr.io/nanoframework/dev-container-ti:<tag>`.
3. Check the matching [All](https://github.com/nanoframework/nf-interpreter/blob/main/.github/workflows/devcontainer-all.yaml) and [TI](https://github.com/nanoframework/nf-interpreter/blob/main/.github/workflows/devcontainer-ti.yaml) workflows. They read the version from the consumer Dockerfile and publish the source image under the repository owner's GHCR namespace; do not edit a hard-coded workflow version.
4. Confirm the workflow trigger includes your change or run the approved manual workflow, verify the published tag, and rebuild the affected dev container.

## Publishing a new package

A newly published package may be private. For a container package that is intended for public use, follow these steps after its first successful publication:

1. Open the [organization's packages](https://github.com/orgs/nanoframework/packages) and select the new package.
1. On the package page, open **Package settings**.
1. If the package is built from `nf-interpreter`, connect it to that repository using **Connect repository**. This associates the package with its source; it does not make the package public.
1. Under **Manage access** or **Inherited access**, decide whether to enable **Inherit access from repository**. Inheritance affects package permissions, not visibility. If you connect a package after publishing, it does not inherit repository permissions unless you explicitly enable this option. Changing inheritance can overwrite existing package permissions, so check the current access settings first.
1. Only if the project's publication policy calls for a public package, scroll to **Danger Zone**, select **Change visibility**, choose **Public**, and confirm by entering the package name. **Making a package public cannot be undone**; confirm the package and policy before proceeding. Public GitHub Container Registry packages can be pulled anonymously.
1. Return to the package page and verify its visibility, repository association and published tags. If it should be public, test that the intended image tag can be pulled without authentication.

Follow [GitHub's package access and visibility instructions](https://docs.github.com/en/packages/learn-github-packages/configuring-a-packages-access-control-and-visibility) and the project's publication policy. If the package should remain private or organization-only, do not change its visibility to public.
