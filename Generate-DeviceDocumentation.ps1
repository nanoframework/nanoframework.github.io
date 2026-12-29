param (
    [string]$DocumentationPath = (Join-Path $PSScriptRoot 'devicesdetails'),
    [string]$SourcePath = (Join-Path $PSScriptRoot 'nanoFramework.IoT.Device\devices')
)

$ErrorActionPreference = 'Stop'

$indexPath = Join-Path $DocumentationPath 'index.md'
$listMarker = '<!-- devices-list -->'
$overview = Get-Content -LiteralPath $indexPath -Raw -Encoding UTF8
if (-not $overview.Contains($listMarker)) {
    throw "Missing $listMarker in $indexPath."
}

$toc = @(
    '# This is an automatically generated file'
    ''
    'items:'
    '- name: Overview'
    '  href: index.md'
    '- name: List and category of devices'
    '  href: README.md'
)
$deviceList = @(
    '## Devices'
    ''
)
$systemToc = @()
$systemTocPosition = $null

$deviceFolders = @(Get-ChildItem -LiteralPath $DocumentationPath -Directory | Sort-Object Name)
if ($deviceFolders.Count -eq 0) {
    throw "No generated devices found in $DocumentationPath."
}

foreach ($folder in $deviceFolders) {
    $isSystem = $folder.Name -match '^System\.'
    if ($isSystem -and $null -eq $systemTocPosition) {
        $systemTocPosition = $toc.Count
    }

    $readmePath = Join-Path $folder.FullName 'README.md'
    if (-not (Test-Path -LiteralPath $readmePath -PathType Leaf)) {
        throw "Missing device README: $readmePath."
    }

    $nuspecs = @(Get-ChildItem -LiteralPath (Join-Path $SourcePath $folder.Name) -Filter *.nuspec -File)
    if ($nuspecs.Count -ne 1) {
        throw "Expected one NuGet specification for $($folder.Name), found $($nuspecs.Count)."
    }

    [xml]$nuspec = Get-Content -LiteralPath $nuspecs[0].FullName -Raw -Encoding UTF8
    $packageId = [string]$nuspec.package.metadata.id
    if ([string]::IsNullOrWhiteSpace($packageId) -or $packageId -notmatch '^[\w.-]+$') {
        throw "Invalid NuGet package ID in $($nuspecs[0].FullName)."
    }

    $pages = @(Get-Item -LiteralPath $readmePath)
    $pages += @(Get-ChildItem -LiteralPath $folder.FullName -Recurse -Filter *.md -File |
        Where-Object { $_.FullName -ne $readmePath } | Sort-Object FullName)

    foreach ($page in $pages) {
        $heading = Select-String -LiteralPath $page.FullName -Pattern '^#\s+(.+)' -Encoding UTF8 |
            Select-Object -First 1
        if ($null -eq $heading) {
            throw "Missing page title in $($page.FullName)."
        }

        $title = $heading.Matches[0].Groups[1].Value.Trim() -replace '[`*]', ''
        $relativePath = $page.FullName.Substring($folder.Parent.FullName.Length + 1).Replace('\', '/')
        $deviceName = $folder.Name
        if ($page.FullName -ne $readmePath) {
            $deviceName = $relativePath -replace '/README\.md$', '' -replace '\.md$', ''
        }

        $description = $title -replace ('^' + [regex]::Escape($deviceName) + '(?:\s*-\s*|\s+)'), ''
        $name = $deviceName
        if ($description -ne $deviceName) {
            $name = "$deviceName - $description"
        }

        if ($isSystem) {
            $systemToc += "  - name: '$($name.Replace("'", "''"))'"
            $systemToc += "    href: '$($relativePath.Replace("'", "''"))'"
        }
        else {
            $toc += "- name: '$($name.Replace("'", "''"))'"
            $toc += "  href: '$($relativePath.Replace("'", "''"))'"
        }

        if ($page.FullName -eq $readmePath) {
            $label = $name.Replace('[', '\[').Replace(']', '\]')
            $badge = "[![NuGet](https://img.shields.io/nuget/v/$packageId.svg?label=NuGet&style=flat&logo=nuget)](https://www.nuget.org/packages/$packageId/)"
            $deviceList += "* $badge [$label]($relativePath)"
        }
    }
}

if ($systemToc.Count -gt 0) {
    $toc = @($toc | Select-Object -First $systemTocPosition) +
        @('- name: System', '  items:') + $systemToc +
        @($toc | Select-Object -Skip $systemTocPosition)
}

$categoryPath = Join-Path $DocumentationPath 'README.md'
$categories = Get-Content -LiteralPath $categoryPath -Raw -Encoding UTF8
# Match link destinations, not parenthesized text such as "(I2C)" in device descriptions.
$categories = $categories -replace '\]\(([a-zA-Z\d.]+)\)', ']($1/README.md)'

$overview = $overview.Substring(0, $overview.IndexOf($listMarker)).TrimEnd()
Set-Content -LiteralPath $indexPath -Value ($overview + "`n`n$listMarker`n`n" + ($deviceList -join "`n")) -Encoding UTF8
Set-Content -LiteralPath (Join-Path $DocumentationPath 'toc.yml') -Value $toc -Encoding UTF8
Set-Content -LiteralPath $categoryPath -Value $categories.TrimEnd() -Encoding UTF8
