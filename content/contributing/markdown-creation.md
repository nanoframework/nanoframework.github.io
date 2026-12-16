# Rules for creating Markdown in the repository

This document explains a couple of rules to create a proper Markdown file in the documentation repository.

Markdown is a lightweight markup language that you can use to add formatting elements to plaintext text documents. Created by John Gruber in 2004, Markdown is now one of the world's most popular markup languages.

Markdown files are text based. If you want to learn about possibilities (headers, lists, tables, code and such) this cheat sheet is always helpful: [Markdown Cheatsheet · adam-p/markdown-here Wiki · GitHub](https://github.com/adam-p/markdown-here/wiki/Markdown-Cheatsheet). There are a number of them.

Using Markdown is different than using a WYSIWYG editor. In an application like Microsoft Word, you click buttons to format words and phrases, and the changes are visible immediately. Markdown isn't like that. When you create a Markdown-formatted file, you add Markdown syntax to the text to indicate which words and phrases should look different. That said, as explained in the [section below](#preview-in-vs-code), you can have a nice preview when you open the repository with VS Code.

You can find more information, a full documentation on the [Markdown Guide](https://www.markdownguide.org/).

## Images and attachments

Store authored article images in `/images` and its subdirectories.

[DocFX](https://dotnet.github.io/docfx/) copies resources configured in [`docfx.json`](https://github.com/nanoframework/nanoframework.github.io/blob/pages-source/docfx.json), including `/images`, favicons and generated device/sample image directories. Do not edit generated assets as if they were authored article images.

## Naming conventions

Please to follow those simple rules:

- Try to only use lowercase in your file names
- Don't use spaces, use `-` or `_`
- Use only ASCII 7 characters from the alphabet and numerical

## Links

It's ok to use external links.

For internal links on documentation, please use relative link to the file. For example if you are in `/content/esp32` and want to reference the document `build-esp32.md` which is located in `/content/building`, the link will be `../building/build-esp32.md`.

## Practical Tips & Tricks

### Preview in VS Code

When editing markdown in [VS Code](https://code.visualstudio.com), there is a preview button on the top right that will open a live preview window on the left. So you can type and see the result at the same time. This is usually a great way to avoid basic mistakes, making sure your images are showing up properly for example.

![VS Code Preview](../../images/VSCodeMdPreview.gif)

### Typora as an alternative tool

[Typora](https://typora.io/) is a desktop Markdown editor. Check the privacy and confidentiality implications of any synchronization, image-upload or other online features you enable.

### Run markdownlint before pushing

To make sure before you push, run the markdownlint tool on your md-file and solve all messages. This tool will be run in the pipeline to validate your Markdown files. Check more details [below](#markdownlint).

If you're using VS Code you can install an extension with a markdown linter such as [markdownlint](https://marketplace.visualstudio.com/items?itemName=DavidAnson.vscode-markdownlint). With it, you'll immediately get visual feedback on any formatting issues.

> **Important**: There won't be any merge possible if the Markdown file is **not** properly formed. So it is very important to run the linter before you do a PR and fix all the issues.

### Use a spell checker

You have plenty of Spell checker extensions, they will reduce the numbers of mistakes. We can recommend you in VS Code, `Spell Right` or `Code Spell Checker` extensions.

### Patterns for enumerations

It can be a bit frustrating when working on markdown and when you try to work with enumerations. One of the key point to keep in mind is that enumerations in markdown and in generals are made to be grouped. Once you need a lot of text or code blocks in between, enumerations are not really the best. So here are couple of patterns.

```markdown
# This is the one and only main title

## You can have as many title 2 as you want

1. My enumeration starts with 1
  - I have sub bullets which can be enums as well
  - And another one
1. This one will have number 2
1. And you can guess, this one is 3

The paragraph separates this list from the next one.

1. A separate list starts at 1
1. And continues at 2

```

If you are trying to get a large block of text with paragraphs and block of code, use the `Step #` pattern like this:

```markdown

- Step 1: do something

Here you may have a lot of blabla, some text code block, images, etc.

- Step 2: do the next step

Same here, a lot of things here.

- Step 3: you can continue this pattern

```

### Adding an Emoji into markdown file

It can be a great way to bring essential content to the point if you add some Emojis into markdown content. To add them use the next shortcuts depends on your operational system:

- on Mac: CTRL + CMD + Space
- on Windows: Win + ; (semi-colon) or Win + . (period)

![Emoji](../../images/markdown-icons.png)

## Moving files

In general, try **not** to move the files. There are a lot of links in files pointing to each others.

In case you want to change files, here is a process to catch broken link:

- The [DocLinkChecker pipeline step](https://github.com/nanoframework/nanoframework.github.io/blob/pages-source/azure-pipelines.yml) checks links and tables on PRs. Markdownlint runs separately.
- Open the DocFX task result and check the logs, it will contain broken links
- Correct the broken files
- Push back the changes
- If you still have some, they'll still show up!

## No need to add any TOC

The documentation is built automatically using DocFX. The [DocFxTocGenerator pipeline step](https://github.com/nanoframework/nanoframework.github.io/blob/pages-source/azure-pipelines.yml) generates the table of contents; follow existing `.order` navigation metadata instead of adding a generated TOC.

### Tables

Please make sure you respect as well the rules for tables. You need to have a `|` at the beginning and end of each column. The second line should contains at least 3 dashes, so `---` per column. You can have more and you can use the `:` pattern to align the column as you'd like. DocLinkChecker checks table formatting during a PR.

## Markdownlint

To help developers and anyone who needs to create Markdown, we suggest using [markdownlint](https://github.com/DavidAnson/markdownlint), a linter for Markdown documents. [markdownlint-cli](https://github.com/igorshubovych/markdownlint-cli) is an easy-to-use command-line interface based on markdownlint.

### Rules

A comprehensive list of rules are available in the [Markdownlint rules documentation](https://github.com/DavidAnson/markdownlint/blob/main/doc/Rules.md). We will use a quite strict approach except for the line length rule MD013 which we won't apply and html tags.

Please avoid using html tags at all. As we do integrate few external images sources which are hard to align properly, we are not applying this rule. But we will be vigilant in PR to make sure there is none checked in which is not critical.

The authoritative configuration is [`.markdownlint.json`](https://github.com/nanoframework/nanoframework.github.io/blob/pages-source/.markdownlint.json) at the repository root.

Then simply run the following command from the root folder:

```bash
markdownlint -c .markdownlint.json path_to_your_file.md
```

Add `-f` if you want markdownlint to apply supported automatic fixes; review those changes before committing.

### Using VS Code extensions

There are couple of VS Code extensions to help you in this task as well. We can recommend [Prettier](https://marketplace.visualstudio.com/items?itemName=esbenp.prettier-vscode) which will catch some of them as well.

## Azure DevOps pipeline

Markdownlinter is also part of the Azure DevOps code quality pipeline which will automatically run upon PRs. If there is any issue, it will fail and gives you all the issues. You will have to fix them for a merge. See the tips and tricks as well!
