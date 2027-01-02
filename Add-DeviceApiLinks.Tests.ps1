Describe 'Device API and documentation cross-links' {
    BeforeAll {
        $script = Join-Path $PSScriptRoot 'Add-DeviceApiLinks.ps1'
    }

    BeforeEach {
        $root = Join-Path $TestDrive ([guid]::NewGuid())
        $api = "$root\devices"
        $docs = "$root\devicesdetails"
        $source = "$root\source"
        $overwrite = "$root\apidoc"
        New-Item -ItemType Directory -Path $api, "$docs\Card", "$source\Card\Ndef", "$source\Card\tests" -Force | Out-Null
        Set-Content "$docs\Card\README.md" '# Card'
        Set-Content "$source\Card\Card.nfproj" '<Project><PropertyGroup><AssemblyName>Iot.Device.Card</AssemblyName></PropertyGroup></Project>'
        Set-Content "$source\Card\Ndef\Ndef.nfproj" '<Project><PropertyGroup><AssemblyName>Iot.Device.Ndef</AssemblyName></PropertyGroup></Project>'
        Set-Content "$source\Card\tests\Test.nfproj" '<Project><PropertyGroup><AssemblyName>NFUnitTest</AssemblyName></PropertyGroup></Project>'
        Set-Content "$api\Iot.Device.Ndef.yml" "items:`n- uid: Iot.Device.Ndef`n  type: Namespace`n  assemblies:`n  - Iot.Device.Ndef`nreferences:"
        Set-Content "$api\Iot.Device.Ndef.Record.yml" "items:`n- uid: Iot.Device.Ndef.Record``1`n  type: Class`n  assemblies:`n  - Iot.Device.Ndef`n  namespace: Iot.Device.Ndef`n- uid: Iot.Device.Ndef.Record``1.Member`n  type: Method`nreferences:"
        Set-Content "$api\Other.yml" "items:`n- uid: Other`n  type: Namespace`n  assemblies:`n  - NFUnitTest`nreferences:"
        $arguments = @{ ApiPath = $api; DocumentationPath = $docs; SourcePath = $source; OverwritePath = $overwrite }
    }

    It 'links namespaces and types to their binding, and the binding back to its namespaces only' {
        & $script @arguments
        & $script @arguments
        Get-Content "$overwrite\Iot.Device.Ndef.md" -Raw | Should -Match ([regex]::Escape('](~/devicesdetails/Card/README.md)'))
        Get-Content "$overwrite\Iot.Device.Ndef.Record.md" -Raw | Should -Match ([regex]::Escape("uid: 'Iot.Device.Ndef.Record``1'"))
        "$overwrite\Other.md" | Should -Not -Exist
        $readme = Get-Content "$docs\Card\README.md" -Raw
        ([regex]::Matches($readme, '## API reference').Count) | Should -Be 1
        ([regex]::Matches($readme, '\(xref:[^)]+\)').Value -join ',') | Should -Be '(xref:Iot.Device.Ndef)'
    }

    It 'fails when no API page matches a binding' {
        Remove-Item "$api\Iot.Device.*"
        { & $script @arguments } | Should -Throw -ExpectedMessage '*matches a device binding*'
    }
}
