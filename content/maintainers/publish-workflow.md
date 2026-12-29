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

For repositories using the shared [release-preparation template](https://github.com/nanoframework/nf-tools/blob/main/azure-pipelines-templates/prepare-release.yml), the pipeline checks out `develop`, runs `nbgv prepare-release`, and opens a release-candidate PR to `main`. The pipeline also updates the repository version configuration and creates or updates the release branch according to the template. Review the resulting version changes and generated release notes before approval.

1. Update the vNext milestone in the Home repository to the version number of this release.
1. In the release-candidate PR, review every package/version change and verify the draft or generated release notes. The PR's label and milestone mapping determine the release-note categories.
1. Merge the approved release PR using the repository merge policy. The shared workflow expects a merge commit for this PR, not a squash merge.
1. The merge of the release PR triggers the base-branch build. Review that build and the generated draft GitHub release. A draft is not public until a maintainer publishes it.
1. Publishing the GitHub release stamps the repository with the release tag. Depending on the repository pipeline, that event or the resulting tag build can start the publication pipeline. Publishing a GitHub release or creating a tag is therefore not a substitute for checking the pipeline outcome.
1. The shared publish template pushes packages on its configured base branch (`main` by default), subject to conditions. PR builds and version-tag builds are excluded from those package pushes. Verify the pipeline output and package feed before announcing the release.
1. After publication, the source/versioning configuration is bumped for the next development version, including the preview tag when the repository uses one. Inspect the branch and PR produced by NBGV rather than applying a universal manual bump.
1. Merge the resulting development/version-bump PR according to repository policy, then create a new vNext milestone in the Home repository.

Publishing behavior varies by repository. Always inspect `azure-pipelines.yml`, `version.json`, and the shared template parameters for the repository being released.
