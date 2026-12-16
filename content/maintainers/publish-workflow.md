# Publish Workflow and Strategy

## About this document

This document describes the workflow and strategy adopted by .NET **nanoFramework** to handle the merging, branching and release publishing.

## Pull Requests

Target the branch prescribed by the repository's workflow. In the shared class-library workflow, release preparation starts from `develop` and opens a release-candidate PR to `main`; contributions need not all target `main`.

The [shared publish template](https://github.com/nanoframework/nf-tools/blob/main/azure-pipelines-templates/class-lib-publish.yml) excludes PR builds from NuGet and Azure Artifacts pushes. Reviewers can download the published pipeline artifacts from the PR's Azure Pipelines run, subject to the run and artifact permissions.

## Development

The [CoreLibrary pipeline](https://github.com/nanoframework/CoreLibrary/blob/main/azure-pipelines.yml) is a concrete example using shared NBGV build and publishing templates. Branches, generated versions and feed destinations depend on the repository's pipeline parameters and `version.json`.

## Versioning

Choose major, minor or patch according to the compatibility impact and the repository's release policy; see [semantic versioning](semantic-versioning.md). NBGV-generated package versions and the project-specific increment policy are separate from SemVer's compatibility rules.

At this stage the contributor proposing a new release must perform a few administrative tasks. It's the responsibility of the release approver to verify that these tasks have been performed correctly.

Details on the release preparation can be read from the [Nerdbank GitVersioning documentation on preparing a release](https://github.com/AArnott/Nerdbank.GitVersioning/blob/master/doc/nbgv-cli.md#preparing-a-release).

If the process for merging individual pull requests was followed perfectly there is not much else to do except verify that all pull requests have assigned a milestone and an appropriate label.
The label classifies the type of change and it's mandatory because the release notes are automatically generated from this information.
For the purposes of the automated release notes generation, only the pull requests have to follow this strict label mapping, not the issues. This is because the issue management is centralized in the Home repo (not per repository).
The pull requests that address an issue already link to that issue thus making easy to trace the changes and the reasoning about those, ultimately self-documenting the changes.

If there are any problems with the generated release notes document, resolve those in GitHub by assigning the appropriate labels to the pull requests and then re-run the build for the merge commit in Azure DevOps.

## Production

For repositories using the shared [release-preparation template](https://github.com/nanoframework/nf-tools/blob/main/azure-pipelines-templates/prepare-release.yml), the release workflow checks out `develop`, invokes `nbgv prepare-release`, and opens a release-candidate PR to `main`. Review the repository's actual configuration and resulting version changes before proceeding.

In the Home repository, edit the vNext milestone and change it to the version number of this release.

The release-candidate bot uses a merge commit for an approved release PR. Confirm that repository settings permit that method, review the release notes and monitor the resulting base-branch build.

The shared publish template pushes packages on its configured base branch (`main` by default), subject to its conditions; it excludes PR and version-tag builds from those pushes. Publishing a GitHub release or tag is not, by itself, the package-publication trigger in this template. Verify the pipeline outcome and feed before announcing a release. NBGV preparation already performs version changes; inspect the resulting branches rather than applying a universal manual version bump.

To complete this step create a new vNext milestone in the Home repo.
