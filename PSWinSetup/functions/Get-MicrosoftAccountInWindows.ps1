function Get-WSMicrosoftAccountInWindows {
    <#
        .SYNOPSIS
        Get a registered ms account.

        .DESCRIPTION
        Get a registered ms account from registry 'HKEY_USERS\.DEFAULT\Software\Microsoft\IdentityCRL\StoredIdentities'.

        `Settings` > `Accounts` > `Your email and accounts` > `Accounts used by other apps`

        .OUTPUTS
        Microsoft.Win32.RegistryKey
        Returns the RegistryKey object for the registered account.

        .EXAMPLE
        Get-WSMicrosoftAccountInWindows
    #>
    [CmdletBinding()]
    param (
    )

    $msAccountRegKeyName = 'HKEY_USERS\.DEFAULT\Software\Microsoft\IdentityCRL\StoredIdentities'
    $msAccountRegPath = PSWinUtil\Join-PSProvider -InputObject $msAccountRegKeyName -PSProvider Registry

    if (!(Test-Path -LiteralPath $msAccountRegPath)) {
        return
    }

    $msAccounts = Get-ChildItem -LiteralPath $msAccountRegPath

    return $msAccounts
}
