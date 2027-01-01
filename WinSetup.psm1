Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

# Built-in and bundled apps to remove. Wildcards are allowed.
$script:AppxPackagesToRemove = @(
    'Microsoft.549981C3F5F10' # Cortana
    'Microsoft.Windows.Cortana'
    'Microsoft.GetHelp'
    'Microsoft.Getstarted' # Tips
    'Microsoft.WindowsFeedback'
    'Microsoft.WindowsFeedbackHub'
    'Microsoft.WindowsMaps'
    'Microsoft.WindowsCommunicationsApps' # Mail and Calendar
    'Microsoft.3DBuilder'
    'Microsoft.Microsoft3DViewer'
    'Microsoft.MicrosoftSolitaireCollection'
    'Microsoft.MixedReality.Portal'
    'Microsoft.OfficeLens'
    'Microsoft.People'
    'Microsoft.SkypeApp'
    'Microsoft.MicrosoftOfficeHub'
    # No wildcard for Microsoft.Office: Microsoft 365 installs Microsoft.Office.ActionsServer.
    'Microsoft.Office.Desktop' # Preinstalled Office from Microsoft Store
    'Microsoft.Office.Desktop.*'
    'Microsoft.Office.OneNote'
    'Microsoft.Office.Sway'
    'Microsoft.Office.Todo.List'
    'Microsoft.5220175982889' # Bing TV
    'Microsoft.MSPaint' # Paint 3D. Paint is Microsoft.Paint.
    'Microsoft.WindowsSoundRecorder'
    'Microsoft.Wallet'
    'Microsoft.MicrosoftWallet'
    'Microsoft.Messaging'
    'Microsoft.OneConnect' # Mobile Plans
    'Microsoft.BingSearch'
    'Microsoft.BingWeather'
    'Microsoft.BingNews'
    'Microsoft.BingSports'
    'Microsoft.BingFinance'
    'Windows.ContactSupport'
    'king.com.*' # Candy Crush, Bubble Witch
    'NAVER.*' # LINE from Microsoft Store
    '*.Twitter'
    '22094SynapticsIncorporate.SmartAudio3'
    'DolbyLaboratories.*'
    'Facebook.Facebook'
    'Fitbit.FitbitCoach'
    'KeeperSecurityInc.Keeper'
    '828B5831.HiddenCityMysteryofShadows'
    '7EE7776C.LinkedInforWindows'
    'ThumbmunkeysLtd.PhototasticCollage'
    'flaregamesGmbH.RoyalRevolt2'
    '89006A2E.AutodeskSketchBook'
    'A278AB0D.MarchofEmpires'
    'SpotifyAB.SpotifyMusic'
    'CyberLinkCorp.ne.Power2GoforNEC'
    'CorelCorporation.CorelPhotoMirageforNEC'
    'FUJISOFTforNECPC.*'
    'B3CD3740.*' # LAVIE
    '63733NEC.*'
)

# winget exit codes that mean the package is already installed and current.
$script:WingetCurrentExitCodes = @(-1978335189, -1978335135)

function Assert-SetupAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Run this setup in an elevated Windows PowerShell window.'
        }
    } finally {
        $identity.Dispose()
    }
}

function Test-SetupNvidiaGpu {
    [bool]@(Get-CimInstance -ClassName Win32_VideoController | Where-Object { $_.Name -match 'NVIDIA|GeForce' }).Count
}

