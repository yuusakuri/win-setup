# WinSetup

Windows 11を初期設定するためのPowerShellスクリプトです。

設定の変更とアプリのインストールには、[PSWinUtil](https://github.com/yuusakuri/PSWinUtil)を使います。

## インストール

Windows 11のWindows PowerShell 5.1で使います。

1. PSWinUtil 2.0.0以降を、[PSWinUtilのREADME](https://github.com/yuusakuri/PSWinUtil/blob/master/README.ja.md)の手順でインストールします。2.0.0のリリース前は、PSWinUtilのリポジトリで`.\dev.ps1 build`と`.\dev.ps1 import`を実行し、同じウィンドウで次の手順に進みます。
2. このリポジトリをクローンし、そのディレクトリに移動します。

## 使い方

Windows PowerShellを管理者として開き、最初に次のコマンドを実行します。終わったら、Windowsを再起動してください。

```powershell
.\setup.ps1
```

再起動した後に、もう一度管理者として開き、残りを実行します。

```powershell
.\setup.ps1 Extra
.\setup.ps1 Choco
```

Scoopは、管理者ではない通常のウィンドウで実行します。

```powershell
.\setup.ps1 Scoop
```

| 引数 | 内容 |
| --- | --- |
| なし | Windowsの設定、不要なアプリの削除、Windowsの機能、基本ツール、Windows Update |
| `Extra` | タスクバーの左寄せ、開発ツール、アプリ |
| `Choco` | Chocolateyでしか入らないもの（GeForceドライバー）。NVIDIAのGPUがあるPCだけが対象です。 |
| `Scoop` | Scoopでしか入らないもの（NirSoftのMonitorInfoView、MultiMonitorTool、NirCmd） |

`-WhatIf`を付けると、実行する内容だけを表示します。失敗した項目があっても残りを実行し、最後にまとめて表示します。原因を解消したら、同じコマンドを再度実行してください。

### 手動でインストールするもの

次のものは、環境に合わせた値を指定してインストールします。

- cuDNN：`Install-WUCudnn -Version <バージョン> -CudaMajorVersion <CUDAのメジャーバージョン>`
- Microsoft 365以外のOffice：`Install-WUMicrosoftOffice -ConfigurationPath <構成ファイル>`

## 内容の変更

| 変更する内容 | ファイル |
| --- | --- |
| 全てのPCに必要な設定と基本ツール | [`presets/Invoke-Setup.ps1`](presets/Invoke-Setup.ps1) |
| 好みの設定、開発ツール、アプリ | [`presets/Invoke-SetupExtra.ps1`](presets/Invoke-SetupExtra.ps1) |
| Chocolateyでしか入らないもの | [`presets/Invoke-SetupChoco.ps1`](presets/Invoke-SetupChoco.ps1) |
| Scoopでしか入らないもの | [`presets/Invoke-SetupScoop.ps1`](presets/Invoke-SetupScoop.ps1) |
| 削除するアプリ | [`config/appx.json`](config/appx.json) |

`presets/`のファイルでは、1行が一つの手順です。手順から呼び出す補助関数は、`functions/`に1ファイルにつき一つ置きます。

アプリのインストール方法は、次の順に探します。

1. PSWinUtilの`Install-WU*`
2. WinGetのパッケージ（`Install-WUWingetPackage -Id <ID>`）
3. Chocolatey又はScoop

## 貢献方法

変更した後に、PSWinUtilを読み込んだWindows PowerShellで、Pester 5以降を使ってテストを実行します。

```powershell
Invoke-Pester -Path .\tests
```

同じテストを、PRごとに[CI](.github/workflows/ci.yml)でも実行します。

## ライセンス

[MIT License](LICENSE)
