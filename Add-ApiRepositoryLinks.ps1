param (
    [string]$ApiPath = (Join-Path $PSScriptRoot 'api'),
    [string[]]$SourcePath = @((Join-Path $PSScriptRoot 'libs'), (Join-Path $PSScriptRoot 'nanoFramework.IoT.Device')),
    [string]$OverwritePath = (Join-Path $PSScriptRoot 'apidoc\api'),
    [switch]$PreserveExisting
)

# Must run after 'docfx metadata' (creates the API pages) and before 'docfx build'.
$ErrorActionPreference = 'Stop'

$repositoriesByFolder = @{}
$typesByFile = @{}
$filesByProject = @{}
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
    $scopes = [System.Collections.Generic.List[object]]::new()
    $fileNamespaces = @('')
    $pendingNamespaces = [System.Collections.Generic.List[string]]::new()
    $pending = ''
    $alternatives = [System.Collections.Generic.List[object]]::new()

    foreach ($match in $csharp.Matches($code)) {
        $groups = $match.Groups
        if ($groups['skip'].Success) {
            if ($match.Value -match '^\s*#\s*(if|elif|else|endif)\b') {
                if ($Matches[1] -eq 'if') { $alternatives.Add(@{ Alternative = $false; Depth = $scopes.Count }) }
                elseif ($alternatives.Count) {
                    if ($Matches[1] -eq 'endif') { $alternatives.RemoveAt($alternatives.Count - 1) }
                    else { $alternatives[$alternatives.Count - 1].Alternative = $true }
                }
            }
            continue
        }
        # Branches can repeat braces, so only the ones of the first branch are counted.
        $inAlternative = @($alternatives | Where-Object { $_.Alternative }).Count -gt 0
        if (($groups['open'].Success -or $groups['close'].Success) -and $inAlternative) { continue }

        if ($groups['namespace'].Success) {
            $branch = if ($alternatives.Count) { $alternatives[$alternatives.Count - 1] }
            if ($branch -and $branch.Alternative -and $scopes.Count -gt $branch.Depth -and $scopes[$branch.Depth].Namespace) {
                $scopes[$branch.Depth].Names += $groups['namespace'].Value
            }
            else {
                $pendingNamespaces.Add($groups['namespace'].Value)
            }
        }
        elseif ($groups['type'].Success -or $groups['delegate'].Success) {
            $name = $groups['type'].Value + $groups['delegate'].Value
            if ($groups['generics'].Success) {
                $name += '`' + $groups['generics'].Value.Split(',').Count
            }
            $names = @($fileNamespaces)
            foreach ($scope in $scopes) {
                $names = @(foreach ($prefix in $names) {
                    foreach ($part in $scope.Names) {
                        (@($prefix, $part) | Where-Object { $_ }) -join '.'
                    }
                })
            }
            foreach ($prefix in $names) { (@($prefix, $name) | Where-Object { $_ }) -join '.' }
            if ($groups['type'].Success) { $pending = $name }
        }
        elseif ($groups['open'].Success) {
            if ($pendingNamespaces.Count) {
                $scopes.Add(@{ Namespace = $true; Names = @($pendingNamespaces.ToArray()) })
                $pendingNamespaces.Clear()
            }
            else {
                $scopes.Add(@{ Namespace = $false; Names = @($pending) })
            }
            $pending = ''
        }
        elseif ($groups['close'].Success) {
            if ($scopes.Count) { $scopes.RemoveAt($scopes.Count - 1) }
        }
        else {
            if ($pendingNamespaces.Count) {
                $fileNamespaces = @($pendingNamespaces.ToArray())
                $pendingNamespaces.Clear()
            }
            $pending = ''
        }
    }
}

