$UserLanguages = powershell -NoProfile -Command '(Get-WinUserLanguageList).LanguageTag'

@{

    <#========== Environment Variables ==========#>
    EnvironmentVariableManifests            = @(
        @{
            # Directory path to save user data.
            Name   = "USER_DATA"
            Value  = $env:USER_DATA, (Join-Path $env:OneDrive 'UserData') |
            Where-Object { $_ } |
            Select-Object -First 1
            Scopes = @(
                [System.EnvironmentVariableTarget]::Process
                [System.EnvironmentVariableTarget]::User
            )
        }
    )

    <#========== File or Folder ==========#>
    PathsToRemoveHiddenAttributes           = @(
        "$env:USERPROFILE\AppData"
        "$env:ALLUSERSPROFILE"
    )

    <#========== OS ==========#>
    InstallWindowsFeatureUpdate             = $true

    InstallWindowsQualityUpdate             = $true

    # Prompt to Login to Microsoft account
    OpenSettingsAppEmailAndAccounts         = !(PSWinSetup\Get-MicrosoftAccountInWindows)

    <#========== Package Managers and Packages ==========#>
    # Packages to install.
    PackagesToInstall                       = @{

        ScoopAppName          = @(

<#             'nuget'
            'tortoisesvn'
            'gitversion'
            'ffmpeg'
            'imagemagick'
            'nodejs'
            'go'
            'ueli'
            'copyq'
            'phraseexpress'
            'filezilla'
            'foobar2000'
            'foobar2000-encoders'
            'extras/waifu2x-caffe' #>
            'ProcessHacker'

            'keypirinha'
            'mediacreationtool' # chocolatey does not create shortcuts
            'colortool'
            'exiftool'
            'sharex'
            'concfg'
            'posh-git'
            #'oh-my-posh'
            #'yuusakuri/carbon'
            #'yuusakuri/pswinglue'
            #'yuusakuri/pswinutil'

            # fonts
            #'yuusakuri-fonts/Cascadia-Code'
            #'yuusakuri-fonts/Fira-Code-NF'
            #'yuusakuri-fonts/Open-Sans'

            if ('ja' -in $UserLanguages) {
                # For ja
                'yuusakuri/alt-ime-ahk'
                'yuusakuri/winrar-ja'
                'yuusakuri-fonts/Noto-Sans-CJK-JP'
                'yuusakuri-fonts/Source-Han-Mono'
                'yuusakuri-fonts/Cica'
            }
            else {
                # For en
                'extras/winrar'
            }

            if ((Get-CimInstance -ClassName Win32_VideoController).Name -match 'GeForce') {
                # For NVIDIA GeForce
                'cuda'
                'yuusakuri/cudnn'
            }

        )

        ScoopBucket           = @{

            'extras'              = ''
            'Ash258'              = 'https://github.com/Ash258/Scoop-Ash258.git'
            'yuusakuri'           = 'https://github.com/yuusakuri/scoop-bucket.git'
            'yuusakuri-fonts'     = 'https://github.com/yuusakuri/scoop-fonts'
            'dodorz'              = 'https://github.com/dodorz/scoop.git'
            'nerd-fonts'          = ''
            'nirsoft-alternative' = 'https://github.com/MCOfficer/scoop-nirsoft.git'

        }

        ChocolateyPackageName = @(


            'flauinspect'
            'llftool'
            # 'virtualbox'
            'gitkraken'
            #'scrcpy' # For Android
            #'adb' # For Android
            # Steam
            # Unity

            'jdownloader'
            'windows-iso-downloader'
            'microsoft-office-deployment'
            'fsviewer'
            'IrfanView'
            'honeyview'
            'revo-uninstaller'

            if ((Get-CimInstance -ClassName Win32_VideoController).Name -match 'GeForce') {
                # For NVIDIA GeForce
                'geforce-game-ready-driver'
            }

            if ('ja' -in $UserLanguages) {
                # For ja
                'line'
            }

        )

        PSModuleName          = @(

            '7Zip4Powershell'
            'PSSQLite'
            'DockerCompletion'
            'DockerComposeCompletion'
            'posh-dotnet'
            'npm-completion'
            'PSScriptAnalyzer'
            'PSWindowsUpdate'

        )

        NuGetPackageName      = @(

        )

        PipPackageName        = @(

        )

        NpmPackageName        = @(

        )

        ComposerPackageName   = @(

        )
    }

    # Packages to uninstall
    PackagesToUninstall                     = @{

        # Remove App Package Names. Wildcards are permitted. [Understand the different apps included in Windows 10](https://docs.microsoft.com/en-us/windows/application-management/apps-in-windows-10)
        AppxPackage = @(


        )

    }

    ### Common to All Package Managers ###
    PackageManagerToInstall                 = @('All')

    ConfigOfPackageManagers                 = @{
        'Scoop' = @{
            'SCOOP_REPO'             = 'https://github.com/Ash258/Scoop-Core'
            'aria2-enabled'          = 'true'
            'MSIEXTRACT_USE_LESSMSI' = 'true'
        }
    }

    IntegrityVerificationForPackageManager  = $false
    ConfirmForPackageManager                = $false


    ### Scoop ###
    # Register Shovel executables
    ScoopShovelShim                         = 'Enable'

    ### PackageManagement ###
    TrustedPackageProviders                 = @(

        'PowerShellGet'
        'NuGet'

    )

    # Fix [Failed to generate the compressed file for module 'Cannot index into a null array'.](https://github.com/PowerShell/PowerShellGetv2/issues/606). Install the latest NuGet executable in PowerShellGet.
    FixPublishModule                        = $true

    <#========== Shell ==========#>
    # PowerShell execution policies. For win-setup.ps1 to work perfectly, ExecutionPolicy must be set to 'AllSigned' or 'Bypass' or 'RemoteSigned' or 'Unrestricted'. However, regardless of the value set here, ExecutionPolicy in the Process scope is set to 'Bypass'.
    ExecutionPolicy                         = @{

        CurrentUser = 'RemoteSigned'
        # LocalMachine  = 'RemoteSigned'

    }

    # The contents of your Powershell profile are combined into a single Powershell script. This script file is commonly loaded by the Powershell profile `$Profile.CurrentUserAllHosts` for each edition. It also adds the recommended scripts to the commonly loaded script file.
    OptimizePowerShellProfile               = $true

    # The path of the PowerShell script that is commonly loaded by the powershell profile. Default value: `<UserDataPath in win-setup config>\PowerShell\profile.ps1`
    # CommonPowerShellProfilePath                  = ''

    # The names of the modules in `$env:PSModulePath` to import. This setting only works if `OptimizePowerShellProfile` is true.
    ImportModuleNamesInEnvPSModulePath      = @(

        'DockerCompletion'
        'DockerComposeCompletion'
        'posh-git'
        'posh-dotnet'
        'npm-completion'

    )

    # Source (preset or path or url) that is concfg console settings. concfg is a utility to import and export Windows console settings like fonts and colors.
    ConcfgSettingSource                     = Join-Path $winSetupDataDir 'concfg/yuu-dark.json'

    <#========== Hardware ==========#>
    # Set the monitor resolution and refresh rate to maximum. The default value is true if the computer is a desktop, false otherwise.
    SetMonitorToHighestQuality              = (PSWinUtil\Get-ChassisType) -eq 'Desktop'

    # Keybord scan codes to remap. A reboot is required to apply the key remap. [Keyboard-internal scancodes](https://www.scs.stanford.edu/10wi-cs140/pintos/specs/kbd/scancodes-9.html)
    KeyboardScanCodesToRemap                = @(
        @{
            Before = '3a,00' # Caps Lock
            After  = '1d,00' # L CTRL
        }
    )

    <#========== Privacy ==========#>
    LongPaths                               = 'Enable'
    AdvertisingId                           = 'Disable'
    AppLaunchTracking                       = 'Disable'
    AppSuggestions                          = 'Disable'
    Cortana                                 = 'Disable'
    EdgeFirstRunExperience                  = 'Disable'
    LockScreen                              = 'Disable'
    LockWorkstation                         = 'Disable'
    NewsAndInterestsOnTaskbar               = 'Disable'
    SystemSounds                            = 'Disable'
    WebSearchInStartMenu                    = 'Disable'
    WebsiteAccessToLanguageList             = 'Disable'
    WindowsMediaPlayerFirstUseDialogBoxes   = 'Disable'
    WindowsSecurityAllNotifications         = 'Disable'
    WindowsSecurityNonCriticalNotifications = 'Disable'
    WindowsUpdateAutoRestart                = 'Disable'
    WindowsUpdateNotifications              = 'Disable'
    # GameDvr                                 = 'Disable'
    # RequireSignInOnWakeup                   = 'Disable'
    # SaveZoneInformation                     = 'Disable'
    # SmartScreen                             = 'Disable'
    # Uac                                     = 'Disable'
    # WindowsHello                            = 'Disable'

    InternetExplorer                        = 'Disable'
    WindowsMediaPlayer                      = 'Disable'
    WindowsSandbox                          = 'Enable'
    HyperV                                  = 'Enable'
    WSL2                                    = 'Enable'
}
