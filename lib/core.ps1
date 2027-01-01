function Assert-WinSetupExists {
    if ($winSetupDir | Where-Object { $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Container }) {
        return $true
    }
    else {
        Write-Error "win-setup root directory cannot be found."
        return $false
    }
}

function Get-WinSetupConfig {
    . (Join-Path $winSetupDataDir 'WinSetupConfig.ps1')

    $configPath = Join-Path $winSetupDataDir 'config.ps1'

    if (!(PSWinUtil\Assert-PathProperty -LiteralPath $configPath -PSProvider FileSystem -PathType Leaf)) {
        return
    }

    try {
        [WinSetupConfig]$winSetupConfig = . $configPath
    }
    catch {
        Write-Error "The format of win-setup configuration file '$configPath' is invalid. $_"
        return
    }

    return $winSetupConfig
}

# win-setup directory
$winSetupDir = ($PSScriptRoot | Where-Object { $_ } | Split-Path -Parent), $env:WIN_SETUP, (Join-Path $env:APPDATA "win-setup") | `
    Where-Object { -not [String]::IsNullOrEmpty($_) } | `
    Select-Object -First 1
$winSetupBinDir = Join-Path $winSetupDir 'bin'
$winSetupLibDir = Join-Path $winSetupDir 'lib'
$winSetupDataDir = Join-Path $winSetupDir 'data'
$psWinSetupDir = Join-Path $winSetupDir 'PSWinSetup'
$allowedExecutionPolicy = 'AllSigned', 'Bypass', 'RemoteSigned', 'Unrestricted'