function Add-ProjectItems([string]$path, [string]$projectFolder, $files, $visited) {
    if (-not $visited.Add($path)) { return }
    [xml]$xml = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    $folder = Split-Path $path -Parent
    foreach ($node in $xml.SelectNodes("//*[local-name()='Compile' and @Include] | //*[local-name()='Import' and @Project]")) {
        $import = $node.LocalName -eq 'Import'
        $value = if ($import) { $node.GetAttribute('Project') } else { $node.GetAttribute('Include') }
        if ($import -and $value -notmatch '\.projitems$') { continue }
        foreach ($item in $value.Split(';')) {
            $item = $item.Replace('$(MSBuildThisFileDirectory)', "$folder$([IO.Path]::DirectorySeparatorChar)")
            $item = $item.Replace('$(MSBuildProjectDirectory)', $projectFolder)
            $item = $item.Replace('\', [IO.Path]::DirectorySeparatorChar).Replace('/', [IO.Path]::DirectorySeparatorChar)
            if ($item -match '\$\(') {
                Write-Warning "Cannot resolve project item '$item' in $path"
                continue
            }
            if (-not [IO.Path]::IsPathRooted($item)) { $item = Join-Path $folder $item }
            $matches = @(Get-ChildItem -Path $item -File -ErrorAction SilentlyContinue)
            if (-not $matches) {
                Write-Warning "Project item not found: $item in $path"
            }
            foreach ($match in $matches) {
                if ($import) { Add-ProjectItems $match.FullName $projectFolder $files $visited }
                elseif ($match.Extension -eq '.cs') { [void]$files.Add($match.FullName) }
            }
        }
    }
}

function Find-TypeFile([string]$uid, [string]$project) {
    if (-not $filesByProject.ContainsKey($project)) {
        $folder = Split-Path $project -Parent
        $files = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        [xml]$projectXml = Get-Content -LiteralPath $project -Raw -Encoding UTF8
        $defaultCompile = $projectXml.Project.GetAttribute('Sdk') -and
            @($projectXml.Project.PropertyGroup.EnableDefaultCompileItems | Where-Object { $_ -eq 'false' }).Count -eq 0
        if ($defaultCompile) {
            Get-ChildItem -LiteralPath $folder -Filter *.cs -Recurse -File |
                Where-Object { $_.FullName.Substring($folder.Length) -notmatch $excludedFolders } |
                ForEach-Object { [void]$files.Add($_.FullName) }
        }
        $visited = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        Add-ProjectItems $project $folder $files $visited
        $filesByProject[$project] = @($files | Sort-Object)
    }

    foreach ($file in $filesByProject[$project]) {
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
            @{ Repository = $repository; Project = $project.FullName }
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
$sourceMarker = '<!-- source-code-links -->'
$sourceEndMarker = '<!-- /source-code-links -->'
if ($PreserveExisting) {
    foreach ($file in Get-ChildItem -LiteralPath $OverwritePath -Filter *.md -File) {
        $existing = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
        $markerPosition = $existing.IndexOf($sourceMarker)
        if ($markerPosition -ge 0) {
            $endPosition = $existing.IndexOf($sourceEndMarker, $markerPosition)
            if ($endPosition -lt 0) { throw "Missing source link end marker in $($file.FullName)." }
            $remaining = $existing.Remove($markerPosition, $endPosition + $sourceEndMarker.Length - $markerPosition)
            Set-Content -LiteralPath $file.FullName -Value $remaining.TrimEnd() -Encoding UTF8
        }
    }
}
else {
    Remove-Item -Path (Join-Path $OverwritePath '*.md')
}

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
                foreach ($file in $files) {
                    if (-not $file.StartsWith($repository.Root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
                        Write-Warning "Source file is outside repository $($repository.Root): $file"
                        continue
                    }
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
    $overwriteFile = Join-Path $OverwritePath "$($page.File).md"
    if ($PreserveExisting -and (Test-Path -LiteralPath $overwriteFile)) {
        $content = @((Get-Content -LiteralPath $overwriteFile -Raw -Encoding UTF8).TrimEnd(), '', $sourceMarker, '')
    }
    else {
        $content = @('---', "uid: '$($page.Uid.Replace("'", "''"))'", '---', '')
        if ($PreserveExisting) { $content += @($sourceMarker, '') }
    }
    foreach ($line in $text) {
        $content += $line
        $content += ''
    }
    if ($PreserveExisting) { $content += $sourceEndMarker }

    Set-Content -LiteralPath $overwriteFile -Value $content -Encoding UTF8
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
