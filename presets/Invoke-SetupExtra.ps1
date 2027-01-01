# Personal preferences, development tools, and applications from PSWinUtil or WinGet.
function Invoke-SetupExtra {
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

    Invoke-SetupStep -Name 'SetupExtra' -RequireAdministrator -Step $steps
}
