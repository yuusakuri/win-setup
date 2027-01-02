# Run in Windows PowerShell 5.1 with Pester 5 or later, after importing PSWinUtil 2.

BeforeAll {
    $script:root = Split-Path -Path $PSScriptRoot -Parent
    $script:sources = @(Get-Item -Path "$script:root\functions\*.ps1", "$script:root\presets\*.ps1")
    foreach ($source in $script:sources) {
        . $source.FullName
    }
}

Describe 'Setup' {
    It 'calls only PSWinUtil commands and parameters that exist, with every mandatory parameter' {
        $calls = foreach ($source in $script:sources) {
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($source.FullName, [ref]$null, [ref]$null)
            $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.CommandAst] }, $true) |
                Where-Object { $_.GetCommandName() -match '-WU' }
        }
        $calls.Count | Should -BeGreaterThan 100

        $problems = foreach ($call in $calls) {
            $command = Get-Command -Name $call.GetCommandName() -Module 'PSWinUtil' -ErrorAction Ignore
            if (-not $command) { "$call : missing command"; continue }
            $used = @($call.CommandElements |
                    Where-Object { $_ -is [System.Management.Automation.Language.CommandParameterAst] } |
                    ForEach-Object ParameterName)
            $used | Where-Object { -not $command.Parameters.ContainsKey($_) } | ForEach-Object { "$call : unknown -$_" }
            $satisfied = @($command.ParameterSets | Where-Object {
                    -not ($_.Parameters | Where-Object { $_.IsMandatory -and $_.Name -notin $used })
                })
            if ($satisfied.Count -eq 0) { "$call : mandatory parameter is not set" }
        }
        $problems | Should -BeNullOrEmpty
    }

    It 'runs no step of <_> with WhatIf' -ForEach 'Setup', 'Extra', 'Choco', 'Scoop' {
        # Invoke-SetupStep calls this command after every step that it runs.
        Mock Update-WUProcessEnvironment { }

        & "$script:root\setup.ps1" $_ -WhatIf

        Should -Invoke Update-WUProcessEnvironment -Times 0 -Exactly
    }

    It 'removes the installed apps that the configuration names' {
        Mock Get-AppxPackage { if ('Microsoft.BingNews' -like $Name) { [pscustomobject]@{ PackageFullName = 'Microsoft.BingNews_1' } } }
        # Remove-AppxPackage binds only real package objects, so a function stands in for it.
        $removed = [System.Collections.Generic.List[string]]::new()
        function Remove-AppxPackage { process { if ($_) { $removed.Add($_.PackageFullName) } } }

        Remove-SetupAppxPackage

        $removed | Should -Be @('Microsoft.BingNews_1')
    }

    It 'keeps the packages of Microsoft 365, Paint, and Snipping Tool' {
        $names = (Get-Content -LiteralPath "$script:root\config\appx.json" -Raw | ConvertFrom-Json).name

        foreach ($kept in 'Microsoft.Office.ActionsServer', 'Microsoft.Paint', 'Microsoft.ScreenSketch') {
            $names | Where-Object { $kept -like $_ } | Should -BeNullOrEmpty
        }
    }

    It 'skips Chocolatey without an NVIDIA GPU' {
        Mock Test-SetupNvidiaGpu { $false }
        Mock Invoke-SetupStep { }

        Invoke-SetupChoco

        Should -Invoke Invoke-SetupStep -Times 0 -Exactly
    }
}

Describe 'Invoke-SetupStep' {
    BeforeEach {
        Mock Update-WUProcessEnvironment { }
        $script:ran = 0
    }

    It 'runs the remaining steps after a failure and reports it' {
        { Invoke-SetupStep -Name 'Test' -Step { throw 'broken' }, { $script:ran++ } -WarningAction SilentlyContinue } |
            Should -Throw '*1 failure(s)*broken*'

        $script:ran | Should -Be 1
    }

    It 'runs no step without the required administrator rights' {
        Mock Test-SetupAdministrator { $false }

        { Invoke-SetupStep -Name 'Test' -RequireAdministrator -Step { $script:ran++ } } | Should -Throw '*elevated*'

        $script:ran | Should -Be 0
    }

    It 'treats the winget exit code for a current package as success' {
        Invoke-SetupStep -Name 'Test' -Step {
            Invoke-WUNativeCommand -Command 'cmd.exe' -ArgumentList '/c', 'exit -1978335189' -ErrorAction Stop
        }
    }

    It 'reports other exit codes as failures' {
        {
            Invoke-SetupStep -Name 'Test' -WarningAction SilentlyContinue -Step {
                Invoke-WUNativeCommand -Command 'cmd.exe' -ArgumentList '/c', 'exit 5' -ErrorAction Stop
            }
        } | Should -Throw '*1 failure(s)*'
    }
}
