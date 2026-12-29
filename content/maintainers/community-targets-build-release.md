# Community targets build and publishing

## About this document

This document describes the recipe to setup the build and publish of new Community targets.

## Introduction

The build of each of the Community targets is a job in Azure Pipelines yaml.

For each board-job template, check `[x] <targetBoard>` for each desired target in the PR description, or `[x] BUILD ALL` for all targets. This selection mechanism applies to the community-target build templates, not only STM32. Unchecked boxes do not trigger the corresponding build.

## Setup the build for a new target

Update the [azure-pipelines.yml](https://github.com/nanoframework/nf-Community-Targets/blob/main/azure-pipelines.yml) in the Community repository as follows:

1. Add an invocation of the appropriate shared board-job template, using a similar target as a starting point.

1. Set the exact `targetBoard`, target series and required options for the board. The [STM32 job template](https://github.com/nanoframework/nf-Community-Targets/blob/main/azure-pipelines-templates/build-stm32-job.yml) derives the job name and conditions from these parameters.

1. Update the PR template by adding the new target name in the checklist.

## Setup the image publishing

Community target images are distributed through our Cloudsmith [repository](https://cloudsmith.io/~net-nanoframework/repos/nanoframework-images-community-targets/packages/).

1. The 1st build that generates the package has to happen so that it's actually created in the repository.

1. Add a link or latest-version badge for the package to the target list. Check the current Cloudsmith UI for the badge URL; its navigation can change.

## PRs and manual builds

Put the checked target tokens in the PR description. The current pipeline's IndividualCI handling reads the associated PR body; a merge-message token is not the documented selection mechanism. Scheduled builds can also trigger builds when relevant repositories have changed.

It's possible to manually start a build and specify that it should build all targets, for example after changes in the nf-interpreter repo.

To do this, go to the Builds page in the project Azure Pipelines and hit the 'Queue' button. When the pop-up shows, change the BUILD_ALL variable to 'true'. Like this:

![build community targets](../../images/docs-trigger-build-all-community-targets.png)
