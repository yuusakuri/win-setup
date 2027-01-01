function Optimize-WSPowerShellProfile {
    <#
        .SYNOPSIS
        The contents of your Powershell profile are combined into a single Powershell script. It runs for all installed PowerShell editions.

        .DESCRIPTION
        This script file is commonly loaded by the Powershell profile `$Profile.CurrentUserAllHosts` for each edition. It also adds the recommended scripts to the commonly loaded script file.

        .EXAMPLE

    #>
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter(Mandatory,
            Position = 0,
            ParameterSetName = 'LiteralPath',
            ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]
        $CommonProfilePath,

        [string[]]
        $ContentToAdd,

        [string[]]
        $ImportModuleNamesInEnvPSModulePath,

        [switch]
        $OpenProfile
    )

    function Get-PowerShellProfile {
        [CmdletBinding()]
        param (
            [Parameter(Mandatory,
                Position = 0,
                ValueFromPipelineByPropertyName)]
            [ValidateNotNullOrEmpty()]
            [string[]]
            $PowerShellPath,

            [ValidateSet('AllUsersAllHosts', 'AllUsersCurrentHost', 'CurrentUserAllHosts', 'CurrentUserCurrentHost')]
            [ValidateNotNullOrEmpty()]
            [string[]]
            $ProfileScope = @('CurrentUserAllHosts', 'CurrentUserCurrentHost')
        )

        $profiles = @()

        foreach ($aPowershellPath in $PowerShellPath) {
            foreach ($aProfileScope in $ProfileScope) {
                $aProfilePath = & $aPowershellPath -NoLogo -NoProfile -Command "`$profile.$aProfileScope"

                $aProfileContents = @()
                if ((Test-Path -LiteralPath $aProfilePath)) {
                    $aProfileContents += Get-Content -LiteralPath $aProfilePath
                }

                if ([String]::IsNullOrWhiteSpace($aProfileContents)) {
                    $aProfileContents = @()
                }

                $profiles += [PSCustomObject]@{
                    profilePath     = $aProfilePath
                    profileContents = $aProfileContents
                    profileScope    = $aProfileScope
                    powershellPath  = $aPowershellPath
                }
            }
        }

        return $profiles
    }

    $powershellPaths = @()
    $powershellPaths += PSWinUtil\Find-Path -Name ('powershell.exe', 'pwsh.exe') -Program -Strict
    if (!$powershellPaths) {
        Write-Error "Cannot find PowerShell path."
        return
    }

    $CommonProfilePath = PSWinUtil\ConvertTo-FullPath -LiteralPath $CommonProfilePath -DirectoryToCreate 'Base', 'Parent'

    try {
        $profiles = @()
        $profiles += Get-PowerShellProfile -PowerShellPath $powershellPaths -ProfileScope @('CurrentUserAllHosts', 'CurrentUserCurrentHost') -ErrorAction Stop

        $currentCommonProfileContents = @()
        if ((Test-Path -LiteralPath $CommonProfilePath)) {
            $currentCommonProfileContents += Get-Content -LiteralPath $CommonProfilePath -ErrorAction Stop
        }
    }
    catch {
        Write-Error $_
        return
    }

    $commonProfileContents = New-Object System.Collections.ArrayList
    $stringsDeleteFromProfileContent = New-Object System.Collections.ArrayList

    $scriptToLoadCommonProfile = @{
        regex    = '^\s*\.?\s*\$commonProfilePath.*$'
        contents = @(
            "`$commonProfilePath = '$CommonProfilePath'"
            ". `$commonProfilePath"
        )
    }

    if (![String]::IsNullOrWhiteSpace($currentCommonProfileContents)) {
        # Add current common profile content to new common profile content
        $commonProfileContents.AddRange($currentCommonProfileContents)
    }

    foreach ($aProfile in $profiles) {
        # Combine the contents of all PowerShell Profiles.
        [string[]]$aProfileContents = $aProfile.profileContents |
        Where-Object { !($_ -match $scriptToLoadCommonProfile.regex) }

        if (![String]::IsNullOrWhiteSpace($aProfileContents)) {
            $pathComment = "# Source PowerShell Profile path: '{0}'" -f $aProfile.profilePath

            $commonProfileContents.Add($pathComment) | Out-Null
            $stringsDeleteFromProfileContent.Add($pathComment) | Out-Null

            $commonProfileContents.AddRange($aProfileContents)
        }
    }

    $commonScripts = @(
        @{
            regex    = '\$OutputEncoding'
            contents = 'try { $OutputEncoding = [console]::InputEncoding = [console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false) } catch { Write-Host $_ }'
            index    = $null
        }
        @{
            regex    = '\\\\wsl\$\\Ubuntu'
            contents = '$env:Ubuntu = "\\wsl$\Ubuntu-20.04\"'
            index    = $null
        }
        @{
            regex    = "chocolateyProfile"
            contents = """`$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"" | Where-Object { Test-Path `$_ } | Import-Module"
            index    = $null
        }
        @{
            regex    = "Scoop-Completion"
            contents = "Join-Path `$env:SCOOP -ChildPath 'apps\scoop\current\supporting\completion\Scoop-Completion.psd1' | Where-Object { Test-Path -LiteralPath `$_ } | Import-Module"
            index    = $null
        }
    )

    if ($ImportModuleNamesInEnvPSModulePath) {
        $commonScripts += @{
            regex    = "\`$env:PSModulePath"
            contents = @(
                "`$ImportModuleNamesInEnvPSModulePath = @("
                ($ImportModuleNamesInEnvPSModulePath | ForEach-Object { '    ''{0}''' -f $_ })
                ")"
                "`$env:PSModulePath -split ';' | Where-Object { Test-Path `$_ } | Get-ChildItem | Where-Object { `$_.Name -in `$ImportModuleNamesInEnvPSModulePath } | Import-Module"
            )
            index    = $null
        }
    }

    # Add common script to new common profile content
    foreach ($aCommonScript in $commonScripts) {
        if (($commonProfileContents -match $aCommonScript.regex)) {
            continue
        }

        if ($null -eq $aCommonScript.index) {
            $commonProfileContents.Add($aCommonScript.contents) | Out-Null
        }
        else {
            $commonProfileContents.Insert($aCommonScript.index, $aCommonScript.contents)
        }
    }

    if ($ContentToAdd) {
        # Add specified script to new common profile content
        $commonProfileContents.AddRange($ContentToAdd)
    }

    if ($commonProfileContents) {
        $commonProfileParentPath = Split-Path $CommonProfilePath -Parent
        if (!$commonProfileParentPath) {
            Write-Error "Unable to determine the parent directory of Script '$CommonProfilePath' loaded in the PowerShell profile."
            return
        }
        if (!(PSWinUtil\Test-PathProperty -LiteralPath $commonProfileParentPath -PSProvider FileSystem -PathType Container)) {
            New-Item -Path $commonProfileParentPath -ItemType 'Directory' -Force | Out-String | Write-Verbose
            if (!(PSWinUtil\Test-PathProperty -LiteralPath $commonProfileParentPath -PSProvider FileSystem -PathType Container)) {
                return
            }
        }
        if (!($CommonProfilePath -match '\.ps1$')) {
            Write-Error "The filename extension for Script '$CommonProfilePath' loaded by the PowerShell profile is invalid."
            return
        }

        try {
            # Write common profile content
            if ($PSCmdlet.ShouldProcess($CommonProfilePath, ((@('Write the following content.') + @($commonProfileContents)) -join [System.Environment]::NewLine))) {
                [System.IO.File]::WriteAllLines($CommonProfilePath, [string[]]$commonProfileContents, [System.Text.UTF8Encoding]::new($true))
            }

            if ($OpenProfile) {
                # Open the new common profile in PowerShell ISE, edit and save.
                Write-Host 'Edit and save the common script for loading in `$PROFILE.CurrentUserAllHosts` in `powershell.exe` and `pwsh.exe`.'
                Start-Process powershell_ise.exe $CommonProfilePath -Wait

                $commonProfileContents.Clear()
                Write-Output $CommonProfilePath |
                Where-Object { Test-Path -LiteralPath $_ } |
                Get-Content -LiteralPath $CommonProfilePath |
                ForEach-Object {
                    $commonProfileContents.Add($_) | Out-Null
                }
            }
        }
        catch {
            Write-Error $_
        }
    }

    if ($commonProfileContents) {
        # Remove last line breaks
        while ($commonProfileContents.Count -ne 0) {
            if ($commonProfileContents[$commonProfileContents.Count - 1] -ne '') {
                break
            }
            $commonProfileContents.RemoveAt(($commonProfileContents.Count - 1))
        }

        # Remove the comment out that indicates the source of the added script
        $stringsDeleteFromProfileContent | ForEach-Object {
            if (($commonProfileContents.Contains($_))) {
                $commonProfileContents.Remove($_)
            }
        }
    }

    foreach ($aProfile in $profiles) {
        if ($aProfile.profileScope -eq 'CurrentUserAllHosts') {
            $aProfileParentPath = Split-Path $aProfile.profilePath -Parent
            if (!(PSWinUtil\Test-PathProperty -LiteralPath $aProfileParentPath -PSProvider FileSystem -PathType Container)) {
                New-Item -Path $aProfileParentPath -ItemType 'Directory' -Force | Out-String | Write-Verbose
                if (!(PSWinUtil\Test-PathProperty -LiteralPath $aProfileParentPath -PSProvider FileSystem -PathType Container)) {
                    return
                }
            }

            try {
                if ($PSCmdlet.ShouldProcess($aProfile.profilePath, ((@('Write the following content.') + @($scriptToLoadCommonProfile.contents)) -join [System.Environment]::NewLine))) {
                    [System.IO.File]::WriteAllLines($aProfile.profilePath, [string[]]$scriptToLoadCommonProfile.contents, [System.Text.UTF8Encoding]::new($true))
                }
            }
            catch {
                Write-Error $_
            }
        }
        elseif ($aProfile.profileScope -eq 'CurrentUserCurrentHost') {
            try {
                if ((Test-Path -LiteralPath $aProfile.profilePath)) {
                    if ($PSCmdlet.ShouldProcess($aProfile.profilePath, 'Empty the contents.')) {
                        [System.IO.File]::WriteAllText($aProfile.profilePath, '', [System.Text.UTF8Encoding]::new($true))
                    }
                }
            }
            catch {
                Write-Error $_
            }
        }
    }
}
