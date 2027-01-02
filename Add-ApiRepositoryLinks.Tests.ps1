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
            Set-Content "$root\$name\$name\$name.nfproj" "<Project><PropertyGroup><AssemblyName>System.$name</AssemblyName></PropertyGroup></Project>"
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
}
