[CmdletBinding()]
param (
    [switch]
    $NoAdmin,

    [int]
    $StartPosition = 1
)

function Get-WinSetupTaskName {
    [CmdletBinding()]
    param (
        [int]
        $StartPosition
    )

    return ('win-setup_setup-{0}' -f ([string]$StartPosition))
}

function Register-WinSetupTask {
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [switch]
        $NoAdmin,

        [int]
        $StartPosition
    )

    $setupParamNames = @(
        'NoAdmin'
    )
    $argsOfSetup = @{} + $PSBoundParameters
    [string[]]$argsOfSetup.Keys | `
        Where-Object { !($_ -in $setupParamNames) } | `
        ForEach-Object { $argsOfSetup.Remove($_) }

    # Register task to setup
    $tempFilePath = ''
    $tempFilePath = New-TemporaryFile |
    Rename-Item -NewName { $_ -replace 'tmp$', 'xml' } -PassThru |
    Select-Object -ExpandProperty FullName
    if (!$tempFilePath) {
        return
    }

    $argsOfSetup | Export-Clixml -LiteralPath $tempFilePath -Force

    $taskName = Get-WinSetupTaskName -StartPosition $StartPosition
    $trigger = New-ScheduledTaskTrigger `
        -AtLogOn
    $action = New-ScheduledTaskAction `
        -Execute 'powershell.exe' `
        -Argument (
        '-NoLogo -ExecutionPolicy Bypass -Command & {{ $arguments = @{{  }} + (Import-Clixml -LiteralPath "{0}"); Write-Output "{0}" | Where-Object {{ Test-Path -LiteralPath $_ }} | Remove-Item -LiteralPath {{ $_ }} -Recurse -Force; . "{1}" -Command "setup" @arguments; pause;}}' -f `
        ($tempFilePath | PSWinUtil\Convert-StringFormat -Type EscapeDoubleQuotedStringOfPowerShell),
        (Join-Path $winSetupBinDir 'win-setup.ps1' | PSWinUtil\Convert-StringFormat -Type EscapeDoubleQuotedStringOfPowerShell)
    )
    $principal = New-ScheduledTaskPrincipal `
        -UserId "NT AUTHORITY\SYSTEM" `
        -LogonType Interactive
    $task = New-ScheduledTask `
        -Principal $principal `
        -Action $action `
        -Trigger $trigger
    $task | Register-ScheduledTask -TaskName $taskName -Force | Out-Null
}

function Unregister-WinSetupTask {
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [int]
        $StartPosition
    )

    $taskName = Get-WinSetupTaskName -StartPosition $StartPosition

    Get-ScheduledTask -ErrorAction Ignore | Where-Object { $_.TaskName -eq $taskName } | Unregister-ScheduledTask -Confirm:$false
    $null = Get-ScheduledTask -ErrorAction Ignore
}

if (!$NoAdmin -and !(Carbon\Test-AdminPrivilege)) {
    PSWinUtil\Start-ScriptAsAdmin -Path $PSCommandPath -Arguments $PSBoundParameters -NoLogo -NoExit -ExecutionPolicy Bypass
    return
}

. (Join-Path $winSetupDataDir 'setup.ps1')
