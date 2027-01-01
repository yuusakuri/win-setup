function Disable-SetupSystemSound {
    Set-ItemProperty -LiteralPath 'HKCU:\AppEvents\Schemes' -Name '(Default)' -Value '.None'
    Get-ChildItem -Path 'HKCU:\AppEvents\Schemes\Apps\*\*\.Current' -ErrorAction Ignore |
        ForEach-Object { Set-ItemProperty -LiteralPath $_.PSPath -Name '(Default)' -Value '' }
}
