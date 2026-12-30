Describe 'Device documentation generation' {
    BeforeAll {
        $generator = Join-Path $PSScriptRoot 'Generate-DeviceDocumentation.ps1'
    }

    BeforeEach {
        $docs = Join-Path $TestDrive 'docs'
        $source = Join-Path $TestDrive 'source'
        New-Item -ItemType Directory -Path "$docs\A4988", "$docs\Sensor.Special\Details", "$docs\System.Drawing\Details", "$docs\System.Numerics", "$docs\Systematic", "$source\A4988", "$source\Sensor.Special", "$source\System.Drawing", "$source\System.Numerics", "$source\Systematic" -Force | Out-Null
        Set-Content "$docs\index.md" "# Device overview`n`nIntroduction.`n`n<!-- devices-list -->"
        Set-Content "$docs\A4988\README.md" '# 4-Wire stepper motor & A4988 driver board'
        Set-Content "$docs\Sensor.Special\README.md" "# Sensor.Special - Bob's sensor (I2C)"
        Set-Content "$docs\Sensor.Special\Details\README.md" '# Wiring details'
        Set-Content "$docs\System.Drawing\README.md" '# System.Drawing'
        Set-Content "$docs\System.Drawing\Details\README.md" "# Bob's drawing details"
        Set-Content "$docs\System.Numerics\README.md" '# System.Numerics'
        Set-Content "$docs\Systematic\README.md" '# Systematic sensor'
        Set-Content "$source\A4988\A4988.nuspec" '<package><metadata><id>nanoFramework.Iot.Device.A4988</id></metadata></package>'
        Set-Content "$source\Sensor.Special\Sensor.nuspec" '<package xmlns="http://schemas.microsoft.com/packaging/2012/06/nuspec.xsd"><metadata><id>nanoFramework.Iot.Device.ActualPackage</id></metadata></package>'
        Set-Content "$source\System.Drawing\Drawing.nuspec" '<package><metadata><id>System.Drawing</id></metadata></package>'
        Set-Content "$source\System.Numerics\Numerics.nuspec" '<package><metadata><id>System.Numerics</id></metadata></package>'
        Set-Content "$source\Systematic\Systematic.nuspec" '<package><metadata><id>Systematic</id></metadata></package>'
        $category = '* [![NuGet](https://img.shields.io/nuget/v/nanoFramework.Iot.Device.ActualPackage.svg)](https://www.nuget.org/packages/nanoFramework.Iot.Device.ActualPackage/) [Sensor (I2C)](Sensor.Special)'
        Set-Content "$docs\README.md" "# List and category of devices`n`n$category"
    }

    It 'groups System binding pages while leaving other pages at the top level' {
        & $generator -DocumentationPath $docs -SourcePath $source
        $toc = Get-Content "$docs\toc.yml" -Raw
        $toc | Should -Match ([regex]::Escape("- name: 'A4988 - 4-Wire stepper motor & A4988 driver board'"))
        $toc | Should -Match "href: 'A4988/README.md'"
        $toc | Should -Match ([regex]::Escape("- name: 'Sensor.Special - Bob''s sensor (I2C)'"))
        $toc | Should -Match "href: 'Sensor.Special/Details/README.md'"
        $toc | Should -Match "(?s)- name: System\r?\n  items:\r?\n  - name: 'System.Drawing'\r?\n    href: 'System.Drawing/README.md'\r?\n  - name: 'System.Drawing/Details - Bob''s drawing details'\r?\n    href: 'System.Drawing/Details/README.md'\r?\n  - name: 'System.Numerics'\r?\n    href: 'System.Numerics/README.md'\r?\n- name: 'Systematic - sensor'"
        ([regex]::Matches($toc, '(?m)^- name: System\r?$').Count) | Should -Be 1
    }

    It 'lists badges before device links using real package IDs and preserves overview text on repeated runs' {
        & $generator -DocumentationPath $docs -SourcePath $source
        $index = Get-Content "$docs\index.md" -Raw
        $index | Should -Match 'Introduction\.'
        $index | Should -Match '\[A4988 - .*?\]\(A4988/README.md\)'
        ([regex]::Matches($index, '\[!\[NuGet\]').Count) | Should -Be 5
        ([regex]::Matches($index, '(?m)^\* \[!\[NuGet\]\([^\r\n]+?\)\]\(https://www\.nuget\.org/packages/[^)]+\) \[[^\r\n]+\]\([^)]+/README\.md\)\r?$').Count) | Should -Be 5
        $index | Should -Match '\[System.Drawing\]\(System.Drawing/README.md\)'
        $index | Should -Not -Match '(?m)^\|'
        $index | Should -Match 'https://www.nuget.org/packages/nanoFramework.Iot.Device.ActualPackage/'
        $index | Should -Not -Match 'nanoFramework.Iot.Device.Sensor.Special'
        & $generator -DocumentationPath $docs -SourcePath $source
        (Get-Content "$docs\index.md" -Raw) | Should -Be $index
    }

    It 'omits the System folder when no System bindings exist' {
        Remove-Item "$docs\System.Drawing", "$docs\System.Numerics" -Recurse
        & $generator -DocumentationPath $docs -SourcePath $source
        $toc = Get-Content "$docs\toc.yml" -Raw
        $toc | Should -Not -Match '(?m)^- name: System\r?$'
        $toc | Should -Match "(?m)^- name: 'Systematic - sensor'\r?$"
    }

    It 'preserves category badges and parenthesized descriptions while fixing links' {
        & $generator -DocumentationPath $docs -SourcePath $source
        $categories = Get-Content "$docs\README.md" -Raw
        $categories | Should -Match ([regex]::Escape('[Sensor (I2C)](Sensor.Special/README.md)'))
        $categories | Should -Match ([regex]::Escape('[![NuGet](https://img.shields.io/nuget/v/nanoFramework.Iot.Device.ActualPackage.svg)]'))
    }

    It 'fails explicitly when package metadata or a page title is missing' {
        Remove-Item "$source\A4988\A4988.nuspec"
        { & $generator -DocumentationPath $docs -SourcePath $source } | Should -Throw -ExpectedMessage '*Expected one NuGet specification*'
        Set-Content "$source\A4988\A4988.nuspec" '<package><metadata><id>nanoFramework.Iot.Device.A4988</id></metadata></package>'
        Set-Content "$docs\A4988\README.md" 'No heading'
        { & $generator -DocumentationPath $docs -SourcePath $source } | Should -Throw -ExpectedMessage '*Missing page title*'
    }
}
