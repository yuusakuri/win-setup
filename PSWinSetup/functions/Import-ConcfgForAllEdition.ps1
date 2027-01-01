function Import-WSConcfg {
    <#
        .SYNOPSIS
        Set PowerShell and cmd colors using concfg. It runs for all installed PowerShell editions.

        .DESCRIPTION


        .EXAMPLE
        Import-WSConcfg -Source 'https://raw.githubusercontent.com/lukesampson/concfg/master/presets/solarized-light.json'
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param (
        # Specifies a source (preset or path or url) that is concfg console settings.
        [Parameter(Mandatory,
            Position = 0,
            ValueFromPipeline,
            ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]
        $Source
    )

    $powershellPaths = @()
    $powershellPaths += PSWinUtil\Find-Path -Name ('powershell.exe', 'pwsh.exe') -Program -Strict
    if (!$powershellPaths) {
        Write-Error "Cannot find PowerShell path."
        return
    }

    Write-Host 'Launch PowerShell to apply the theme changes.'
    $powershellPaths | ForEach-Object {
        & $_ -NoProfile -NoLogo -Command "concfg import $Source -y"
    } | Out-Null
}
