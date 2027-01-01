# Add a package here only when neither PSWinUtil nor WinGet can install it. Scoop runs without administrator rights.
function Invoke-SetupScoop {
    Invoke-SetupStep -Name 'SetupScoop' -Step @(
        { if (-not (Test-WUCommand -Name 'scoop.cmd')) { Invoke-RestMethod -Uri 'https://get.scoop.sh' | Invoke-Expression } }
        # 2 means that the bucket already exists.
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'bucket', 'add', 'nirsoft' -ContinueExitCodes 2 -ErrorAction Stop | Out-Null }
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/monitorinfoview' -ErrorAction Stop | Out-Null }
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/multimonitortool' -ErrorAction Stop | Out-Null }
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/nircmd' -ErrorAction Stop | Out-Null }
    )
}
