Describe 'Documentation solution cleanup' {
    BeforeAll {
        . (Join-Path $PSScriptRoot 'common.ps1')
    }

    BeforeEach {
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        $projects = @(
            'src\Library.csproj'
            'SamplesHelper\Helper.csproj'
            'samples\Sample App.csproj'
            'test\Tests.csproj'
        )
        foreach ($project in $projects) {
            $path = Join-Path $root $project
            New-Item -ItemType Directory -Path (Split-Path $path) -Force | Out-Null
            Set-Content -LiteralPath $path -Value '<Project Sdk="Microsoft.NET.Sdk" />'
        }
    }

    It 'removes sample and test projects from <extension> solutions but retains libraries' -TestCases @(
        @{ extension = 'sln' }
        @{ extension = 'slnx' }
    ) {
        param ($extension)

        $solution = Join-Path $root "Bindings.$extension"
        if ($extension -eq 'sln') {
            $lines = @('Microsoft Visual Studio Solution File, Format Version 12.00')
            foreach ($project in $projects) {
                $guid = [guid]::NewGuid().ToString().ToUpperInvariant()
                $name = [IO.Path]::GetFileNameWithoutExtension($project)
                $lines += "Project(`"{FAE04EC0-301F-11D3-BF4B-00C04F79EFBC}`") = `"$name`", `"$project`", `"{$guid}`""
                $lines += 'EndProject'
            }
            $lines += @('Global', 'EndGlobal')
            Set-Content -LiteralPath $solution -Value $lines
        } else {
            $entries = $projects | ForEach-Object { '<Project Path="' + $_ + '" />' }
            Set-Content -LiteralPath $solution -Value ('<Solution>' + ($entries -join '') + '</Solution>')
        }

        Remove-SolutionProjects -rootDirectory $root -projectPattern '(^|[\\/])(samples?|tests?)[\\/]'

        $remaining = @(dotnet sln $solution list)
        $LASTEXITCODE | Should -Be 0
        ($remaining -join "`n") | Should -Match 'src[\\/]Library\.csproj'
        ($remaining -join "`n") | Should -Match 'SamplesHelper[\\/]Helper\.csproj'
        ($remaining -join "`n") | Should -Not -Match '(?m)(^|[\\/])(samples?|tests?)[\\/]'
    }

    It 'preserves the sample-only cleanup policy for other class libraries' {
        $solution = Join-Path $root 'Libraries.slnx'
        $entries = $projects | ForEach-Object { '<Project Path="' + $_ + '" />' }
        Set-Content -LiteralPath $solution -Value ('<Solution>' + ($entries -join '') + '</Solution>')

        Remove-SolutionProjects -rootDirectory $root

        $remaining = @(dotnet sln $solution list)
        $LASTEXITCODE | Should -Be 0
        ($remaining -join "`n") | Should -Match 'test[\\/]Tests\.csproj'
        ($remaining -join "`n") | Should -Not -Match 'samples[\\/]Sample App\.csproj'
    }

    It 'fails explicitly when solution enumeration fails' {
        Set-Content -LiteralPath (Join-Path $root 'Invalid.slnx') -Value 'Not a solution'

        { Remove-SolutionProjects -rootDirectory $root } | Should -Throw
    }
}
