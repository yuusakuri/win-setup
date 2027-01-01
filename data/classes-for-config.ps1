class WinSetupConfigExecutionPolicy {
    [ValidateSet('AllSigned', 'Bypass', 'RemoteSigned', 'Unrestricted')]$CurrentUser
    [ValidateSet('AllSigned', 'Bypass', 'RemoteSigned', 'Unrestricted')]$LocalMachine
}
class WinSetupConfigPackagesToInstall {
    [string[]]$ScoopAppName
    [hashtable]$ScoopBucket
    [string[]]$ChocolateyPackageName
    [string[]]$PSModuleName
    [string[]]$NuGetPackageName
    [string[]]$PipPackageName
    [string[]]$NpmPackageName
    [string[]]$ComposerPackageName
}
class WinSetupConfigPackagesToUninstall {
    [string[]]$AppxPackage
}
class WinSetupConfigKeyboardScanCodesToRemap {
    [string]$Before
    [string]$After
}
class WinSetupConfig {
    <#========== Environment Variables ==========#>
    [hashtable[]]$EnvironmentVariableManifests

    <#========== File or Folder ==========#>
    [ValidateNotNullOrEmpty()][string]$UserDataPath
    [string[]]$PathsToRemoveHiddenAttributes

    <#========== OS ==========#>
    [bool]$InstallWindowsFeatureUpdate
    [bool]$InstallWindowsQualityUpdate
    [bool]$OpenSettingsAppEmailAndAccounts

    <#========== Package Managers and Packages ==========#>
    [WinSetupConfigPackagesToInstall]$PackagesToInstall
    [WinSetupConfigPackagesToUninstall]$PackagesToUninstall

    ### Common to All Package Managers ###
    [ValidateSet('All', 'Scoop', 'Chocolatey', 'PackageManagement', 'NuGet', 'pip', 'npm', 'Composer')][string[]]$PackageManagerToInstall
    [ValidateSet('Scoop', 'Chocolatey', 'PackageManagement', 'NuGet', 'pip', 'npm', 'Composer')][string[]]$PackageManagerToInstallForNoAdmin
    [ValidateSet('Scoop', 'Chocolatey', 'PackageManagement', 'NuGet', 'pip', 'npm', 'Composer')][string[]]$PackageManagerToInstallForAdmin
    [bool]$IntegrityVerificationForPackageManager
    [bool]$ConfirmForPackageManager

    ### Scoop ###
    [string]$ScoopRepository
    [ValidateSet('Enable', 'Disable', '')][string]$ScoopUseAria2
    [ValidateSet('Enable', 'Disable', '')][string]$ScoopMsiExtractUseLessmsi
    [ValidateSet('Enable', 'Disable', '')][string]$ScoopShovelShim

    ### PackageManagement ###
    [string[]]$TrustedPackageProviders
    [bool]$FixPublishModule

    <#========== Shell ==========#>
    [WinSetupConfigExecutionPolicy]$ExecutionPolicy
    [bool]$OptimizePowerShellProfile
    [string[]]$ImportModuleNamesInEnvPSModulePath
    [ValidateNotNullOrEmpty()][string]$CommonPowerShellProfilePath
    [string]$ConcfgSettingSource

    <#========== Hardware ==========#>
    [bool]$SetMonitorToHighestQuality
    [WinSetupConfigKeyboardScanCodesToRemap[]]$KeyboardScanCodesToRemap

    [ValidateSet('Enable', 'Disable', '')][string]$LongPaths
    [ValidateSet('Enable', 'Disable', '')][string]$AdvertisingId
    [ValidateSet('Enable', 'Disable', '')][string]$AppLaunchTracking
    [ValidateSet('Enable', 'Disable', '')][string]$AppSuggestions
    [ValidateSet('Enable', 'Disable', '')][string]$Cortana
    [ValidateSet('Enable', 'Disable', '')][string]$EdgeFirstRunExperience
    [ValidateSet('Enable', 'Disable', '')][string]$LockScreen
    [ValidateSet('Enable', 'Disable', '')][string]$LockWorkstation
    [ValidateSet('Enable', 'Disable', '')][string]$NewsAndInterestsOnTaskbar
    [ValidateSet('Enable', 'Disable', '')][string]$SystemSounds
    [ValidateSet('Enable', 'Disable', '')][string]$WebSearchInStartMenu
    [ValidateSet('Enable', 'Disable', '')][string]$WebsiteAccessToLanguageList
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsMediaPlayerFirstUseDialogBoxes
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsSecurityAllNotifications
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsSecurityNonCriticalNotifications
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsUpdateAutoRestart
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsUpdateNotifications
    [ValidateSet('Enable', 'Disable', '')][string]$GameDvr
    [ValidateSet('Enable', 'Disable', '')][string]$RequireSignInOnWakeup
    [ValidateSet('Enable', 'Disable', '')][string]$SaveZoneInformation
    [ValidateSet('Enable', 'Disable', '')][string]$SmartScreen
    [ValidateSet('Enable', 'Disable', '')][string]$Uac
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsHello
    [ValidateSet('Enable', 'Disable', '')][string]$InternetExplorer
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsMediaPlayer
    [ValidateSet('Enable', 'Disable', '')][string]$WindowsSandbox
    [ValidateSet('Enable', 'Disable', '')][string]$HyperV
    [ValidateSet('Enable', 'Disable', '')][string]$WSL2

    WinSetupConfig([hashtable]$hashtable) {
        # Set default values
        $this.UserDataPath = $env:USER_DATA, (Join-Path $env:USERPROFILE -ChildPath 'UserData') | Where-Object { $_
        } | Select-Object -First 1
        $this.CommonPowerShellProfilePath = Join-Path $this.UserDataPath 'PowerShell\profile.ps1'

        # Cast hashtable to this
        foreach ($aKey in [string[]]$hashtable.Keys) {
            $this.$aKey = $hashtable.$aKey
        }

        $this.SetPackageManagerToInstall()
    }

    WinSetupConfig() : base(@{}) {
    }

    SetPackageManagerToInstall() {
        if ($this.PackageManagerToInstall) {
            if ($this.PackageManagerToInstall -in 'All') {
                $this.PackageManagerToInstall = 'Scoop', 'Chocolatey', 'PackageManagement', 'NuGet', 'pip', 'npm', 'Composer'
            }

            if (!$this.PackageManagerToInstallForNoAdmin -and !$this.PackageManagerToInstallForAdmin) {
                $this.PackageManagerToInstallForNoAdmin = $this.PackageManagerToInstall | Where-Object { $_ -in 'Scoop', 'PackageManagement', 'NuGet', 'pip', 'npm', 'Composer' }

                $this.PackageManagerToInstallForAdmin = $this.PackageManagerToInstall | Where-Object { $_ -in 'Chocolatey' }
            }
        }
    }
}
