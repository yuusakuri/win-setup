$process = $null
for ($i = 0; $i -lt 60; $i++) {
    $process = Get-Process -Name 'Windows10UpgraderApp' -ErrorAction Ignore
    if ($process) {
        $process | Stop-Process -Force
        break
    }
    Start-Sleep -Seconds 1
}

scoop uninstall 'Ash258/Windows10UpdateAssistant'

pswindowsupdate\Install-WindowsUpdate -WindowsUpdate -AcceptAll -IgnoreReboot

$taskName = 'win-setup_after-windows-upgrade'
Get-ScheduledTask -ErrorAction Ignore |
Where-Object TaskName -EQ $taskName |
Unregister-ScheduledTask -Confirm:$false
$null = Get-ScheduledTask -ErrorAction Ignore
