#Requires -Version 5.1
#Requires -PSEdition Desktop

<#
.SYNOPSIS
Sets up Windows 11.

.PARAMETER Name
Setup: Windows settings and basic tools. Extra: left-aligned taskbar, tools, and applications. Choco and Scoop: packages that only those package managers provide.

.EXAMPLE
.\setup.ps1

Runs Invoke-Setup.

.EXAMPLE
.\setup.ps1 Extra -WhatIf

Lists the steps of Invoke-SetupExtra without running them.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Position = 0)]
    [ValidateSet('Setup', 'Extra', 'Choco', 'Scoop')]
    [string]$Name = 'Setup'
)

$ErrorActionPreference = 'Stop'

# A PSWinUtil that is already loaded, such as a development build, is used as is.
if (-not (Get-Module -Name 'PSWinUtil')) {
    try {
        Import-Module -Name 'PSWinUtil' -MinimumVersion '2.0.0'
    } catch {
        throw "PSWinUtil 2.0.0 or later is required. Install it as described in README.md. $($_.Exception.Message)"
    }
}

Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'WinSetup.psm1') -Force

switch ($Name) {
    'Setup' { Invoke-Setup -WhatIf:$WhatIfPreference }
    'Extra' { Invoke-SetupExtra -WhatIf:$WhatIfPreference }
    'Choco' { Invoke-SetupChoco -WhatIf:$WhatIfPreference }
    'Scoop' { Invoke-SetupScoop -WhatIf:$WhatIfPreference }
}
