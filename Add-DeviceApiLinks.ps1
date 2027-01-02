param (
    [string]$ApiPath = (Join-Path $PSScriptRoot 'devices'),
    [string]$DocumentationPath = (Join-Path $PSScriptRoot 'devicesdetails'),
    [string]$SourcePath = (Join-Path $PSScriptRoot 'nanoFramework.IoT.Device\devices'),
    [string]$OverwritePath = (Join-Path $PSScriptRoot 'apidoc\devices')
)

# Must run after 'docfx metadata' (creates the API pages) and before 'docfx build'.
$ErrorActionPreference = 'Stop'

$apiMarker = '<!-- api-reference -->'

# An assembly belongs to the binding folder containing its project.
$bindingsByAssembly = @{}
foreach ($folder in Get-ChildItem -LiteralPath $SourcePath -Directory) {
    if (-not (Test-Path -LiteralPath (Join-Path $DocumentationPath "$($folder.Name)\README.md"))) {
        continue
    }

    $projects = Get-ChildItem -LiteralPath $folder.FullName -Recurse -Filter *.nfproj -File |
        Where-Object { $_.FullName.Substring($folder.FullName.Length) -notmatch '[\\/](samples?|tests?)[\\/]|[\\/.]tests?\.nfproj$' }

    foreach ($project in $projects) {
        [xml]$xml = Get-Content -LiteralPath $project.FullName -Raw -Encoding UTF8
        $assembly = @($xml.Project.PropertyGroup.AssemblyName | Where-Object { $_ })[0]
        if ($assembly) {
            $bindingsByAssembly[$assembly] = @(@($bindingsByAssembly[$assembly]) + $folder.Name | Where-Object { $_ } | Sort-Object -Unique)
        }
    }
}

# Only the first item of each file describes the page; the following ones are its members.
$pages = foreach ($file in Get-ChildItem -LiteralPath $ApiPath -Filter *.yml -File | Sort-Object Name) {
    $page = @{ File = $file.BaseName; Uid = $null; Type = $null; Namespace = $null; Bindings = @() }
    $inAssemblies = $false
    foreach ($line in [System.IO.File]::ReadAllLines($file.FullName)) {
        if ($line -match '^- uid: (.+)$') {
            if ($page.Uid) { break }
            $page.Uid = $Matches[1].Trim("'", '"')
        }
        elseif ($line -match '^references:') { break }
        elseif ($inAssemblies -and $line -match '^  - (.+)$') {
            $page.Bindings += @($bindingsByAssembly[$Matches[1].Trim("'", '"')] | Where-Object { $_ })
        }
        else {
            $inAssemblies = $line -eq '  assemblies:'
            if ($line -match '^  type: (.+)$') { $page.Type = $Matches[1] }
            elseif ($line -match '^  namespace: (.+)$') { $page.Namespace = $Matches[1].Trim("'", '"') }
        }
    }

    if ($page.Uid) { $page }
}

# A namespace can be shared by several bindings.
$namespaces = @($pages | Where-Object { $_.Type -eq 'Namespace' })
foreach ($namespace in $namespaces) {
    $namespace.Bindings += @($pages | Where-Object { $_.Namespace -ceq $namespace.Uid } | ForEach-Object { $_.Bindings })
}

New-Item -ItemType Directory -Path $OverwritePath -Force | Out-Null
Remove-Item -Path (Join-Path $OverwritePath '*.md')

$namespacesByBinding = @{}
$linked = 0
foreach ($page in $pages) {
    $bindings = @($page.Bindings | Sort-Object -Unique)
    if ($bindings.Count -eq 0) {
        continue
    }

    # A body without '*content' is rendered as additional text, keeping the XML documentation.
    $content = @('---', "uid: '$($page.Uid.Replace("'", "''"))'", '---', '')
    foreach ($binding in $bindings) {
        $content += "[$binding device documentation and usage](~/devicesdetails/$binding/README.md)"
        $content += ''
        if ($page.Type -eq 'Namespace') {
            $namespacesByBinding[$binding] = @($namespacesByBinding[$binding]) + $page.Uid
        }
    }

    Set-Content -LiteralPath (Join-Path $OverwritePath "$($page.File).md") -Value $content -Encoding UTF8
    $linked++
}

if ($linked -eq 0) {
    throw "No API page in $ApiPath matches a device binding."
}

foreach ($binding in $namespacesByBinding.Keys) {
    $readmePath = Join-Path $DocumentationPath "$binding\README.md"
    $readme = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8
    $markerPosition = $readme.IndexOf($apiMarker)
    if ($markerPosition -ge 0) {
        $readme = $readme.Substring(0, $markerPosition)
    }

    $links = @($namespacesByBinding[$binding] | Where-Object { $_ } | Sort-Object -Unique |
        ForEach-Object { "- [$_ namespace](xref:$_)" })
    Set-Content -LiteralPath $readmePath -Encoding UTF8 -Value (
        $readme.TrimEnd() + "`n`n$apiMarker`n`n## API reference`n`n" + ($links -join "`n"))
}

Write-Host "Linked $linked API pages with $($namespacesByBinding.Count) device pages."