# Runs every step even if one fails, then reports the failed steps, so one broken package does not block the rest.
function Invoke-SetupStep {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,

        [Parameter(Mandatory = $true)]
        [scriptblock[]]$Step
    )

    $failures = [System.Collections.Generic.List[string]]::new()
    for ($i = 0; $i -lt $Step.Count; $i++) {
        $label = $Step[$i].ToString().Trim()
        if (-not $PSCmdlet.ShouldProcess($label, $Name)) {
            continue
        }

        Write-Host "[$Name $($i + 1)/$($Step.Count)] $label" -ForegroundColor Cyan
        $stepErrors = [System.Collections.Generic.List[object]]::new()
        try {
            & $Step[$i] 2>&1 | ForEach-Object {
                if ($_ -is [System.Management.Automation.ErrorRecord]) {
                    $stepErrors.Add($_)
                } else {
                    $_ | Out-Host
                }
            }
        } catch {
            $stepErrors.Add($_)
        }

        foreach ($stepError in $stepErrors) {
            $exitCode = $null
            if ($null -ne $stepError.TargetObject -and $stepError.TargetObject.PSObject.Properties['ExitCode']) {
                $exitCode = $stepError.TargetObject.ExitCode
            }
            if ($script:WingetCurrentExitCodes -contains $exitCode) {
                Write-Host 'Already installed.'
                continue
            }
            Write-Warning "$label : $stepError"
            $failures.Add("$label : $stepError")
        }

        # Later steps use the commands that this step installed.
        Update-WUProcessEnvironment
    }

    if ($failures.Count -gt 0) {
        throw "$Name finished with $($failures.Count) failure(s). Fix the cause and run it again.`n$($failures -join "`n")"
    }
}

function Disable-SetupSystemSound {
    Set-ItemProperty -LiteralPath 'HKCU:\AppEvents\Schemes' -Name '(Default)' -Value '.None'
    Get-ChildItem -Path 'HKCU:\AppEvents\Schemes\Apps\*\*\.Current' -ErrorAction Ignore |
        ForEach-Object { Set-ItemProperty -LiteralPath $_.PSPath -Name '(Default)' -Value '' }
}

function Remove-SetupAppxPackage {
    foreach ($name in $script:AppxPackagesToRemove) {
        Get-AppxPackage -Name $name | Remove-AppxPackage
    }
}

function Enable-SetupWindowsFeature {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    $feature = Get-WindowsOptionalFeature -Online -FeatureName $Name
    if ($null -eq $feature) {
        # Windows Home has neither Hyper-V nor Windows Sandbox.
        Write-Warning "$Name is not available in this edition of Windows."
    } elseif ($feature.State -notin 'Enabled', 'EnablePending') {
        Enable-WindowsOptionalFeature -Online -FeatureName $Name -All -NoRestart -WarningAction SilentlyContinue | Out-Null
    }
}

function Install-SetupPSModule {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Name
    )

    Install-PackageProvider -Name 'NuGet' -MinimumVersion '2.8.5.201' -Scope CurrentUser -Force | Out-Null
    foreach ($moduleName in $Name) {
        if (-not (Get-Module -Name $moduleName -ListAvailable)) {
            Install-Module -Name $moduleName -Repository PSGallery -Scope CurrentUser -Force -AllowClobber
        }
    }
}

function Invoke-Setup {
    <#
    .SYNOPSIS
    Configures Windows 11 and installs the basic tools.

    .DESCRIPTION
    Applies the Windows settings, removes bundled apps, enables Windows features, installs the basic tools, and installs Windows updates. Requires an elevated Windows PowerShell window. Restart Windows afterwards.

    .EXAMPLE
    Invoke-Setup -WhatIf

    Lists the steps without running them.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '', Justification = 'Invoke-SetupStep evaluates ShouldProcess for each step.')]
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $WhatIfPreference) { Assert-SetupAdministrator }

    Invoke-SetupStep -Name 'Setup' -Step @(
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
        { Remove-SetupAppxPackage }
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

function Invoke-SetupExtra {
    <#
    .SYNOPSIS
    Applies personal preferences and installs development tools and applications with PSWinUtil.

    .DESCRIPTION
    Aligns the taskbar to the left and installs everything that PSWinUtil or Windows Package Manager can install. Requires an elevated Windows PowerShell window.

    .EXAMPLE
    Invoke-SetupExtra

    Installs the tools and applications.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '', Justification = 'Invoke-SetupStep evaluates ShouldProcess for each step.')]
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $WhatIfPreference) { Assert-SetupAdministrator }

    $steps = @(
        # Taskbar
        { Set-WUTaskbarAlignment -Alignment Left }

        # Languages and SDKs
        { Install-WUPnpm }
        { Install-WUPipx }
        { Install-WUGo }
        { Install-WURust }
        { Install-WURuby }
        { Install-WUJdk }
        { Install-WUDotNetSdk }
        { Install-WUDotNetFrameworkDeveloperPack }
        { Install-WUVisualStudioBuildTools -Workload 'Microsoft.VisualStudio.Workload.VCTools' }
        { Install-WUVisualStudioCommunity }
        { Install-WUAndroidStudio }
        { Install-WUAndroidSdk }
        { Install-WUFlutterSdk }

        # Command-line tools
        { Install-WUGitHubCli }
        { Install-WUGitVersion }
        { Install-WUNuGet }
        { Install-WURipgrep }
        { Install-WUFd }
        { Install-WUShellCheck }
        { Install-WUShfmt }
        { Install-WUAria2 }
        { Install-WUSqlite }
        { Install-WUPostgreSql }
        { Install-WUOpenSsl }
        { Install-WUFfmpeg }
        { Install-WUImageMagick }
        { Install-WUExifTool }
        { Install-WUGraphviz }
        { Install-WUPlantUml }
        { Install-WUQmkCli }

        # Development applications
        { Install-WUCursor }
        { Install-WUAntigravity }
        { Install-WUClaudeCode }
        { Install-WUClaudeDesktop }
        { Install-WUCodex }
        { Install-WUChatGpt }
        { Install-WUOpenCode }
        { Install-WURancherDesktop }
        { Install-WUSourceTree }
        { Install-WUWingetPackage -Id 'Axosoft.GitKraken' }
        { Install-WUTortoiseSvn }
        { Install-WUWinScp }
        { Install-WUWireshark }
        { Install-WUFlaUInspect }
        { Install-WUQmkToolbox }

        # PowerShell modules
        { Install-WU7ZipPowerShellModule }
        { Install-WUPSScriptAnalyzer }
        { Install-WUPSWindowsUpdate }
        { Install-SetupPSModule -Name 'PSSQLite', 'posh-git', 'posh-dotnet', 'npm-completion', 'DockerCompletion', 'DockerComposeCompletion' }

        # Browsers and communication
        { Install-WUChrome }
        { Install-WUChromium }
        { Install-WUFirefox }
        { Install-WUBrave }
        { Install-WUTorBrowser }
        { Install-WUChromeRemoteDesktopHost }
        { Install-WUThunderbird }
        { Install-WUDiscord }
        { Install-WUSlack }
        { Install-WUZoom }
        { Install-WUWebex }

        # Storage, VPN, and downloads
        { Install-WUGoogleDrive }
        { Install-WUDropbox }
        { Install-WUMegaSync }
        { Install-WUNordVpn }
        { Install-WUExpressVpn }
        { Install-WUQBittorrent }
        { Install-WUJDownloader }
        { Install-WUWingetPackage -Id 'HakuNeko.HakuNeko' }

        # Media and images
        { Install-WUObsStudio }
        { Install-WUMpvNet }
        { Install-WUKLiteCodecPack }
        { Install-WUFoobar2000 }
        { Install-WUFoobar2000EncoderPack }
        { Install-WUGimp }
        { Install-WUPicView }
        { Install-WUWingetPackage -Id 'IrfanSkiljan.IrfanView' }
        { Install-WUWingetPackage -Id 'FastStone.Viewer' }
        { Install-WUWingetPackage -Id 'Bandisoft.Honeyview' }
        { Install-WUWingetPackage -Id 'ShareX.ShareX' }
        { Install-WUWaifu2xExtensionGui }
        { Install-WUAdobeAcrobatReader }

        # Office
        { Install-WUWingetPackage -Id 'Microsoft.Office' } # Microsoft 365 in the Windows display language

        # Desktop utilities
        { Install-WUUeli }
        { Install-WUWingetPackage -Id 'Bopsoft.Listary' }
        { Install-WUCopyQ }
        { Install-WUPhraseExpress }
        { Install-WUWingetPackage -Id 'ente-io.auth-desktop' } # Ente Auth
        { Install-WUAutoHotkey }
        { Install-WUEverything }
        { Install-WUEverythingCli }
        { Install-WUWinRar }
        { Install-WUSpacedrive }

        # System utilities
        { Install-WUSystemInformer }
        { Install-WUAutoruns }
        { Install-WURevoUninstaller }
        { Install-WUHwInfo }
        { Install-WUCrystalDiskInfo }
        { Install-WUCrystalDiskMark }
        { Install-WURufus }
        { Install-WUMediaCreationTool }
        { Install-WUWingetPackage -Id 'HDDGURU.HDDLLFTool' }
    )

    if ((Get-WinUserLanguageList).LanguageTag -match '^ja') {
        $steps += @(
            { Install-WUAltImeAhk }
            { Install-WULine }
            { Install-WUCica }
            { Install-WUNotoSansJp }
            { Install-WUNotoSansMonoCjkJp }
            { Install-WUSourceHanMono }
        )
    }

    if (Test-SetupNvidiaGpu) {
        $steps += { Install-WUCuda }
    }

    Invoke-SetupStep -Name 'SetupExtra' -Step $steps
}

function Invoke-SetupChoco {
    <#
    .SYNOPSIS
    Installs the packages that only Chocolatey provides.

    .DESCRIPTION
    Installs the GeForce driver when the computer has an NVIDIA GPU, and Chocolatey itself only in that case. Requires an elevated Windows PowerShell window. Add a package here only when neither PSWinUtil nor WinGet can install it.

    .EXAMPLE
    Invoke-SetupChoco

    Installs the GeForce driver on a computer with an NVIDIA GPU.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '', Justification = 'Invoke-SetupStep evaluates ShouldProcess for each step.')]
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $WhatIfPreference) { Assert-SetupAdministrator }

    if (-not (Test-SetupNvidiaGpu)) {
        Write-Host 'No NVIDIA GPU was found. There is nothing to install with Chocolatey.'
        return
    }

    Invoke-SetupStep -Name 'SetupChoco' -Step @(
        { if (-not (Test-WUCommand -Name 'choco.exe')) { Install-WUWingetPackage -Id 'Chocolatey.Chocolatey' } }
        # 1641 and 3010 mean that the installation succeeded and needs a restart.
        { Invoke-WUNativeCommand -Command 'choco.exe' -ArgumentList 'install', 'geforce-game-ready-driver', '--yes' -ContinueExitCodes 1641, 3010 -ErrorAction Stop | Out-Null }
    )
}

function Invoke-SetupScoop {
    <#
    .SYNOPSIS
    Installs the packages that only Scoop provides.

    .DESCRIPTION
    Installs Scoop and the NirSoft display and command-line tools. Run it in a normal, non-elevated Windows PowerShell window. Add a package here only when neither PSWinUtil nor WinGet can install it.

    .EXAMPLE
    Invoke-SetupScoop

    Installs Scoop and the NirSoft tools.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '', Justification = 'Invoke-SetupStep evaluates ShouldProcess for each step.')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingInvokeExpression', '', Justification = 'This is the official Scoop installation command.')]
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    Invoke-SetupStep -Name 'SetupScoop' -Step @(
        { if (-not (Test-WUCommand -Name 'scoop.cmd')) { Invoke-RestMethod -Uri 'https://get.scoop.sh' | Invoke-Expression } }
        # 2 means that the bucket already exists.
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'bucket', 'add', 'nirsoft' -ContinueExitCodes 2 -ErrorAction Stop | Out-Null }
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/monitorinfoview' -ErrorAction Stop | Out-Null }
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/multimonitortool' -ErrorAction Stop | Out-Null }
        { Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/nircmd' -ErrorAction Stop | Out-Null }
    )
}

Export-ModuleMember -Function 'Invoke-Setup', 'Invoke-SetupExtra', 'Invoke-SetupChoco', 'Invoke-SetupScoop'
