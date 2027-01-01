# Runs every step even if one fails, then reports the failed steps, so one broken package does not block the rest.
function Invoke-SetupStep {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,

        [Parameter(Mandatory = $true)]
        [scriptblock[]]$Step,

        [switch]$RequireAdministrator
    )

    if ($RequireAdministrator -and -not $WhatIfPreference -and -not (Test-SetupAdministrator)) {
        throw "Run $Name in an elevated Windows PowerShell window."
    }

    # winget exit codes that mean the package is already installed and current.
    $wingetCurrentExitCodes = @(-1978335189, -1978335135)
    $failures = [System.Collections.Generic.List[string]]::new()
    for ($i = 0; $i -lt $Step.Count; $i++) {
        $label = $Step[$i].ToString().Trim()
        if (-not $PSCmdlet.ShouldProcess($label, $Name)) {
            continue
        }

        Write-Host "[$Name $($i + 1)/$($Step.Count)] $label" -ForegroundColor Cyan
        $stepErrors = [System.Collections.Generic.List[object]]::new()
        try {
            & $Step[$i] 2>&1 | ForEach-Object {
                if ($_ -is [System.Management.Automation.ErrorRecord]) {
                    $stepErrors.Add($_)
                } else {
                    $_ | Out-Host
                }
            }
        } catch {
            $stepErrors.Add($_)
        }

        foreach ($stepError in $stepErrors) {
            $exitCode = $null
            if ($null -ne $stepError.TargetObject -and $stepError.TargetObject.PSObject.Properties['ExitCode']) {
                $exitCode = $stepError.TargetObject.ExitCode
            }
            if ($wingetCurrentExitCodes -contains $exitCode) {
                Write-Host 'Already installed.'
                continue
            }
            Write-Warning "$label : $stepError"
            $failures.Add("$label : $stepError")
        }

        # Later steps use the commands that this step installed.
        Update-WUProcessEnvironment
    }

    if ($failures.Count -gt 0) {
        throw "$Name finished with $($failures.Count) failure(s). Fix the cause and run it again.`n$($failures -join "`n")"
    }
}
