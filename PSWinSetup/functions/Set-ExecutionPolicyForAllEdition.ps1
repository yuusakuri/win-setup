function Set-WSExecutionPolicyForAllEdition {
    <#
        .SYNOPSIS
        Sets the PowerShell execution policies for Windows computers. It runs for all installed PowerShell editions.

        .DESCRIPTION
        This function is a wrapper for `Microsoft.PowerShell.Security\Set-ExecutionPolicy`.

        .OUTPUTS
        None

        .EXAMPLE


        .LINK
        Set-ExecutionPolicy
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter(Mandatory,
            Position = 0,
            ValueFromPipeline,
            ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Microsoft.PowerShell.ExecutionPolicy]
        $ExecutionPolicy,

        [ValidateNotNullOrEmpty()]
        [Microsoft.PowerShell.ExecutionPolicyScope[]]
        $Scope = 'Process',

        [switch]
        $Force,

        [string[]]
        $PowerShellPath = (PSWinUtil\Find-Path -Name ('powershell.exe', 'pwsh.exe') -Program -Strict | Where-Object { (Get-Process -Id $PID).Path -ne $_ })
    )

    foreach ($aScope in $Scope) {
        Set-ExecutionPolicy -ExecutionPolicy $ExecutionPolicy -Scope $aScope -Force:$Force

        if ($aScope -eq 'Process' -or !$PowerShellPath) {
            continue
        }

        $powershellArgStr = '-NoLogo -NoProfile -ExecutionPolicy Bypass'
        $powershellArgStr = "$powershellArgStr -Command Set-ExecutionPolicy -ExecutionPolicy ""$ExecutionPolicy"" -Scope ""$aScope"" -Force:`$$Force"

        foreach ($aPowershellPath in $PowerShellPath) {
            if (!(PSWinUtil\Assert-PathProperty -LiteralPath $aPowershellPath -PSProvider FileSystem -PathType Leaf)) {
                continue
            }

            Start-Process -FilePath $aPowershellPath -ArgumentList $powershellArgStr -WindowStyle Hidden
        }
    }
}
