# 初期設定の手順一覧

## 1 はじめに

### 1.1 概要

本書は、`setup.ps1`が引数ごとに実行する手順及びその結果を示す。

### 1.2 背景

手順は、`presets/`のファイルで定義している。手順を変更した場合は、`tests/tidy/`のテストによって、本書との不一致を検出する。

手順の列には、手順で実行するコマンドから、エラー処理及び出力の指定を除いた部分を示す。`-WU`を含む名前のコマンドは[PSWinUtil](https://github.com/yuusakuri/PSWinUtil)、`-Setup`を含む名前のコマンドは`functions/`で定義している。

## 2 Setup

### 2.1 実行条件

引数を省略した場合、又は`Setup`を指定した場合は、この章の手順を記載の順に実行する。実行には、管理者権限が必要である。

### 2.2 エクスプローラー・タスクバー

エクスプローラー及びタスクバーの設定は、[表1](#table-1)による。

<a id="table-1"></a>表1−エクスプローラー・タスクバーの設定

| 項目 | 手順 | 変更後の状態 | 戻すコマンド |
| --- | --- | --- | --- |
| 隠しファイル | `Set-WUExplorerHiddenFiles -Show $true` | 隠しファイルを表示する。 | `Set-WUExplorerHiddenFiles -Show $false` |
| ファイルの拡張子 | `Set-WUExplorerFileExtensions -Show $true` | 登録済みの拡張子を表示する。 | `Set-WUExplorerFileExtensions -Show $false` |
| タスクバーの検索 | `Set-WUTaskbarSearchMode -Mode Icon` | 検索をアイコンで表示する。 | `Set-WUTaskbarSearchMode -Mode SearchBox` |
| ウィジェット | `Disable-WUWidgets` | ウィジェットを無効にする。 | `Enable-WUWidgets` |

### 2.3 プライバシー・提案

プライバシー及び提案の設定は、[表2](#table-2)による。

<a id="table-2"></a>表2−プライバシー・提案の設定

| 項目 | 手順 | 変更後の状態 | 戻すコマンド |
| --- | --- | --- | --- |
| 広告ID | `Set-WUAdvertisingIdMode -Mode Disabled` | アプリによる広告IDの利用を無効にする。 | `Set-WUAdvertisingIdMode -Mode Default` |
| アプリの起動の追跡 | `Disable-WUAppLaunchTracking` | アプリの起動を記録しない。 | `Enable-WUAppLaunchTracking` |
| アプリの提案 | `Disable-WUAppSuggestions` | スタートにアプリの提案を表示しない。 | `Enable-WUAppSuggestions` |
| デバイスの設定の提案 | `Disable-WUDeviceSetupSuggestions` | デバイスの設定の完了を促す画面を表示しない。 | `Enable-WUDeviceSetupSuggestions` |
| Microsoft Edgeの初回実行 | `Disable-WUEdgeFirstRunExperience` | 初回実行の画面を表示しない。 | `Enable-WUEdgeFirstRunExperience` |
| Webサイトによる言語リストの参照 | `Disable-WUWebsiteAccessToLanguageList` | Webサイトに言語リストを提供しない。 | `Enable-WUWebsiteAccessToLanguageList` |
| Windows Media Playerの初回使用 | `Disable-WUWindowsMediaPlayerFirstUseDialogBoxes` | 初回使用時のダイアログボックスを表示しない。 | `Enable-WUWindowsMediaPlayerFirstUseDialogBoxes` |
| 検索ボックスの候補 | `Set-WURegistryProperty -Path 'Registry::HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Explorer' -Name 'DisableSearchBoxSuggestions' -Value 1 -Type DWord` | エクスプローラーの検索ボックスに、最近の検索の候補を表示しない。 | `Remove-WURegistryProperty -Path 'Registry::HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Explorer' -Name 'DisableSearchBoxSuggestions'` |

### 2.4 ロック・通知・サウンド

ロック、通知及びサウンドの設定は、[表3](#table-3)による。

<a id="table-3"></a>表3−ロック・通知・サウンドの設定

| 項目 | 手順 | 変更後の状態 | 戻すコマンド |
| --- | --- | --- | --- |
| ロック画面 | `Disable-WULockScreen` | ロック画面を省略し、サインイン画面を直接表示する。 | `Enable-WULockScreen` |
| PCのロック | `Disable-WULockWorkstation` | キーボードの操作によるPCのロックを無効にする。 | `Enable-WULockWorkstation` |
| Windowsセキュリティの全ての通知 | `Disable-WUWindowsSecurityAllNotifications` | 脅威の検出を含む全ての通知を表示しない。 | `Enable-WUWindowsSecurityAllNotifications` |
| Windowsセキュリティの重要でない通知 | `Disable-WUWindowsSecurityNonCriticalNotifications` | 重要でない通知を表示しない。 | `Enable-WUWindowsSecurityNonCriticalNotifications` |
| Windows Updateの通知 | `Set-WUWindowsUpdateNotificationLevel -Level None` | 再起動の警告を含む全ての通知を表示しない。 | `Set-WUWindowsUpdateNotificationLevel -Level Default` |
| 更新後の自動再起動 | `Set-WURegistryProperty -Path 'Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -Name 'NoAutoRebootWithLoggedOnUsers' -Value 1 -Type DWord` | サインイン中の自動再起動を抑止するレジストリ値を設定する。この値は、同じキーの`AUOptions`が`4`の場合に適用される。 | `Remove-WURegistryProperty -Path 'Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -Name 'NoAutoRebootWithLoggedOnUsers'` |
| システムのサウンド | `Disable-SetupSystemSound` | サウンド設定を“サウンドなし”にする。 | − |

サウンド設定を戻す方法は、[設定を元に戻す](../how-to/restore-settings.md)に記載している。

### 2.5 システム

システムの設定は、[表4](#table-4)による。

<a id="table-4"></a>表4−システムの設定

| 項目 | 手順 | 変更後の状態 | 戻すコマンド |
| --- | --- | --- | --- |
| 長いパス | `Enable-WULongPaths` | 260文字を超えるパスを有効にする。 | `Disable-WULongPaths` |
| Caps Lock | `Set-WUKeyboardRemapping -SourceScanCode 0x3A -DestinationScanCode 0x1D` | Caps Lockを左Ctrlとして使用する。 | `Remove-WUKeyboardRemapping -SourceScanCode 0x3A` |
| 不要なアプリ | `Remove-SetupAppxPackage` | [2.6 削除するアプリ](#26-削除するアプリ)のアプリを、現在のユーザーから削除する。 | − |
| Windowsサンドボックス | `Enable-SetupWindowsFeature -Name 'Containers-DisposableClientVM'` | Windowsサンドボックスを有効にする。 | `Disable-WindowsOptionalFeature -Online -FeatureName 'Containers-DisposableClientVM'` |
| Hyper-V | `Enable-SetupWindowsFeature -Name 'Microsoft-Hyper-V-All'` | Hyper-Vを有効にする。 | `Disable-WindowsOptionalFeature -Online -FeatureName 'Microsoft-Hyper-V-All'` |
| WSL（Windows Subsystem for Linux） | `Invoke-WUNativeCommand -Command 'wsl.exe' -ArgumentList '--install', '--no-launch'` | WSL及び既定のLinuxディストリビューションをインストールする。 | `wsl.exe --uninstall` |

Windowsサンドボックス及びHyper-Vは、Windowsのエディションに含まれない場合、警告を表示して省略する。

### 2.6 削除するアプリ

削除するアプリは、[`config/appx.json`](../../config/appx.json)で定義している。`*`は、任意の文字列を表す。

削除するアプリは、[表5](#table-5)による。

<a id="table-5"></a>表5−削除するアプリ

| パッケージ名 | アプリ |
| --- | --- |
| `Microsoft.549981C3F5F10` | Cortana |
| `Microsoft.Windows.Cortana` | Cortana |
| `Microsoft.GetHelp` | 問い合わせ |
| `Microsoft.Getstarted` | ヒント |
| `Microsoft.WindowsFeedback` | Windowsフィードバック |
| `Microsoft.WindowsFeedbackHub` | フィードバックHub |
| `Microsoft.WindowsMaps` | Windowsマップ |
| `Microsoft.WindowsCommunicationsApps` | メール、カレンダー |
| `Microsoft.3DBuilder` | 3D Builder |
| `Microsoft.Microsoft3DViewer` | 3Dビューアー |
| `Microsoft.MicrosoftSolitaireCollection` | Microsoft Solitaire Collection |
| `Microsoft.MixedReality.Portal` | Mixed Realityポータル |
| `Microsoft.OfficeLens` | Office Lens |
| `Microsoft.People` | People |
| `Microsoft.SkypeApp` | Skype |
| `Microsoft.MicrosoftOfficeHub` | Microsoft 365（Office） |
| `Microsoft.Office.Desktop` | プレインストール版Office |
| `Microsoft.Office.Desktop.*` | プレインストール版Officeの個別アプリ |
| `Microsoft.Office.OneNote` | OneNote for Windows 10 |
| `Microsoft.Office.Sway` | Sway |
| `Microsoft.Office.Todo.List` | Microsoft To Do |
| `Microsoft.5220175982889` | Bing TV |
| `Microsoft.MSPaint` | ペイント3D |
| `Microsoft.WindowsSoundRecorder` | サウンドレコーダー |
| `Microsoft.Wallet` | Microsoft Wallet |
| `Microsoft.MicrosoftWallet` | Microsoft Wallet |
| `Microsoft.Messaging` | メッセージング |
| `Microsoft.OneConnect` | モバイル通信プラン |
| `Microsoft.BingSearch` | Bing検索 |
| `Microsoft.BingWeather` | 天気 |
| `Microsoft.BingNews` | ニュース |
| `Microsoft.BingSports` | スポーツ |
| `Microsoft.BingFinance` | マネー |
| `Windows.ContactSupport` | サポートへの問い合わせ |
| `king.com.*` | Candy Crush、Bubble Witchなど |
| `NAVER.*` | Microsoft Store版のLINE |
| `*.Twitter` | Twitter |
| `22094SynapticsIncorporate.SmartAudio3` | SmartAudio 3 |
| `DolbyLaboratories.*` | Dolbyのアプリ |
| `Facebook.Facebook` | Facebook |
| `Fitbit.FitbitCoach` | Fitbit Coach |
| `KeeperSecurityInc.Keeper` | Keeper |
| `828B5831.HiddenCityMysteryofShadows` | Hidden City |
| `7EE7776C.LinkedInforWindows` | LinkedIn |
| `ThumbmunkeysLtd.PhototasticCollage` | Phototastic Collage |
| `flaregamesGmbH.RoyalRevolt2` | Royal Revolt 2 |
| `89006A2E.AutodeskSketchBook` | Autodesk SketchBook |
| `A278AB0D.MarchofEmpires` | March of Empires |
| `SpotifyAB.SpotifyMusic` | Spotify |
| `CyberLinkCorp.ne.Power2GoforNEC` | Power2Go（NEC向け） |
| `CorelCorporation.CorelPhotoMirageforNEC` | Corel PhotoMirage（NEC向け） |
| `FUJISOFTforNECPC.*` | 富士ソフトのNEC向けアプリ |
| `B3CD3740.*` | NEC LAVIEの付属アプリ |
| `63733NEC.*` | NECの付属アプリ |

### 2.7 基本ツール

インストールする基本ツールは、[表6](#table-6)による。

<a id="table-6"></a>表6−基本ツール

| ソフトウェア | 手順 |
| --- | --- |
| Git | `Install-WUGit` |
| PowerShell | `Install-WUPowerShell` |
| 7-Zip | `Install-WU7Zip` |
| Python | `Install-WUPython` |
| Node.js | `Install-WUNodeJs` |
| Visual Studio Code | `Install-WUVisualStudioCode` |

### 2.8 Windows Update

インストールする更新プログラムは、[表7](#table-7)による。

<a id="table-7"></a>表7−インストールする更新プログラム

| 更新プログラム | 手順 |
| --- | --- |
| 品質更新プログラム | `Install-WUWindowsUpdate -UpdateType QualityUpdate` |
| 機能更新プログラム | `Install-WUWindowsUpdate -UpdateType FeatureUpdate` |

更新プログラムのインストール後も、自動では再起動しない。

## 3 Extra

### 3.1 実行条件

`Extra`を指定した場合は、この章の手順を記載の順に実行する。実行には、管理者権限が必要である。

### 3.2 タスクバー

タスクバーの設定は、[表8](#table-8)による。

<a id="table-8"></a>表8−タスクバーの設定

| 項目 | 手順 | 変更後の状態 | 戻すコマンド |
| --- | --- | --- | --- |
| タスクバーの配置 | `Set-WUTaskbarAlignment -Alignment Left` | タスクバーのアイコンを左に寄せる。 | `Set-WUTaskbarAlignment -Alignment Center` |

### 3.3 言語・SDK

インストールするソフトウェアは、[表9](#table-9)による。

<a id="table-9"></a>表9−言語・SDK

| ソフトウェア | 手順 |
| --- | --- |
| pnpm | `Install-WUPnpm` |
| pipx | `Install-WUPipx` |
| Go | `Install-WUGo` |
| Rust | `Install-WURust` |
| Ruby | `Install-WURuby` |
| Temurin JDK | `Install-WUJdk` |
| .NET SDK | `Install-WUDotNetSdk` |
| .NET Framework Developer Pack | `Install-WUDotNetFrameworkDeveloperPack` |
| Visual Studio Build Tools（C++によるデスクトップ開発） | `Install-WUVisualStudioBuildTools -Workload 'Microsoft.VisualStudio.Workload.VCTools'` |
| Visual Studio Community | `Install-WUVisualStudioCommunity` |
| Android Studio | `Install-WUAndroidStudio` |
| Android SDK | `Install-WUAndroidSdk` |
| Flutter SDK | `Install-WUFlutterSdk` |

### 3.4 コマンドラインツール

インストールするソフトウェアは、[表10](#table-10)による。

<a id="table-10"></a>表10−コマンドラインツール

| ソフトウェア | 手順 |
| --- | --- |
| GitHub CLI | `Install-WUGitHubCli` |
| GitVersion | `Install-WUGitVersion` |
| NuGet | `Install-WUNuGet` |
| ripgrep | `Install-WURipgrep` |
| fd | `Install-WUFd` |
| ShellCheck | `Install-WUShellCheck` |
| shfmt | `Install-WUShfmt` |
| aria2 | `Install-WUAria2` |
| SQLite | `Install-WUSqlite` |
| PostgreSQL | `Install-WUPostgreSql` |
| OpenSSL | `Install-WUOpenSsl` |
| FFmpeg | `Install-WUFfmpeg` |
| ImageMagick | `Install-WUImageMagick` |
| ExifTool | `Install-WUExifTool` |
| Graphviz | `Install-WUGraphviz` |
| PlantUML | `Install-WUPlantUml` |
| QMK CLI（QMK MSYSを含む） | `Install-WUQmkCli` |

### 3.5 開発用アプリ

インストールするソフトウェアは、[表11](#table-11)による。

<a id="table-11"></a>表11−開発用アプリ

| ソフトウェア | 手順 |
| --- | --- |
| Cursor | `Install-WUCursor` |
| Antigravity | `Install-WUAntigravity` |
| Claude Code | `Install-WUClaudeCode` |
| Claude Desktop | `Install-WUClaudeDesktop` |
| Codex CLI | `Install-WUCodex` |
| ChatGPT | `Install-WUChatGpt` |
| OpenCode | `Install-WUOpenCode` |
| Rancher Desktop | `Install-WURancherDesktop` |
| Sourcetree | `Install-WUSourceTree` |
| GitKraken | `Install-WUWingetPackage -Id 'Axosoft.GitKraken'` |
| TortoiseSVN | `Install-WUTortoiseSvn` |
| WinSCP | `Install-WUWinScp` |
| Wireshark | `Install-WUWireshark` |
| FlaUInspect | `Install-WUFlaUInspect` |
| QMK Toolbox | `Install-WUQmkToolbox` |

### 3.6 PowerShellモジュール

インストールするソフトウェアは、[表12](#table-12)による。

<a id="table-12"></a>表12−PowerShellモジュール

| ソフトウェア | 手順 |
| --- | --- |
| 7Zip4Powershell | `Install-WU7ZipPowerShellModule` |
| PSScriptAnalyzer | `Install-WUPSScriptAnalyzer` |
| PSWindowsUpdate | `Install-WUPSWindowsUpdate` |
| PowerShellのモジュール（PSSQLite、posh-git、posh-dotnet、npm-completion、DockerCompletion、DockerComposeCompletion） | `Install-SetupPSModule -Name 'PSSQLite', 'posh-git', 'posh-dotnet', 'npm-completion', 'DockerCompletion', 'DockerComposeCompletion'` |

### 3.7 ブラウザー・コミュニケーション

インストールするソフトウェアは、[表13](#table-13)による。

<a id="table-13"></a>表13−ブラウザー・コミュニケーション

| ソフトウェア | 手順 |
| --- | --- |
| Google Chrome | `Install-WUChrome` |
| Chromium | `Install-WUChromium` |
| Firefox | `Install-WUFirefox` |
| Brave | `Install-WUBrave` |
| Tor Browser | `Install-WUTorBrowser` |
| Chromeリモートデスクトップのホスト | `Install-WUChromeRemoteDesktopHost` |
| Thunderbird | `Install-WUThunderbird` |
| Discord | `Install-WUDiscord` |
| Slack | `Install-WUSlack` |
| Zoom | `Install-WUZoom` |
| Webex | `Install-WUWebex` |

### 3.8 ストレージ・VPN・ダウンロード

インストールするソフトウェアは、[表14](#table-14)による。

<a id="table-14"></a>表14−ストレージ・VPN・ダウンロード

| ソフトウェア | 手順 |
| --- | --- |
| Googleドライブ | `Install-WUGoogleDrive` |
| Dropbox | `Install-WUDropbox` |
| MEGAsync | `Install-WUMegaSync` |
| NordVPN | `Install-WUNordVpn` |
| ExpressVPN | `Install-WUExpressVpn` |
| qBittorrent | `Install-WUQBittorrent` |
| JDownloader | `Install-WUJDownloader` |
| HakuNeko | `Install-WUWingetPackage -Id 'HakuNeko.HakuNeko'` |

### 3.9 メディア・画像

インストールするソフトウェアは、[表15](#table-15)による。

<a id="table-15"></a>表15−メディア・画像

| ソフトウェア | 手順 |
| --- | --- |
| OBS Studio | `Install-WUObsStudio` |
| mpv.net | `Install-WUMpvNet` |
| K-Lite Codec Pack | `Install-WUKLiteCodecPack` |
| foobar2000 | `Install-WUFoobar2000` |
| foobar2000 Encoder Pack | `Install-WUFoobar2000EncoderPack` |
| GIMP | `Install-WUGimp` |
| PicView | `Install-WUPicView` |
| IrfanView | `Install-WUWingetPackage -Id 'IrfanSkiljan.IrfanView'` |
| FastStone Image Viewer | `Install-WUWingetPackage -Id 'FastStone.Viewer'` |
| Honeyview | `Install-WUWingetPackage -Id 'Bandisoft.Honeyview'` |
| ShareX | `Install-WUWingetPackage -Id 'ShareX.ShareX'` |
| Waifu2x-Extension-GUI | `Install-WUWaifu2xExtensionGui` |
| Adobe Acrobat Reader | `Install-WUAdobeAcrobatReader` |

### 3.10 オフィス

インストールするソフトウェアは、[表16](#table-16)による。

<a id="table-16"></a>表16−オフィス

| ソフトウェア | 手順 |
| --- | --- |
| Microsoft 365 Apps | `Install-WUWingetPackage -Id 'Microsoft.Office'` |

### 3.11 デスクトップの補助ツール

インストールするソフトウェアは、[表17](#table-17)による。

<a id="table-17"></a>表17−デスクトップの補助ツール

| ソフトウェア | 手順 |
| --- | --- |
| Ueli | `Install-WUUeli` |
| Listary | `Install-WUWingetPackage -Id 'Bopsoft.Listary'` |
| CopyQ | `Install-WUCopyQ` |
| PhraseExpress | `Install-WUPhraseExpress` |
| Ente Auth | `Install-WUWingetPackage -Id 'ente-io.auth-desktop'` |
| AutoHotkey | `Install-WUAutoHotkey` |
| Everything | `Install-WUEverything` |
| Everything CLI | `Install-WUEverythingCli` |
| WinRAR | `Install-WUWinRar` |
| Spacedrive | `Install-WUSpacedrive` |

### 3.12 システムの管理ツール

インストールするソフトウェアは、[表18](#table-18)による。

<a id="table-18"></a>表18−システムの管理ツール

| ソフトウェア | 手順 |
| --- | --- |
| System Informer | `Install-WUSystemInformer` |
| Autoruns | `Install-WUAutoruns` |
| Revo Uninstaller | `Install-WURevoUninstaller` |
| HWiNFO | `Install-WUHwInfo` |
| CrystalDiskInfo | `Install-WUCrystalDiskInfo` |
| CrystalDiskMark | `Install-WUCrystalDiskMark` |
| Rufus | `Install-WURufus` |
| メディア作成ツール | `Install-WUMediaCreationTool` |
| HDD LLF Low Level Format Tool | `Install-WUWingetPackage -Id 'HDDGURU.HDDLLFTool'` |

### 3.13 日本語環境

Windowsの言語リストに日本語がある場合だけ、この節の手順を実行する。

インストールするソフトウェアは、[表19](#table-19)による。

<a id="table-19"></a>表19−日本語環境

| ソフトウェア | 手順 |
| --- | --- |
| alt-ime-ahk | `Install-WUAltImeAhk` |
| LINE Desktop | `Install-WULine` |
| Cica | `Install-WUCica` |
| Noto Sans JP | `Install-WUNotoSansJp` |
| Noto Sans Mono CJK JP | `Install-WUNotoSansMonoCjkJp` |
| Source Han Mono | `Install-WUSourceHanMono` |

### 3.14 NVIDIAのGPU

NVIDIAのGPUがある場合だけ、この節の手順を実行する。

インストールするソフトウェアは、[表20](#table-20)による。

<a id="table-20"></a>表20−NVIDIAのGPU

| ソフトウェア | 手順 |
| --- | --- |
| NVIDIA CUDA Toolkit | `Install-WUCuda` |

## 4 Choco

`Choco`を指定した場合は、この章の手順を記載の順に実行する。実行には、管理者権限が必要である。

NVIDIAのGPUがない場合は、メッセージを表示して終了する。

インストールするソフトウェアは、[表21](#table-21)による。

<a id="table-21"></a>表21−Chocolateyによるインストール

| ソフトウェア | 手順 |
| --- | --- |
| Chocolatey | `if (-not (Test-WUCommand -Name 'choco.exe')) { Install-WUWingetPackage -Id 'Chocolatey.Chocolatey' }` |
| GeForce Game Readyドライバー | `Invoke-WUNativeCommand -Command 'choco.exe' -ArgumentList 'install', 'geforce-game-ready-driver', '--yes'` |

## 5 Scoop

`Scoop`を指定した場合は、この章の手順を記載の順に実行する。実行には、管理者ではない通常のウィンドウを使用する。

インストールするソフトウェアは、[表22](#table-22)による。

<a id="table-22"></a>表22−Scoopによるインストール

| ソフトウェア | 手順 |
| --- | --- |
| Scoop | `if (-not (Test-WUCommand -Name 'scoop.cmd')) { Invoke-RestMethod -Uri 'https://get.scoop.sh' \| Invoke-Expression }` |
| NirSoftのbucket（パッケージの配布元） | `Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'bucket', 'add', 'nirsoft'` |
| MonitorInfoView | `Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/monitorinfoview'` |
| MultiMonitorTool | `Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/multimonitortool'` |
| NirCmd | `Invoke-WUNativeCommand -Command 'scoop.cmd' -ArgumentList 'install', 'nirsoft/nircmd'` |

## 参考文献

| 本書の章 | 参考文献 | 概要 |
| --- | --- | --- |
| 2章 | [ADMX_ControlPanelDisplay Policy CSP \| Microsoft Learn](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-controlpaneldisplay) | ロック画面の表示を制御するポリシーの動作及びレジストリ値を示す。 |
| 2章 | [ADMX_CtrlAltDel Policy CSP \| Microsoft Learn](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-ctrlaltdel) | PCのロックを制御するポリシーの動作及びレジストリ値を示す。 |
| 2章 | [WindowsDefenderSecurityCenter Policy CSP \| Microsoft Learn](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-windowsdefendersecuritycenter) | Windowsセキュリティの通知を制御するポリシーの動作を示す。 |
| 2章 | [Update Policy CSP \| Microsoft Learn](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-update) | Windows Updateの通知を制御するポリシーの動作を示す。 |
| 2章 | [ADMX_WindowsExplorer Policy CSP \| Microsoft Learn](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-windowsexplorer) | 検索ボックスの候補を制御するポリシーの動作及びレジストリ値を示す。 |
| 2章 | [更新後のデバイスの再起動の管理 \| Microsoft Learn](https://learn.microsoft.com/ja-jp/windows/deployment/update/waas-restart) | 更新後の自動再起動を制御するレジストリ値及びその適用条件を示す。 |
