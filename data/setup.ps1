if ($StartPosition -eq 1) {
    <#========== Environment Variables ==========#>
    if ($winSetupConfig.EnvironmentVariableManifests) {
        PSWinUtil\Set-EnvironmentVariable -InputObject $winSetupConfig.EnvironmentVariableManifests
    }

    <#========== File or Folder ==========#>
    if ($winSetupConfig.PathsToRemoveHiddenAttributes) {
        # Remove the hidden attributes
        Write-Host ((@("Remove the hidden attributes of the following paths:") + @($winSetupConfig.PathsToRemoveHiddenAttributes)) -join [System.Environment]::NewLine)

        # Remove hidden attributes of some folders
        $winSetupConfig.PathsToRemoveHiddenAttributes |
        Where-Object { $_ } |
        Where-Object { Test-Path -LiteralPath $_ } |
        Get-Item -LiteralPath { $_ } -Force |
        Where-Object { $_.Attributes -match 'Hidden' } |
        ForEach-Object { $_.Attributes -= 'Hidden' }
    }

    <#========== Package Managers and Packages ==========#>
    PSWinUtil\Install-PackageAndPackageManager `
        -ScoopRepository $winSetupConfig.ScoopRepository `
        -PackageManagerToInstall $winSetupConfig.PackageManagerToInstallForNoAdmin `
        -SkipIntegrityVerification:$(!$winSetupConfig.IntegrityVerificationForPackageManager) `
        -Confirm:$winSetupConfig.ConfirmForPackageManager

    ### Scoop ###

    if ($winSetupConfig.ScoopShovelShim) {
        $shovelCmdExists = Get-Command -Name 'shovel' -ErrorAction Ignore
        $isShovelInstalled = (scoop config SCOOP_REPO) -eq 'https://github.com/Ash258/Scoop-Core'
        if ($winSetupConfig.ScoopShovelShim -eq 'Enable') {
            if ($isShovelInstalled -and !$shovelCmdExists) {
                Join-Path $env:SCOOP 'shims' |
                Get-ChildItem -LiteralPath { $_ } -Filter 'scoop.*' |
                Copy-Item -Destination {
                    Join-Path $_.Directory.FullName (($_.BaseName -replace 'scoop', 'shovel') + $_.Extension)
                }
            }
        }
        elseif ($winSetupConfig.ScoopShovelShim -eq 'Disable') {
            if ($shovelCmdExists) {
                Join-Path $env:SCOOP 'shims' |
                Get-ChildItem -LiteralPath { $_ } -Filter 'shovel.*' |
                Remove-Item -LiteralPath { $_ } -Force
            }
        }
    }

    ### PackageManagement ###
    if ($winSetupConfig.TrustedPackageProviders) {
        Get-PackageSource |
        Where-Object ProviderName -In $winSetupConfig.TrustedPackageProviders |
        Where-Object IsTrusted -EQ $false |
        ForEach-Object { $_ | Set-PackageSource -Trusted -Force } |
        Out-String | Write-Verbose
    }

    if ($winSetupConfig.FixPublishModule) {
        $nugetExePath = "$env:LOCALAPPDATA\Microsoft\Windows\PowerShell\PowerShellGet\NuGet.exe"
        $latestNugetExeUrl = 'https://dist.nuget.org/win-x86-commandline/latest/nuget.exe'

        if (!(Test-Path -LiteralPath $nugetExePath -PathType Leaf)) {
            (New-Object System.Net.WebClient).DownloadFile($latestNugetExeUrl, $nugetExePath)
        }
    }

    PSWinUtil\Install-PackageAndPackageManager `
        -ScoopAppName $winSetupConfig.PackagesToInstall.ScoopAppName `
        -ScoopBucket $winSetupConfig.PackagesToInstall.ScoopBucket `
        -PSModuleName $winSetupConfig.PackagesToInstall.PSModuleName `
        -NuGetPackageName $winSetupConfig.PackagesToInstall.NuGetPackageName `
        -PipPackageName $winSetupConfig.PackagesToInstall.PipPackageName `
        -ComposerPackageName $winSetupConfig.PackagesToInstall.ComposerPackageName `
        -SkipIntegrityVerification:$(!$winSetupConfig.IntegrityVerificationForPackageManager) `
        -Confirm:$winSetupConfig.ConfirmForPackageManager

    <#========== Shell ==========#>
    if ($winSetupConfig.ExecutionPolicy.CurrentUser) {
        PSWinSetup\Set-ExecutionPolicyForAllEdition -ExecutionPolicy $winSetupConfig.ExecutionPolicy.CurrentUser -Scope CurrentUser -Force -ErrorAction Ignore
    }
    if ($winSetupConfig.ExecutionPolicy.LocalMachine -and !$NoAdmin) {
        PSWinSetup\Set-ExecutionPolicyForAllEdition -ExecutionPolicy $winSetupConfig.ExecutionPolicy.LocalMachine -Scope LocalMachine -Force -ErrorAction Ignore
    }

    if ($winSetupConfig.OptimizePowerShellProfile) {
        # Optimize PowerShell Profiles
        $argsOfOptimizePowerShellProfile = @{}
        if ($winSetupConfig.ImportModuleNamesInEnvPSModulePath) {
            $argsOfOptimizePowerShellProfile += @{
                ImportModuleNamesInEnvPSModulePath = $winSetupConfig.ImportModuleNamesInEnvPSModulePath
            }
        }

        PSWinSetup\Optimize-PowerShellProfile -CommonProfilePath $winSetupConfig.CommonPowerShellProfilePath -OpenProfile @argsOfOptimizePowerShellProfile
    }

    if ($winSetupConfig.ConcfgSettingSource) {
        # Set PowerShell and Command Prompt colors using concfg.
        PSWinSetup\Import-Concfg -Source $winSetupConfig.ConcfgSettingSource
    }

    if (!$NoAdmin) {
        <#========== OS ==========#>
        if ($winSetupConfig.OpenSettingsAppEmailAndAccounts) {
            # Prompt to Login to Microsoft account
            Start-Process "ms-settings:emailandaccounts"
        }

        if ($winSetupConfig.InstallWindowsFeatureUpdate) {
            # Install Windows feature update
            PSWinSetup\Install-WindowsUpdate -Type 'FeatureUpdate'
        }

        if ($winSetupConfig.InstallWindowsQualityUpdate) {
            # Install Windows quality update
            PSWinSetup\Install-WindowsUpdate -Type 'QualityUpdate'
        }

        # ScheduledTask
        Register-WinSetupTask -StartPosition ($StartPosition + 1) -NoAdmin:$NoAdmin
    }
}
if ($StartPosition -eq 2) {
    if (!$NoAdmin) {
        <#========== Package Managers and Packages ==========#>
        PSWinUtil\Install-PackageAndPackageManager `
            -ChocolateyPackageName $winSetupConfig.PackagesToInstall.ChocolateyPackageName `
            -PackageManagerToInstall $winSetupConfig.PackageManagerToInstallForAdmin `
            -SkipIntegrityVerification:$(!$winSetupConfig.IntegrityVerificationForPackageManager) `
            -Confirm:$winSetupConfig.ConfirmForPackageManager

        if ($winSetupConfig.PackagesToUnInstall.AppxPackage) {
            # Remove the app packages (.appx)
            Get-AppxPackage |
            Where-Object {
                $aAppxPackage = $_

                $winSetupConfig.PackagesToUnInstall.AppxPackage | Where-Object { $aAppxPackage.Name -like $_ }
            } |
            Remove-AppxPackage
        }

        ### Chocolatey ###
        if ($winSetupConfig.ConfirmForPackageManager -eq $true) {
            choco feature enable -n allowGlobalConfirmation
        }
        elseif ($winSetupConfig.ConfirmForPackageManager -eq $false) {
            choco feature disable -n allowGlobalConfirmation
        }

        if ($winSetupConfig.IntegrityVerificationForPackageManager -eq $true) {
            choco feature enable -n checksumFiles
        }
        elseif ($winSetupConfig.IntegrityVerificationForPackageManager -eq $false) {
            choco feature disable -n checksumFiles
        }

        <#========== Hardware ==========#>
        if ($winSetupConfig.SetMonitorToHighestQuality) {
            PSWinUtil\Set-Monitor -HighestQuality
        }

        if ($winSetupConfig.KeyboardScanCodesToRemap) {
            PSWinSetup\Set-KeyboardScanCodeMap -Reset
            foreach ($aKeybordScanCodes in $winSetupConfig.KeyboardScanCodesToRemap) {
                PSWinSetup\Set-KeyboardScanCodeMap -ScanCodeBeforeChange $aKeybordScanCodes.Before -ScanCodeAfterChange $aKeybordScanCodes.After
            }
        }

        if ($winSetupConfig.LongPaths -eq 'Enable') {
            PSWinUtil\Enable-LongPaths
        }
        elseif ($winSetupConfig.LongPaths -eq 'Disable') {
            PSWinUtil\Disable-LongPaths
        }

        if ($winSetupConfig.AdvertisingId -eq 'Enable') {
            PSWinUtil\Enable-AdvertisingId
        }
        elseif ($winSetupConfig.AdvertisingId -eq 'Disable') {
            PSWinUtil\Disable-AdvertisingId
        }

        if ($winSetupConfig.AppLaunchTracking -eq 'Enable') {
            PSWinUtil\Enable-AppLaunchTracking
        }

        elseif ($winSetupConfig.AppLaunchTracking -eq 'Disable') {
            PSWinUtil\Disable-AppLaunchTracking
        }

        if ($winSetupConfig.AppSuggestions -eq 'Enable') {
            PSWinUtil\Enable-AppSuggestions
        }
        elseif ($winSetupConfig.AppSuggestions -eq 'Disable') {
            PSWinUtil\Disable-AppSuggestions
        }

        if ($winSetupConfig.Cortana -eq 'Enable') {
            PSWinUtil\Enable-Cortana
        }
        elseif ($winSetupConfig.Cortana -eq 'Disable') {
            PSWinUtil\Disable-Cortana
        }

        if ($winSetupConfig.EdgeFirstRunExperience -eq 'Enable') {
            PSWinUtil\Enable-EdgeFirstRunExperience
        }
        elseif ($winSetupConfig.EdgeFirstRunExperience -eq 'Disable') {
            PSWinUtil\Disable-EdgeFirstRunExperience
        }

        if ($winSetupConfig.LockScreen -eq 'Enable') {
            PSWinUtil\Enable-LockScreen
        }
        elseif ($winSetupConfig.LockScreen -eq 'Disable') {
            PSWinUtil\Disable-LockScreen
        }

        if ($winSetupConfig.LockWorkstation -eq 'Enable') {
            PSWinUtil\Enable-LockWorkstation
        }
        elseif ($winSetupConfig.LockWorkstation -eq 'Disable') {
            PSWinUtil\Disable-LockWorkstation
        }

        if ($winSetupConfig.NewsAndInterestsOnTaskbar -eq 'Enable') {
            PSWinUtil\Enable-NewsAndInterestsOnTaskbar
        }
        elseif ($winSetupConfig.NewsAndInterestsOnTaskbar -eq 'Disable') {
            PSWinUtil\Disable-NewsAndInterestsOnTaskbar
        }

        if ($winSetupConfig.SystemSounds -eq 'Enable') {
            PSWinUtil\Enable-SystemSounds
        }
        elseif ($winSetupConfig.SystemSounds -eq 'Disable') {
            PSWinUtil\Disable-SystemSounds
        }

        if ($winSetupConfig.WebSearchInStartMenu -eq 'Enable') {
            PSWinUtil\Enable-WebSearchInStartMenu
        }
        elseif ($winSetupConfig.WebSearchInStartMenu -eq 'Disable') {
            PSWinUtil\Disable-WebSearchInStartMenu
        }

        if ($winSetupConfig.WebsiteAccessToLanguageList -eq 'Enable') {
            PSWinUtil\Enable-WebsiteAccessToLanguageList
        }
        elseif ($winSetupConfig.WebsiteAccessToLanguageList -eq 'Disable') {
            PSWinUtil\Disable-WebsiteAccessToLanguageList
        }

        if ($winSetupConfig.WindowsMediaPlayerFirstUseDialogBoxes -eq 'Enable') {
            PSWinUtil\Enable-WindowsMediaPlayerFirstUseDialogBoxes
        }
        elseif ($winSetupConfig.WindowsMediaPlayerFirstUseDialogBoxes -eq 'Disable') {
            PSWinUtil\Disable-WindowsMediaPlayerFirstUseDialogBoxes
        }

        if ($winSetupConfig.WindowsSecurityAllNotifications -eq 'Enable') {
            PSWinUtil\Enable-WindowsSecurityAllNotifications
        }
        elseif ($winSetupConfig.WindowsSecurityAllNotifications -eq 'Disable') {
            PSWinUtil\Disable-WindowsSecurityAllNotifications
        }

        if ($winSetupConfig.WindowsSecurityNonCriticalNotifications -eq 'Enable') {
            PSWinUtil\Enable-WindowsSecurityNonCriticalNotifications
        }
        elseif ($winSetupConfig.WindowsSecurityNonCriticalNotifications -eq 'Disable') {
            PSWinUtil\Disable-WindowsSecurityNonCriticalNotifications
        }

        if ($winSetupConfig.WindowsUpdateAutoRestart -eq 'Enable') {
            PSWinUtil\Enable-WindowsUpdateAutoRestart
        }
        elseif ($winSetupConfig.WindowsUpdateAutoRestart -eq 'Disable') {
            PSWinUtil\Disable-WindowsUpdateAutoRestart
        }

        if ($winSetupConfig.WindowsUpdateNotifications -eq 'Enable') {
            PSWinUtil\Enable-WindowsUpdateNotifications
        }
        elseif ($winSetupConfig.WindowsUpdateNotifications -eq 'Disable') {
            PSWinUtil\Disable-WindowsUpdateNotifications
        }

        if ($winSetupConfig.CapsLockToControl -eq 'Enable') {
            PSWinUtil\Set-CapsLockToControl
        }

        if ($winSetupConfig.GameDvr -eq 'Enable') {
            PSWinUtil\Enable-GameDvr
        }
        elseif ($winSetupConfig.GameDvr -eq 'Disable') {
            PSWinUtil\Disable-GameDvr
        }

        if ($winSetupConfig.RequireSignInOnWakeup -eq 'Enable') {
            PSWinUtil\Enable-RequireSignInOnWakeup
        }
        elseif ($winSetupConfig.RequireSignInOnWakeup -eq 'Disable') {
            PSWinUtil\Disable-RequireSignInOnWakeup
        }

        if ($winSetupConfig.SaveZoneInformation -eq 'Enable') {
            PSWinUtil\Enable-SaveZoneInformation
        }
        elseif ($winSetupConfig.SaveZoneInformation -eq 'Disable') {
            PSWinUtil\Disable-SaveZoneInformation
        }

        if ($winSetupConfig.SmartScreen -eq 'Enable') {
            PSWinUtil\Enable-SmartScreen
        }
        elseif ($winSetupConfig.SmartScreen -eq 'Disable') {
            PSWinUtil\Disable-SmartScreen
        }

        if ($winSetupConfig.Uac -eq 'Enable') {
            PSWinUtil\Enable-Uac
        }
        elseif ($winSetupConfig.Uac -eq 'Disable') {
            PSWinUtil\Disable-Uac
        }

        if ($winSetupConfig.WindowsHello -eq 'Enable') {
            PSWinUtil\Enable-WindowsHello
        }
        elseif ($winSetupConfig.WindowsHello -eq 'Disable') {
            PSWinUtil\Disable-WindowsHello
        }

        if ($winSetupConfig.InternetExplorer -eq 'Enable') {
            win10\InstallInternetExplorer
        }
        elseif ($winSetupConfig.InternetExplorer -eq 'Disable') {
            win10\UninstallInternetExplorer
        }

        if ($winSetupConfig.WindowsMediaPlayer -eq 'Enable') {
            win10\InstallMediaPlayer
        }
        elseif ($winSetupConfig.WindowsMediaPlayer -eq 'Disable') {
            win10\UninstallMediaPlayer
        }

        if ($winSetupConfig.WindowsSandbox -eq 'Enable') {
            Write-Host "Enabling Windows Sandbox..."
            Get-WindowsOptionalFeature -Online | Where-Object { $_.FeatureName -eq "Containers-DisposableClientVM" } | Enable-WindowsOptionalFeature -Online -All -NoRestart -WarningAction SilentlyContinue | Out-Null
        }
        elseif ($winSetupConfig.WindowsSandbox -eq 'Disable') {
            Write-Host "Disabling Windows Sandbox..."
            Get-WindowsOptionalFeature -Online | Where-Object { $_.FeatureName -eq "Containers-DisposableClientVM" } | Disable-WindowsOptionalFeature -Online -NoRestart -WarningAction SilentlyContinue | Out-Null
        }

        if ($winSetupConfig.HyperV -eq 'Enable') {
            win10\InstallHyperV
        }
        elseif ($winSetupConfig.HyperV -eq 'Disable') {
            win10\UninstallHyperV
        }

        if ($winSetupConfig.WSL2 -eq 'Enable') {
            # Enable WSL2 and Install Ubuntu LTS
            if ([System.Environment]::OSVersion.Version.Major -eq 10) {
                if ([System.Environment]::OSVersion.Version.Build -ge 20262) {
                    Write-Host "Enabling WSL2..."
                    wsl --install
                }
            }
        }

        # ScheduledTask
        Unregister-WinSetupTask -StartPosition $StartPosition
    }
}
