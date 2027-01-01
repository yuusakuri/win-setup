function Set-WSKeyboardScanCodeMap {
    <#
        .SYNOPSIS
        Remap or Disable keyboard keys by editing the registry Scancode Map.

        .DESCRIPTION
        A reboot is required to apply the key remap.

        .OUTPUTS
        None

        .EXAMPLE
        Set-WSKeyboardScanCodeMap -ScanCodeBeforeChange '3a,00' -ScanCodeAfterChange '1d,00' -Verbose

        New Hexadecimal Scancode Map: '00 00 00 00 00 00 00 00 02 00 00 00 1D 00 3A 00 00 00 00 00'
        Remap Caps Lock key to L CTRL key.

        .EXAMPLE
        Set-WSKeyboardScanCodeMap -ScanCodeBeforeChange '3a,00' -ScanCodeAfterChange '1d,00' -Verbose
        Set-WSKeyboardScanCodeMap -ScanCodeBeforeChange '3a,00' -ScanCodeAfterChange '1d,00' -Verbose

        New Hexadecimal Scancode Map: '00 00 00 00 00 00 00 00 02 00 00 00 1D 00 3A 00 00 00 00 00'
        The result is the same no matter how many times you run the same code.

        .EXAMPLE
        Set-WSKeyboardScanCodeMap -ScanCodeBeforeChange '3a,00' -ScanCodeAfterChange '1d,00' -Verbose
        Set-WSKeyboardScanCodeMap -ScanCodeBeforeChange 'e0,5b' -ScanCodeAfterChange '00,00' -Verbose

        New Hexadecimal Scancode Map: '00 00 00 00 00 00 00 00 03 00 00 00 1D 00 3A 00 00 00 E0 5B 00 00 00 00'
        Remap Caps Lock key to L CTRL key and Delete L Win key.

        .EXAMPLE
        Set-WSKeyboardScanCodeMap -ScanCodeBeforeChange '3a,00' -ScanCodeAfterChange '00,00' -Reset -Verbose

        New Hexadecimal Scancode Map: '00 00 00 00 00 00 00 00 02 00 00 00 00 00 3A 00 00 00 00 00'
        Reset Scan Code Map and Delete Caps Lock key.
    #>
    [CmdletBinding(SupportsShouldProcess,
        DefaultParameterSetName = 'ScanCode')]
    param (
        # Specifies original scan code of the key to change. Specifies two 2-digit hexadecimal values ​​separated by spaces ( ) or commas (,) or hyphen (-) or underscore (_).
        [Parameter(Mandatory,
            ParameterSetName = 'ScanCode',
            ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]
        $ScanCodeBeforeChange,

        # Specifies the scan code to be assigned to the key specified in param `ScanCodeBeforeChange`. Specifies two 2-digit hexadecimal values ​​separated by spaces ( ) or commas (,) or hyphen (-) or underscore (_). The default value is `00,00` which disables the key specified in parameter `ScanCodeBeforeChange`.
        [Parameter(ParameterSetName = 'ScanCode',
            ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]
        $ScanCodeAfterChange = '00,00',

        # Reset the scan code map before changing the scan code map.
        [Parameter(ParameterSetName = 'ResetOnly')]
        [Parameter(ParameterSetName = 'ScanCode')]
        [switch]
        $Reset
    )

    # [Keyboard-internal scancodes](https://www.scs.stanford.edu/10wi-cs140/pintos/specs/kbd/scancodes-9.html)
    # [Where to find windows keyboard scancode registry information?](https://superuser.com/questions/550679/where-to-find-windows-keyboard-scancode-registry-information)
    # [Keyboard Scan Code Specification](https://download.microsoft.com/download/1/6/1/161ba512-40e2-4cc9-843a-923143f3456c/scancode.doc)
    # [WINDOWS REGISTRY KEYBOARD SCANCODE MAP](https://learnitstepbystep.blogspot.com/2019/11/windows-registry-keyboard-scancode-map.html)
    function ConvertTo-SplitScanCode {
        param (
            [string]
            $ScanCode
        )

        $delimiterRegex = ',|\s|-|_'

        if (!($ScanCode -match ('^[\dA-F]{{2}}({0})[\dA-F]{{2}}$' -f $delimiterRegex))) {
            Write-Error "Scan code '$ScanCode' is unsupported format."
            return
        }

        $ScanCode -split $delimiterRegex
    }

    $registryKeyNameForKeyboardLayout = 'HKLM\System\CurrentControlSet\Control\Keyboard Layout'
    $registryPathForKeyboardLayout = PSWinUtil\Join-PSProvider -InputObject $registryKeyNameForKeyboardLayout -PSProvider Registry

    $currentScanCodeMap = @()
    $currentScanCodeMap += $registryPathForKeyboardLayout |
    Where-Object { Test-Path -LiteralPath $_ } |
    Get-ItemProperty -LiteralPath { $_ } |
    Where-Object {
        if ( $_ | Get-Member -MemberType Properties | Where-Object { $_.Name -eq 'Scancode Map' } ) {
            if ($Reset) {
                Remove-ItemProperty -LiteralPath $registryPathForKeyboardLayout -Name 'Scancode Map'
                return $false
            }
            else {
                return $true
            }
        }
    } |
    Select-Object -ExpandProperty 'Scancode Map' |
    ForEach-Object { "{0:X2}" -f $_ }

    if ($PSCmdlet.ParameterSetName -eq 'ResetOnly') {
        return
    }

    if (!$currentScanCodeMap) {
        $currentScanCodeMap += @(
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
            '00'
        )
    }

    $versionBlock = $currentScanCodeMap[0..3]
    $flagsBlock = $currentScanCodeMap[4..7]
    $numberOfEntriesBlock = $currentScanCodeMap[8..11]
    $keyValueBlock = @()
    if ($currentScanCodeMap.Count -gt 16) {
        $keyValueBlock += $currentScanCodeMap[12..($currentScanCodeMap.Count - 5)]
    }
    $nullEntryBlock = $currentScanCodeMap[($currentScanCodeMap.Count - 4)..($currentScanCodeMap.Count - 1)]

    $splitScanCodes = @{}
    foreach ($aScanCodeVarName in 'ScanCodeAfterChange', 'ScanCodeBeforeChange') {
        $aScanCodeVarValue = Get-Variable -Name $aScanCodeVarName -ValueOnly

        $aSplitScanCode = $null
        $aSplitScanCode = ConvertTo-SplitScanCode -ScanCode $aScanCodeVarValue
        if (!$aSplitScanCode) {
            return
        }

        $splitScanCodes += @{
            ($aScanCodeVarName -replace 'ScanCode') = $aSplitScanCode.ToUpper()
        }
    }

    $isScanCodeBeforeChangeEmpty = !(Compare-Object -ReferenceObject $splitScanCodes.BeforeChange -DifferenceObject @('00', '00'))
    if ($isScanCodeBeforeChangeEmpty) {
        Write-Error "ScanCodeBeforeChange '$ScanCodeBeforeChange' is invalid."
        return
    }

    $isDuplicated = $false
    for ($i = 2; $i -lt $keyValueBlock.Count; $i += 4) {
        # Search duplicate ScanCodeBeforeChange
        $isDuplicated = $keyValueBlock[$i] -eq $splitScanCodes.BeforeChange[0] -and $keyValueBlock[($i + 1)] -eq $splitScanCodes.BeforeChange[1]
        if ($isDuplicated) {
            # Overwrite ScanCodeAfterChange
            $keyValueBlock[($i - 2)] = $splitScanCodes.AfterChange[0]
            $keyValueBlock[($i - 1)] = $splitScanCodes.AfterChange[1]
            break
        }
    }
    if (!$isDuplicated) {
        $keyValueBlock += $splitScanCodes.AfterChange + $splitScanCodes.BeforeChange
    }

    $numberOfEntriesBlock[0] = "{0:X2}" -f (($keyValueBlock.Count / 4) + 1)

    $newScanCodeMap = $versionBlock + $flagsBlock + $numberOfEntriesBlock + $keyValueBlock + $nullEntryBlock

    Write-Verbose "New Hexadecimal Scancode Map: '$newScanCodeMap'"
    Set-CRegistryKeyValue -Path $registryPathForKeyboardLayout -Name "Scancode Map" -Binary ([byte[]]($newScanCodeMap | ForEach-Object { "0x$_" })) -Verbose:$false
}
