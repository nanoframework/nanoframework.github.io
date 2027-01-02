Describe 'API reference repository links' {
    BeforeAll {
        $script = Join-Path $PSScriptRoot 'Add-ApiRepositoryLinks.ps1'
    }

    It 'links types to their source files and namespaces to their repositories' {
        $root = Join-Path $TestDrive 'libs'
        $api = Join-Path $TestDrive 'api'
        $overwrite = Join-Path $TestDrive 'apidoc'
        New-Item -ItemType Directory -Path $api, "$root\Net\Net", "$root\Net\Tests", "$root\Http\Http" -Force | Out-Null
        foreach ($name in 'Net', 'Http') {
            git init --quiet "$root\$name"
            git -C "$root\$name" remote add origin "https://github.com/nanoframework/System.$name.git"
            git -C "$root\$name" -c user.name=test -c user.email=test@test commit --quiet --allow-empty -m test
            Set-Content "$root\$name\$name\$name.nfproj" "<Project Sdk='Microsoft.NET.Sdk'><PropertyGroup><AssemblyName>System.$name</AssemblyName></PropertyGroup></Project>"
        }
        Set-Content "$root\Net\Tests\Fake.nfproj" '<Project><PropertyGroup><AssemblyName>System.Http</AssemblyName></PropertyGroup></Project>'
        Set-Content "$api\System.Net.yml" "items:`n- uid: System.Net`n  type: Namespace`n  assemblies:`n  - System.Net`nreferences:"
        Set-Content "$api\System.Net.Dns.yml" "items:`n- uid: System.Net.Dns`n  type: Class`n  assemblies:`n  - System.Net`n  namespace: System.Net`nreferences:"
        Set-Content "$api\System.Net.Client.yml" "items:`n- uid: System.Net.Client``1`n  type: Class`n  assemblies:`n  - System.Http`n  namespace: System.Net`nreferences:"
        Set-Content "$api\System.Net.Dns.State.yml" "items:`n- uid: System.Net.Dns.State`n  type: Enum`n  assemblies:`n  - System.Net`n  namespace: System.Net`nreferences:"
        Set-Content "$api\System.Net.Missing.yml" "items:`n- uid: System.Net.Missing`n  type: Class`n  assemblies:`n  - System.Net`n  namespace: System.Net`nreferences:"
        Set-Content "$root\Net\Net\Dns.cs" "namespace System.Net {`n // class Missing`n partial class Dns { string s = `"{`"; enum State { On }`n#if A`n }`n#else`n }`n#endif`n}"
        Set-Content "$root\Net\Net\Dns Other.cs" "namespace System.Net;`npublic static partial class Dns { }"
        Set-Content "$root\Net\Net\Client.cs" "namespace System.Net // comment`n{ class Client<T> { } }"
        # Client<T> lives outside of the Http project, like with a shared project.
        New-Item -ItemType Directory -Path "$root\Http\Shared" | Out-Null
        Set-Content "$root\Http\Shared\Client.cs" "#if A`nnamespace System.Net`n#else`nnamespace System.Other`n#endif`n{ public class Client<T> where T : class { } }"
        Set-Content "$root\Http\Http\Http.nfproj" '<Project><PropertyGroup><AssemblyName>System.Http</AssemblyName></PropertyGroup><Import Project="..\Shared\Shared.projitems" /></Project>'
        Set-Content "$root\Http\Shared\Shared.projitems" '<Project><ItemGroup><Compile Include="$(MSBuildThisFileDirectory)Client.cs" /></ItemGroup></Project>'
        $commit = git -C "$root\Net" rev-parse HEAD

        & $script -ApiPath $api -SourcePath $root -OverwritePath $overwrite

        Get-Content "$overwrite\System.Net.Client.md" -Raw | Should -Match ([regex]::Escape("uid: 'System.Net.Client``1'"))
        $links = { param($page) [regex]::Matches((Get-Content "$overwrite\$page.md" -Raw), '\]\(([^)]+)\)') | ForEach-Object { $_.Groups[1].Value } }
        $net = "https://github.com/nanoframework/System.Net/blob/$commit/Net"
        & $links 'System.Net.Client' | Should -Match '^https://github\.com/nanoframework/System\.Http/blob/[^/]+/Shared/Client\.cs$'
        (& $links 'System.Net.Dns') -join ' ' | Should -Be "$net/Dns%20Other.cs $net/Dns.cs"
        & $links 'System.Net.Dns.State' | Should -Be "$net/Dns.cs"
        & $links 'System.Net.Missing' | Should -Be 'https://github.com/nanoframework/System.Net'
        (& $links 'System.Net') -join ' ' | Should -Be 'https://github.com/nanoframework/System.Http https://github.com/nanoframework/System.Net'
    }

    It 'uses the project compile items without searching unrelated projects' {
        $root = Join-Path $TestDrive 'projects'
        $api = Join-Path $TestDrive 'compile-api'
        $overwrite = Join-Path $TestDrive 'compile-overwrite'
        New-Item -ItemType Directory -Force -Path $api, "$root\Repo\Library", "$root\Repo\Shared", "$root\Repo\Other" | Out-Null
        git init --quiet "$root\Repo"
        git -C "$root\Repo" remote add origin 'https://github.com/example/Repo.git'
        git -C "$root\Repo" -c user.name=test -c user.email=test@test commit --quiet --allow-empty -m test
        Set-Content "$root\Repo\Library\Library.nfproj" '<Project><PropertyGroup><AssemblyName>Library</AssemblyName></PropertyGroup><ItemGroup><Compile Include="Partial.cs" /><Compile Include="..\Shared\Linked.cs" Link="Linked.cs" /></ItemGroup><Import Project="..\Shared\Shared.projitems" /></Project>'
        Set-Content "$root\Repo\Shared\Shared.projitems" '<Project><ItemGroup><Compile Include="$(MSBuildThisFileDirectory)Partial.cs" /></ItemGroup><Import Project="$(MSBuildThisFileDirectory)Nested.projitems" /></Project>'
        Set-Content "$root\Repo\Shared\Nested.projitems" '<Project><ItemGroup><Compile Include="$(MSBuildThisFileDirectory)SharedOnly.cs" /></ItemGroup></Project>'
        Set-Content "$root\Repo\Library\Partial.cs" 'namespace Sample { partial class Partial {} }'
        Set-Content "$root\Repo\Shared\Partial.cs" 'namespace Sample { partial class Partial {} }'
        Set-Content "$root\Repo\Shared\SharedOnly.cs" 'namespace Sample { class SharedOnly {} }'
        Set-Content "$root\Repo\Shared\Linked.cs" 'namespace Sample { class Linked {} }'
        Set-Content "$root\Repo\Other\Unrelated.cs" 'namespace Sample { class SharedOnly {} }'
        Set-Content "$root\Repo\Library\Uncompiled.cs" 'namespace Sample { class SharedOnly {} }'
        foreach ($name in 'Partial', 'SharedOnly', 'Linked') {
            Set-Content "$api\Sample.$name.yml" "items:`n- uid: Sample.$name`n  type: Class`n  assemblies:`n  - Library`n  namespace: Sample`nreferences:"
        }

        & $script -ApiPath $api -SourcePath $root -OverwritePath $overwrite

        $partial = Get-Content "$overwrite\Sample.Partial.md" -Raw
        $partial | Should -Match '/Library/Partial\.cs'
        $partial | Should -Match '/Shared/Partial\.cs'
        $shared = Get-Content "$overwrite\Sample.SharedOnly.md" -Raw
        $shared | Should -Match '/Shared/SharedOnly\.cs'
        $shared | Should -Not -Match '/Other/Unrelated\.cs'
        $shared | Should -Not -Match '/Library/Uncompiled\.cs'
        Get-Content "$overwrite\Sample.Linked.md" -Raw | Should -Match '/Shared/Linked\.cs'
    }

    It 'resolves nested and conditional namespace scopes' {
        $root = Join-Path $TestDrive 'namespaces'
        $api = Join-Path $TestDrive 'namespace-api'
        $overwrite = Join-Path $TestDrive 'namespace-overwrite'
        New-Item -ItemType Directory -Force -Path $api, "$root\Repo\Library" | Out-Null
        git init --quiet "$root\Repo"
        git -C "$root\Repo" remote add origin 'https://github.com/example/Namespaces.git'
        git -C "$root\Repo" -c user.name=test -c user.email=test@test commit --quiet --allow-empty -m test
        Set-Content "$root\Repo\Library\Nested.cs" 'namespace A { namespace B { class C {} } class D {} }'
        Set-Content "$root\Repo\Library\Conditional.cs" "#if X`nnamespace First {`n#else`nnamespace Second {`n#endif`nclass C {} }"
        Set-Content "$root\Repo\Library\ConditionalNested.cs" "namespace Outer {`n#if X`nnamespace First {`n#else`nnamespace Second {`n#endif`nclass C {} } class D {} }"
        Set-Content "$root\Repo\Library\Library.nfproj" '<Project><PropertyGroup><AssemblyName>Library</AssemblyName></PropertyGroup><ItemGroup><Compile Include="Nested.cs" /><Compile Include="Conditional.cs" /><Compile Include="ConditionalNested.cs" /></ItemGroup></Project>'
        foreach ($uid in 'A.B.C', 'A.D', 'First.C', 'Second.C', 'Outer.First.C', 'Outer.Second.C', 'Outer.D') {
            Set-Content "$api\$uid.yml" "items:`n- uid: $uid`n  type: Class`n  assemblies:`n  - Library`n  namespace: Test`nreferences:"
        }

        & $script -ApiPath $api -SourcePath $root -OverwritePath $overwrite

        foreach ($uid in 'A.B.C', 'A.D') {
            Get-Content "$overwrite\$uid.md" -Raw | Should -Match '/Library/Nested\.cs'
        }
        foreach ($uid in 'First.C', 'Second.C') {
            Get-Content "$overwrite\$uid.md" -Raw | Should -Match '/Library/Conditional\.cs'
        }
        foreach ($uid in 'Outer.First.C', 'Outer.Second.C', 'Outer.D') {
            Get-Content "$overwrite\$uid.md" -Raw | Should -Match '/Library/ConditionalNested\.cs'
        }
    }

    It 'adds device source links without replacing device documentation links' {
        $root = Join-Path $TestDrive 'iot'
        $api = Join-Path $TestDrive 'device-api'
        $docs = Join-Path $TestDrive 'device-docs'
        $overwrite = Join-Path $TestDrive 'device-overwrite'
        New-Item -ItemType Directory -Force -Path $api, "$docs\Sensor", "$root\devices\Sensor" | Out-Null
        git init --quiet $root
        git -C $root remote add origin 'https://github.com/example/IoT.Device.git'
        git -C $root -c user.name=test -c user.email=test@test commit --quiet --allow-empty -m test
        Set-Content "$docs\Sensor\README.md" '# Sensor'
        Set-Content "$root\devices\Sensor\Sensor.nfproj" '<Project><PropertyGroup><AssemblyName>Iot.Device.Sensor</AssemblyName></PropertyGroup><ItemGroup><Compile Include="Sensor.cs" /></ItemGroup></Project>'
        Set-Content "$root\devices\Sensor\Sensor.cs" 'namespace Iot.Device.Sensor { public class Sensor {} }'
        Set-Content "$api\Iot.Device.Sensor.yml" "items:`n- uid: Iot.Device.Sensor`n  type: Namespace`n  assemblies:`n  - Iot.Device.Sensor`nreferences:"
        Set-Content "$api\Iot.Device.Sensor.Sensor.yml" "items:`n- uid: Iot.Device.Sensor.Sensor`n  type: Class`n  assemblies:`n  - Iot.Device.Sensor`n  namespace: Iot.Device.Sensor`nreferences:"
        & (Join-Path $PSScriptRoot 'Add-DeviceApiLinks.ps1') -ApiPath $api -DocumentationPath $docs -SourcePath "$root\devices" -OverwritePath $overwrite

        & $script -ApiPath $api -SourcePath $root -OverwritePath $overwrite -PreserveExisting
        Add-Content "$overwrite\Iot.Device.Sensor.Sensor.md" 'Additional content'
        & $script -ApiPath $api -SourcePath $root -OverwritePath $overwrite -PreserveExisting

        $type = Get-Content "$overwrite\Iot.Device.Sensor.Sensor.md" -Raw
        $type | Should -Match ([regex]::Escape('](~/devicesdetails/Sensor/README.md)'))
        $type | Should -Match 'https://github\.com/example/IoT\.Device/blob/[0-9a-f]+/devices/Sensor/Sensor\.cs'
        $type | Should -Match 'Additional content'
        ([regex]::Matches($type, 'Source code:').Count) | Should -Be 1
        $namespace = Get-Content "$overwrite\Iot.Device.Sensor.md" -Raw
        $namespace | Should -Match ([regex]::Escape('](~/devicesdetails/Sensor/README.md)'))
        $namespace | Should -Match 'Source repository: \[IoT\.Device\]\(https://github\.com/example/IoT\.Device\)'
        Get-Content "$docs\Sensor\README.md" -Raw | Should -Match '\(xref:Iot\.Device\.Sensor\)'
    }
}
