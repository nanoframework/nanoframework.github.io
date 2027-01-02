param (
    [string]$ApiPath = (Join-Path $PSScriptRoot 'api'),
    [string[]]$SourcePath = @((Join-Path $PSScriptRoot 'libs'), (Join-Path $PSScriptRoot 'nanoFramework.IoT.Device')),
    [string]$OverwritePath = (Join-Path $PSScriptRoot 'apidoc\api')
)

# Must run after 'docfx metadata' (creates the API pages) and before 'docfx build'.
$ErrorActionPreference = 'Stop'

$repositoriesByFolder = @{}
$typesByFile = @{}
$filesByFolder = @{}
$excludedFolders = '[\\/](samples?|tests?|unittests|poc|bin|obj|packages)[\\/]'

# The repository is the closest cloned one containing the folder, never above the source root.
function Get-Repository([string]$folder, [string]$root) {
    while ($folder -and $folder.Length -ge $root.Length) {
        if (Test-Path -LiteralPath (Join-Path $folder '.git')) {
            if (-not $repositoriesByFolder.ContainsKey($folder)) {
                $url = git -C $folder config --get remote.origin.url
                $repositoriesByFolder[$folder] = @{
                    Root   = $folder
                    Url    = "$url" -replace '\.git$|/$'
                    Commit = git -C $folder rev-parse HEAD
                }
            }
            return $repositoriesByFolder[$folder]
        }
        $folder = Split-Path $folder -Parent
    }
}

