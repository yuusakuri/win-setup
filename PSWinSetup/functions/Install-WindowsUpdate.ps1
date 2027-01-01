function Install-WSWindowsUpdate {
    [CmdletBinding(SupportsShouldProcess)]
    param (
        # Specifies update types. 'QualityUpdate', 'FeatureUpdate'
        [Parameter(Position = 0,
            ValueFromPipeline,
            ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('QualityUpdate', 'FeatureUpdate')]
        [string[]]
        $UpdateType
    )

    if (!(Carbon\Assert-CAdminPrivilege)) {
        return
    }

    if (!(Get-Command -Name 'pswindowsupdate\Install-WindowsUpdate' -ErrorAction Ignore)) {
        PSWinUtil\Install-PackageAndPackageManager `
            -PSModule 'PSWindowsUpdate'
    }

    if ('FeatureUpdate' -in $UpdateType) {
        if (!(Test-NewWindowsFeatureUpdate)) {
            Write-Verbose 'There are no new feature updates.'
        }
        else {
            # Windows10UpdateAssistant ignores the options `/NoReboot /NoRestart`.
            scoop install 'Ash258/Windows10UpdateAssistant' --force

            'Windows10UpdateAssistant\current\UpdateAssistant.exe' |
            PSWinUtil\Find-Path -Name { $_ } -Strict -Program |
            Select-Object -First 1 |
            ForEach-Object {
                # /quietinstall /copylogs $tempDirPath
                Start-Process -FilePath $_ -ArgumentList '/skipeula /auto upgrade'
            }

            $taskName = 'win-setup_after-windows-upgrade'
            $scriptPath = Join-Path $psWinSetupTaskDir "after-windows-upgrade.ps1"
            $trigger = New-ScheduledTaskTrigger `
                -AtLogOn
            $action = New-ScheduledTaskAction `
                -Execute 'powershell.exe' `
                -Argument ('-NoLogo -ExecutionPolicy Bypass -File "{0}"' -f $scriptPath)
            $principal = New-ScheduledTaskPrincipal `
                -UserId "NT AUTHORITY\SYSTEM" `
                -LogonType ServiceAccount
            $task = New-ScheduledTask `
                -Principal $principal `
                -Action $action `
                -Trigger $trigger
            $task | Register-ScheduledTask -TaskName $taskName -Force | Out-Null
        }
    }

    if ('QualityUpdate' -in $UpdateType) {
        pswindowsupdate\Install-WindowsUpdate -WindowsUpdate -AcceptAll -IgnoreReboot
    }
}
