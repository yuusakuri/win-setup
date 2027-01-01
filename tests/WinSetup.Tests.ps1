# Run in Windows PowerShell 5.1 with Pester 5 or later, after importing PSWinUtil 2.

BeforeAll {
    $script:modulePath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'WinSetup.psm1'
    Import-Module -Name $script:modulePath -Force
}

Describe 'WinSetup' {
    It 'exports the four setup functions' {
        (Get-Command -Module 'WinSetup').Name | Sort-Object |
            Should -Be @('Invoke-Setup', 'Invoke-SetupChoco', 'Invoke-SetupExtra', 'Invoke-SetupScoop')
    }

    It 'calls only PSWinUtil commands and parameters that exist, with every mandatory parameter' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:modulePath, [ref]$null, [ref]$null)
        $calls = $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.CommandAst] }, $true) |
            Where-Object { $_.GetCommandName() -match '-WU' }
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

    It 'changes nothing with WhatIf' {
        InModuleScope 'WinSetup' {
            Mock Update-WUProcessEnvironment { }
            Invoke-Setup -WhatIf
            Invoke-SetupExtra -WhatIf
            Invoke-SetupScoop -WhatIf
            Should -Invoke Update-WUProcessEnvironment -Times 0 -Exactly
        }
    }

    It 'skips Chocolatey without an NVIDIA GPU' {
        InModuleScope 'WinSetup' {
            Mock Assert-SetupAdministrator { }
            Mock Test-SetupNvidiaGpu { $false }
            Mock Invoke-SetupStep { }
            Invoke-SetupChoco
            Should -Invoke Invoke-SetupStep -Times 0 -Exactly
        }
    }
}

Describe 'Invoke-SetupStep' {
    BeforeEach {
        InModuleScope 'WinSetup' { Mock Update-WUProcessEnvironment { } }
    }

    It 'runs the remaining steps after a failure and reports it' {
        InModuleScope 'WinSetup' {
            $script:ran = 0
            { Invoke-SetupStep -Name 'Test' -Step { throw 'broken' }, { $script:ran++ } -WarningAction SilentlyContinue } |
                Should -Throw '*1 failure(s)*broken*'
            $script:ran | Should -Be 1
        }
    }

    It 'treats the winget exit code for a current package as success' {
        InModuleScope 'WinSetup' {
            Invoke-SetupStep -Name 'Test' -Step {
                Invoke-WUNativeCommand -Command 'cmd.exe' -ArgumentList '/c', 'exit -1978335189' -ErrorAction Stop
            }
        }
    }

    It 'reports other exit codes as failures' {
        InModuleScope 'WinSetup' {
            {
                Invoke-SetupStep -Name 'Test' -WarningAction SilentlyContinue -Step {
                    Invoke-WUNativeCommand -Command 'cmd.exe' -ArgumentList '/c', 'exit 5' -ErrorAction Stop
                }
            } | Should -Throw '*1 failure(s)*'
        }
    }
}