# Comments, strings and preprocessor lines are matched first so that their content is ignored.
$csharp = [regex]::new(@'
(?<skip>//[^\n]*|/\*[\s\S]*?\*/|(?:\$@|@\$|@)"(?:[^"]|"")*"|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])+'|^[ \t]*\#[^\n]*)
|\bnamespace\s+(?<namespace>[\w.]+)
|\bdelegate\s+[\w.<>\[\],?\s]+?\s+(?<delegate>\w+)\s*(?<generics><[^<>()]*>)?\s*\(
|\b(?:class|struct|interface|enum)\s+(?!where\b)(?<type>\w+)\s*(?<generics><[^<>]*>)?
|(?<open>\{)|(?<close>\})|(?<end>;)
'@, 'Multiline, IgnorePatternWhitespace, Compiled')

# Returns the declared types, named like DocFx UIDs: Namespace.Outer`1.Inner
function Get-DeclaredType([string]$path) {
    # Some sources have zero-width spaces inside names.
    $code = [System.IO.File]::ReadAllText($path).Replace([string][char]0x200B, '')
    $scopes = [System.Collections.Generic.List[string]]::new()
    # There are several namespaces when '#if' selects one of them.
    $namespaces = [System.Collections.Generic.List[string]]::new()
    $inNamespaceDeclaration = $false
    $pending = ''
    # For each open '#if', tells if the current code is in one of its alternative branches.
    $alternatives = [System.Collections.Generic.List[bool]]::new()

    foreach ($match in $csharp.Matches($code)) {
        $groups = $match.Groups
        if ($groups['skip'].Success) {
            if ($match.Value -match '^\s*#\s*(if|elif|else|endif)\b') {
                if ($Matches[1] -eq 'if') { $alternatives.Add($false) }
                elseif ($alternatives.Count) {
                    if ($Matches[1] -eq 'endif') { $alternatives.RemoveAt($alternatives.Count - 1) }
                    else { $alternatives[$alternatives.Count - 1] = $true }
                }
            }
            continue
        }
        # Branches can repeat braces, so only the ones of the first branch are counted.
        if (($groups['open'].Success -or $groups['close'].Success) -and $alternatives.Contains($true)) { continue }

        if ($groups['namespace'].Success) {
            if (-not $inNamespaceDeclaration) { $namespaces.Clear() }
            $namespaces.Add($groups['namespace'].Value)
            $inNamespaceDeclaration = $true
        }
        elseif ($groups['type'].Success -or $groups['delegate'].Success) {
            $name = $groups['type'].Value + $groups['delegate'].Value
            if ($groups['generics'].Success) {
                $name += '`' + $groups['generics'].Value.Split(',').Count
            }
            $nested = (@($scopes) + $name | Where-Object { $_ }) -join '.'
            if ($namespaces.Count) { $namespaces | ForEach-Object { "$_.$nested" } }
            else { $nested }
            if ($groups['type'].Success) { $pending = $name }
        }
        elseif ($groups['open'].Success) {
            $scopes.Add($pending)
            $pending = ''
            $inNamespaceDeclaration = $false
        }
        elseif ($groups['close'].Success) {
            if ($scopes.Count) { $scopes.RemoveAt($scopes.Count - 1) }
        }
        else {
            $pending = ''
            $inNamespaceDeclaration = $false
        }
    }
}

function Find-TypeFile([string]$uid, [string]$folder) {
    if (-not $filesByFolder.ContainsKey($folder)) {
        $filesByFolder[$folder] = @(Get-ChildItem -LiteralPath $folder -Filter *.cs -Recurse -File |
            Where-Object { $_.FullName.Substring($folder.Length) -notmatch $excludedFolders } |
            Sort-Object FullName | ForEach-Object FullName)
    }

    foreach ($file in $filesByFolder[$folder]) {
        if (-not $typesByFile.ContainsKey($file)) {
            $types = [System.Collections.Generic.HashSet[string]]::new()
            Get-DeclaredType $file | ForEach-Object { [void]$types.Add($_) }
            $typesByFile[$file] = $types
        }
        if ($typesByFile[$file].Contains($uid)) { $file }
    }
}

$repositoriesByAssembly = @{}
foreach ($source in $SourcePath) {
    $source = (Resolve-Path -LiteralPath $source).ProviderPath

    $projects = Get-ChildItem -LiteralPath $source -Recurse -File |
        Where-Object { $_.Extension -in '.nfproj', '.csproj' } |
        Where-Object { $_.FullName.Substring($source.Length) -notmatch '[\\/](samples?|tests?|unittests|poc)[\\/]' }

    foreach ($project in $projects) {
        $repository = Get-Repository $project.DirectoryName $source
        if (-not $repository.Url) {
            continue
        }

        [xml]$xml = Get-Content -LiteralPath $project.FullName -Raw -Encoding UTF8
        $assembly = @($xml.Project.PropertyGroup.AssemblyName | Where-Object { $_ })[0]
        if (-not $assembly) {
            $assembly = $project.BaseName
        }
        $repositoriesByAssembly[$assembly] = @($repositoriesByAssembly[$assembly] | Where-Object { $_ }) +
            @{ Repository = $repository; Project = $project.DirectoryName }
    }
}

# Only the first item of each file describes the page; the following ones are its members.
$pages = foreach ($file in Get-ChildItem -LiteralPath $ApiPath -Filter *.yml -File | Sort-Object Name) {
    $page = @{ File = $file.BaseName; Uid = $null; Type = $null; Namespace = $null; Assemblies = @() }
    $inAssemblies = $false
    foreach ($line in [System.IO.File]::ReadAllLines($file.FullName)) {
        if ($line -match '^- uid: (.+)$') {
            if ($page.Uid) { break }
            $page.Uid = $Matches[1].Trim("'", '"')
        }
        elseif ($line -match '^references:') { break }
        elseif ($inAssemblies -and $line -match '^  - (.+)$') {
            $page.Assemblies += $Matches[1].Trim("'", '"')
        }
        else {
            $inAssemblies = $line -eq '  assemblies:'
            if ($line -match '^  type: (.+)$') { $page.Type = $Matches[1] }
            elseif ($line -match '^  namespace: (.+)$') { $page.Namespace = $Matches[1].Trim("'", '"') }
        }
    }

    if ($page.Uid) { $page }
}

# A namespace can be shared by several repositories, while its page only names one of the assemblies.
$namespaces = @($pages | Where-Object { $_.Type -eq 'Namespace' })
foreach ($namespace in $namespaces) {
    $assemblies = @($pages | Where-Object { $_.Namespace -ceq $namespace.Uid } | ForEach-Object { $_.Assemblies })
    if ($assemblies) {
        $namespace.Assemblies = $assemblies
    }
}

New-Item -ItemType Directory -Path $OverwritePath -Force | Out-Null
Remove-Item -Path (Join-Path $OverwritePath '*.md')

$linked = 0
$unknown = @{}
$withoutFile = @()
foreach ($page in $pages) {
    $projects = @(foreach ($assembly in $page.Assemblies) {
            if ($repositoriesByAssembly[$assembly]) { $repositoriesByAssembly[$assembly] }
            else { $unknown[$assembly] = $true }
        })
    if (-not $projects) {
        continue
    }

    $links = @()
    if ($page.Type -ne 'Namespace') {
        $uid = $page.Uid.Replace([string][char]0x200B, '')
        $links = @(foreach ($project in $projects) {
                $repository = $project.Repository
                $files = @(Find-TypeFile $uid $project.Project)
                # Shared projects keep the sources outside of the project folder.
                if (-not $files) { $files = @(Find-TypeFile $uid $repository.Root) }

                foreach ($file in $files) {
                    $path = $file.Substring($repository.Root.Length + 1).Replace('\', '/')
                    "[$(Split-Path $file -Leaf)]($($repository.Url)/blob/$($repository.Commit)/$([uri]::EscapeUriString($path)))"
                }
            }) | Sort-Object -Unique
    }

    if ($links) {
        $text = @("Source code: $($links -join ', ')")
    }
    else {
        if ($page.Type -ne 'Namespace') { $withoutFile += $page.Uid }
        $text = @($projects | ForEach-Object { $_.Repository.Url } | Sort-Object -Unique |
            ForEach-Object { "Source repository: [$($_ -replace '^.*/')]($_)" })
    }

    # A body without '*content' is rendered as additional text, keeping the XML documentation.
    $content = @('---', "uid: '$($page.Uid.Replace("'", "''"))'", '---', '')
    foreach ($line in $text) {
        $content += $line
        $content += ''
    }

    Set-Content -LiteralPath (Join-Path $OverwritePath "$($page.File).md") -Value $content -Encoding UTF8
    $linked++
}

if ($linked -eq 0) {
    throw "No API page in $ApiPath matches a cloned repository."
}

if ($unknown.Count -gt 0) {
    Write-Warning "No repository found for: $(($unknown.Keys | Sort-Object) -join ', ')"
}

if ($withoutFile) {
    Write-Host "No source file found, repository linked instead: $($withoutFile -join ', ')"
}

Write-Host "Linked $linked API pages to their sources."
