# Procedure for creating a new repository

## About this document

This document describes the recipe to create a new GitHub repository. It's meant for class libraries.

## Introduction

The strict following of this procedure is required in order to maintain consistency and coherence throughout the repositories, along with taking advantage of the build tools, testing and publishing automation.
If in doubt please ask one of the senior team members.

## Creating the repository in GitHub

1. This is basically clicking the create new repository button in GitHub.
    Note: The class libraries repositories are usually named with the prefix "*nanoFramework*.*namespace*" most of the remaining repositories are "**nf**-*some-relevant-name-here*".
2. As we are following the [GitFlow branching model](https://nvie.com/posts/a-successful-git-branching-model/) two branches must be created: `main` and `develop`.
3. Make sure to create an empty readme.md to make it easier to fork and clone the new repo.

## Adjust the repository settings (part 1)

1. Go to the repository **Settings** and move into **Options**.
1. In the**Features** section disable Wikis, Issues and Projects.
1. Configure merge methods to match the repository's automation. Ordinary updates can use squash merging, but the release-candidate bot uses a merge commit; do not disable merge commits if that workflow is enabled. Check branch protection and the [bot implementation](https://github.com/nanoframework/nf-tools/blob/main/github-nfbot/GitHub-nfbot/GitHub_nfbot.cs).
1. Another tweak there: at allow squash merging, set the default message to `Pull request title`.
1. Move into **Branches** and set `main` as the default branch.

## Setup Sonarcloud project

For class libraries projects a Sonarcloud project has to be setup in order to run and process the project analysis.

1. Sign-in to Sonarcloud and create a new project.
1. On the repository list choose the corresponding name.
1. Choose "previous code" as the metrics analysis for new code.
1. OK to leave the rest with their defaults.

## Setup Azure DevOps

### Build Pipeline

1. Open a new browser window on which you are signed in to GitHub as `nfbot`.
1. On the repo Settings, navigate to "GitHub Apps".
1. Click "Configure" button for Azure Pipelines.
1. The next step will take you to the [Azure DevOps](https://dev.azure.com/nanoframework) website.
1. Click on "Create New Project".
1. Name the project following the GitHub repo name. Select **Public** for visibility option.
1. After the project is created a list with GitHub repositories shows. Select the repository that has been just created.
1. The next step asks for the Pipeline configuration. Choose "Starter Pipeline" to get the build running and allow configuring the pipeline. The next steps will show the minimal yaml.
1. Click on "Variables" and add the following ones.
1. Add `DiscordWebhook` with a value taken from the Azure webhook of the "build-monitor" channel in our Discord server. **Make sure** that the variable is set to `secret` by clicking on the appropriate option.
1. Add another variable `GitHubToken` with a value taken from the nfbot personal tokens in GitHub. **Make sure** that the variable is set to `secret` by clicking on the padlock icon.
1. Add another variable `NbgvParameters`, leave it empty and check "Let users override this value when running this pipeline".
1. Add another variable `StartReleaseCandidate`, set the content to `false` and check "Let users override this value when running this pipeline".
1. Add another variable `UPDATE_DEPENDENTS`, set the content to `false` and check "Let users override this value when running this pipeline".
1. Click the "Save" button on the Variables pop-up (it will take you back to the pipeline yaml).
1. Cline the "Save" button at the top right and go through the commit message.
1. Navigate back to the Pipeline, select it and click "Edit" (at the top right). Then click on the 3 vertical dots (again at the top right) and then "Triggers".
1. Make sure that the option to override YAML is **not** checked for "Continuous integration". Uncheck the same option for "Pull request validation".
1. For pull requests from forks, leave **Make secrets available to builds of forks** and **Make fork builds have the same permissions as regular builds** disabled. Enable fork validation only where needed; run it without secrets or privileged service connections, preferably on Microsoft-hosted agents. Consider requiring a maintainer comment before running fork builds. See [Microsoft's fork-build security guidance](https://learn.microsoft.com/en-us/azure/devops/pipelines/security/overview?view=azure-devops#restrict-project-repository-and-service-connection-access).
1. Keep signing, publishing and other credentialed operations in trusted pipelines or stages for protected, reviewed branches. Restrict variable groups, secure files and service connections with pipeline permissions and resource checks; do not rely solely on conditions in PR-editable YAML. Verify that fork validation works without these resources before requiring its status check.
1. Uncheck "Shallow fetch" in the YAML tab.
1. Click "Save" in the toolbar (NOT "Save & Queue").
1. Go to the `General Project` project and navigate to Project Settings - Service Connections.
1. Grant the new project access only to the shared service connections it needs. In each required connection's **Security** settings, add the project under **Project permissions**, and restrict pipeline access and resource checks so untrusted fork validation cannot use privileged connections.
1. Navigate to the `Library` section (under `Pipelines`) and click on the plus sign to add a new `Variable group` named `sign-client-credentials`.
1. Add the following variables, all set to secret, with the values coming from the .NET Foundation signing service. Variables are `SignClientId`, `SignClientSecret`, `SignKeyVaultCertificate`, `SignKeyVaultUrl` and `SignTenantId`. Restrict this group to trusted signing pipelines or stages; do not expose it to fork validation.
1. Go back to the pipelines view and with the current pipeline selected, click on the ellipsis icon and then on "Status badge". Copy the markdown code that shows on the pop-up. This will be required to add the correct build badges in the repo readme in a moment.

### Bootstrap pipeline

Some class libraries need tests that run on physical nanoFramework devices. Their bootstrap pipeline triggers a separate Azure DevOps build-and-test pipeline that uses the configured hardware test pool; it is not a replacement for the regular build and package pipeline. Confirm with the maintainers whether the new library needs hardware testing and a bootstrap pipeline. If it does, use the approved `azure-bootstrap.yml` and configure it for the correct Azure DevOps project, pipeline and test pool.

1. Go to the project pipelines page and click "New Pipeline".
1. Choose GitHub, select the repository, then select "Existing Azure Pipelines YAML file" and choose `azure-bootstrap.yml`.
1. Click "Variables" and add `AZURE_DEVOPS_PAT` with the approved credential required to queue and check the hardware-test pipeline. Use only the permissions required by that pipeline, and set the variable to `secret`.
1. Do not make this secret available to builds from forks or other untrusted pull requests. Confirm the pipeline's trigger and fork-build settings with the maintainers; run untrusted validation without the credential and without access to hardware resources.
1. Click the "Save" button on the Variables pop-up (it will take you back to the pipeline yaml).
1. Click the "Save" button at the top right and go through the commit message.
1. Navigate back to the Pipeline, select it and click "Edit" (at the top right). Then click on the 3 vertical dots (again at the top right) and then "Triggers".
1. Rename the pipeline to match the project name and identify it as a hardware-test bootstrap (for example, "nanoFramework.Json hardware test bootstrap").
1. Click "Save" in the toolbar (NOT "Save & Queue").

## Prepare the initial commit

1. Fork the repo into your preferred GutHub account and clone it locally.
1. The best option is to copy/paste from an existing repo, so you're more efficient doing just that. Mind the name changes tough! Grab the following files:
    - .gitignore **(no changes required)**
    - azure-pipelines.yml
    - azure-bootstrap.yml **if a hardware-test bootstrap pipeline is required**
    - LICENSE.md **(no changes required)**
    - README.md
    - version.json
    - NuGet.Config
    - assets\readme.txt
    - assets\nf-logo.png
1. Adapt [CoreLibrary's current pipeline](https://github.com/nanoframework/CoreLibrary/blob/main/azure-pipelines.yml) or a comparable library's pipeline, including its shared build, package and publish template parameters, solution, package, SonarCloud and dependent-repository settings. Do not assume older flat variables or `sourceFileName` are required by every template version. Review credentials and trusted-stage restrictions before enabling publishing.
1. Open "version.json" and set the **version** to the appropriate one. Make sure to follow our version number guidelines. In doubt please ask one of the senior team members.
1. Open "README.md"
    1. Rename the class library name occurrences with the new name.
    2. Rename the package name for the NuGet badges.
    3. Replace the build status badges with the ones that you've copied from Azure DevOps. They'll be the same until there is a second pipeline for the master branch.
1. Create a folder at the root level with the name of the new class library.
1. Add to the VS Solution the class library project. Again it's better to follow an existing one and ask in doubt.
    1. Make sure you are following the naming pattern.
    1. Make sure you copy the `key.snk` from the initial repo (or from the CorLib repo). **DO NOT** create a new one.
1. Rename, edit and adjust as required the "nuspec" files to create the NuGet packages.
1. Edit the "readme.txt" inside the `assets` folder and rename the repository name.
1. Still on"azure-pipelines.yml" **and only** if there are class libraries that depend on this one.
    1. Adjust the `repositoriesToUpdate` list with the repo names of the class libraries that depend on this new one.
1. Create the .github folder with the workflows directory and the github actions yaml files inside.
1. Open the yaml files of the github actions and adjust the solution name.

## Adjust the repository settings (part 2)

1. Go to the repository settings in GitHub and move into **Branches**.
1. Go to the rule for "develop" branch and change the following:
      - Enable "Require pull request reviews before merging"
      - Enable "Require status checks to pass before merging" with the options:
        - "Require branches to be up to date before merging"
        - "Status checks: nanoframework.**azure-devops-project-name**"
        - "Status checks: license/cla" (for main branch)

## Update the dependency upwards

As a minimum, the new class library depends on mscorlib. If that's the only dependency, edit the [`azure-pipelines.yml`](https://github.com/nanoframework/CoreLibrary/blob/main/azure-pipelines.yml) file there and add this new repo to the `repositoriesToUpdate` list.
Now, if it depends on others, you have to figure out which one of those is **at the end** of the dependency chain and add this new repo to **that** `azure-pipelines.yml` file. For example, `System.Device.Gpio` depends on `CoreLibrary` and `Runtime.Events` (which, in turn, depends on `CoreLibrary`). Updating it's dependencies has to the triggered at `Runtime.Events` not on `CoreLibrary` because of the chained dependency.

## Add the class library to the documentation project

If this class library has documentation that has to be published as part of nanoFramework documentation (which is most likely) it needs to be referenced in the documentation project.

1. Edit the documentation repo [`azure-pipelines.yml`](https://github.com/nanoframework/nanoframework.github.io/blob/pages-source/azure-pipelines.yml) and add entries for this new repo at steps: `clone`, `restore` and `build`. Just follow one of the others already there.
1. Edit the class library documentation [document](../architecture/class-libraries.md) and add an entry for the new class library in the appropriate table, following the pattern and format being used there.
