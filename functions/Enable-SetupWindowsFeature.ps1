function Enable-SetupWindowsFeature {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    $feature = Get-WindowsOptionalFeature -Online -FeatureName $Name
    if ($null -eq $feature) {
        # Windows Home has neither Hyper-V nor Windows Sandbox.
        Write-Warning "$Name is not available in this edition of Windows."
    } elseif ($feature.State -notin 'Enabled', 'EnablePending') {
        Enable-WindowsOptionalFeature -Online -FeatureName $Name -All -NoRestart -WarningAction SilentlyContinue | Out-Null
    }
}
