# Windows settings, bundled app removal, Windows features, basic tools, and Windows Update.
function Invoke-Setup {
    Invoke-SetupStep -Name 'Setup' -RequireAdministrator -Step @(
        # File Explorer and taskbar
        { Set-WUExplorerHiddenFiles -Show $true }
        { Set-WUExplorerFileExtensions -Show $true }
        { Set-WUTaskbarSearchMode -Mode Icon }
        { Disable-WUWidgets }

        # Privacy and suggestions
        { Set-WUAdvertisingIdMode -Mode Disabled }
        { Disable-WUAppLaunchTracking }
        { Disable-WUAppSuggestions }
        { Disable-WUDeviceSetupSuggestions }
        { Disable-WUEdgeFirstRunExperience }
        { Disable-WUWebsiteAccessToLanguageList }
        { Disable-WUWindowsMediaPlayerFirstUseDialogBoxes }
        { Set-WURegistryProperty -Path 'Registry::HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Explorer' -Name 'DisableSearchBoxSuggestions' -Value 1 -Type DWord } # Web search in Start

        # Lock screen, notifications, and sounds
        { Disable-WULockScreen }
        { Disable-WULockWorkstation }
        { Disable-WUWindowsSecurityAllNotifications }
        { Disable-WUWindowsSecurityNonCriticalNotifications }
        { Set-WUWindowsUpdateNotificationLevel -Level None }
        { Set-WURegistryProperty -Path 'Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -Name 'NoAutoRebootWithLoggedOnUsers' -Value 1 -Type DWord } # Automatic restart
        { Disable-SetupSystemSound }

        # System
        { Enable-WULongPaths }
        { Set-WUKeyboardRemapping -SourceScanCode 0x3A -DestinationScanCode 0x1D } # Caps Lock to left Ctrl
        { Remove-SetupAppxPackage } # config/appx.json
        { Enable-SetupWindowsFeature -Name 'Containers-DisposableClientVM' } # Windows Sandbox
        { Enable-SetupWindowsFeature -Name 'Microsoft-Hyper-V-All' }
        { Invoke-WUNativeCommand -Command 'wsl.exe' -ArgumentList '--install', '--no-launch' -ErrorAction Stop | Out-Null }

        # Basic tools
        { Install-WUGit }
        { Install-WUPowerShell }
        { Install-WU7Zip }
        { Install-WUPython }
        { Install-WUNodeJs }
        { Install-WUVisualStudioCode }

        # Updates run last because they can require a restart.
        { Install-WUWindowsUpdate -UpdateType QualityUpdate -Confirm:$false }
        { Install-WUWindowsUpdate -UpdateType FeatureUpdate -Confirm:$false }
    )
}
