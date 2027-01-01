# Add a package here only when neither PSWinUtil nor WinGet can install it.
function Invoke-SetupChoco {
    if (-not (Test-SetupNvidiaGpu)) {
        Write-Host 'No NVIDIA GPU was found. There is nothing to install with Chocolatey.'
        return
    }

    Invoke-SetupStep -Name 'SetupChoco' -RequireAdministrator -Step @(
        { if (-not (Test-WUCommand -Name 'choco.exe')) { Install-WUWingetPackage -Id 'Chocolatey.Chocolatey' } }
        # 1641 and 3010 mean that the installation succeeded and needs a restart.
        { Invoke-WUNativeCommand -Command 'choco.exe' -ArgumentList 'install', 'geforce-game-ready-driver', '--yes' -ContinueExitCodes 1641, 3010 -ErrorAction Stop | Out-Null }
    )
}
