#Requires -Version 5.1

<#
    .SYNOPSIS
    Windows setup tool.

    .DESCRIPTION
    Edit `data\config.ps1` and `lib\setup.ps1` and `PSWinSetup\functions\*.ps1` to customize the setup script.

    .EXAMPLE
    win-setup.ps1 -Command setup

    Full setup.

    .EXAMPLE
    win-setup.ps1 -Command setup -NoAdmin

    Setup by skipping the processes that require administrator privileges.
#>
[CmdletBinding(SupportsShouldProcess)]
param (
    # Specifies what to do.
    [Parameter(Position = 0,
        ValueFromPipeline,
        ValueFromPipelineByPropertyName)]
    [ValidateSet('setup', 'config', 'help', '')]
    [string]
    $Command = 'help',

    # Skips processes that require administrator privileges.
    [switch]
    $NoAdmin,

    # You don't have to worry about this parameter. Performs the setup of the specified block. If a reboot is required during setup, the restart position will be specified automatically.
    [int]
    $StartPosition = 1
)

if ([System.Enum]::GetNames([System.Net.SecurityProtocolType]) -notcontains 'Tls12') {
    Write-Error "win-setup requires at least .NET Framework 4.5"
    return
}

. "$PSScriptRoot\..\lib\core.ps1"

if (!(Assert-WinSetupExists)) {
    return
}

if (!((Get-ExecutionPolicy -Scope CurrentUser) -in $allowedExecutionPolicy)) {
    $currentErrorActionPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Ignore'
    Set-ExecutionPolicy -ExecutionPolicy 'RemoteSigned' -Scope CurrentUser -Force -ErrorAction Ignore
    $ErrorActionPreference = $currentErrorActionPreference
}

# Resolve dependencies
$argsOfInstallPackageAndPackageManager = @{}
$depends = @{
    ScoopAppName = @(
        @{
            CommandName = 'PSWinUtil\Find-Path'
            PackageName = 'yuusakuri/pswinutil'
        }
        @{
            CommandName = 'Win10\UninstallInternetExplorer'
            PackageName = 'yuusakuri/win10-initial-setup-script'
        }
    )

    ScoopBucket  = @{
        'yuusakuri' = 'https://github.com/yuusakuri/scoop-bucket.git'
    }
}
foreach ($dependType in ([string[]]$depends.Keys)) {
    if ($dependType -eq 'ScoopBucket') {
        continue
    }

    if (!$depends.$dependType) {
        continue
    }

    $dependsToInstall = @()
    $dependsToInstall += $depends.$dependType |
    Where-Object { 'CommandName' -in $depends.$dependType.Keys -and !(Get-Command -Name $_.CommandName -ErrorAction Ignore) } |
    Select-Object -ExpandProperty PackageName

    if (!$dependsToInstall) {
        continue
    }

    $argsOfInstallPackageAndPackageManager += @{
        $dependType = $dependsToInstall
    }

    if ($dependType -eq 'ScoopAppName') {
        if ('ScoopBucket' -in $depends.Keys) {
            $argsOfInstallPackageAndPackageManager += @{
                ScoopBucket = $depends.ScoopBucket
            }
        }

        $argsOfInstallPackageAndPackageManager += @{
            PackageManagerToReinstallFailedPackage = 'Scoop'
        }
    }
}

if ($argsOfInstallPackageAndPackageManager.Count -ne 0) {
    Write-Verbose "Resolving dependencies..."
    Invoke-Expression (New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/yuusakuri/PSWinUtil/master/functions/Install-PackageAndPackageManager.ps1')
    PSWinUtil\Install-PackageAndPackageManager @argsOfInstallPackageAndPackageManager -SkipIntegrityVerification
}

Import-Module $psWinSetupDir

# Import config for win-setup
$winSetupConfig = Get-WinSetupConfig
if (!$winSetupConfig) {
    return
}

if (!(PSWinUtil\Test-PathProperty -LiteralPath $winSetupConfig.UserDataPath -PSProvider FileSystem -PathType Container)) {
    New-Item -Path $winSetupConfig.UserDataPath -ItemType 'Directory' -Force | Out-String | Write-Verbose
    if (!(PSWinUtil\Test-PathProperty -LiteralPath $winSetupConfig.UserDataPath -PSProvider FileSystem -PathType Container)) {
        return
    }
}

if (!$Command -or $Command -eq 'help') {
    Get-Help -Path $MyInvocation.MyCommand.Definition
    return
}
elseif ($Command -eq 'config') {
    return $winSetupConfig
}
elseif ($Command -eq 'setup') {
    $setupParamNames = @(
        'NoAdmin'
        'StartPosition'
    )
    $argsOfSetup = @{} + $PSBoundParameters
    [string[]]$argsOfSetup.Keys | `
        Where-Object { !($_ -in $setupParamNames) } | `
        ForEach-Object { $argsOfSetup.Remove($_) }

    . (Join-Path $winSetupLibDir 'setup.ps1') @argsOfSetup
}
