# WinSetup

Windows 11 を初期設定するための PowerShell 関数です。設定の変更とアプリのインストールには [PSWinUtil](https://github.com/yuusakuri/PSWinUtil) を使います。

| 関数 | 内容 | 管理者権限 |
| --- | --- | --- |
| `Invoke-Setup` | Windows の設定、不要なアプリの削除、Windows の機能、基本ツール、Windows Update | 必要 |
| `Invoke-SetupExtra` | タスクバーの左寄せ、開発ツール、アプリ | 必要 |
| `Invoke-SetupChoco` | Chocolatey でしか入らないもの（GeForce ドライバー）。NVIDIA の GPU がなければ何もしません | 必要 |
| `Invoke-SetupScoop` | Scoop でしか入らないもの（NirSoft の MonitorInfoView、MultiMonitorTool、NirCmd） | 不要 |

## 動作環境

- Windows 11
- Windows PowerShell 5.1
- PSWinUtil 2.0.0 以降

PSWinUtil は [README](https://github.com/yuusakuri/PSWinUtil/blob/master/README.ja.md) の手順でインストールします。2.0.0 のリリース前は、PSWinUtil のリポジトリで `.\dev.ps1 build` と `.\dev.ps1 import` を実行し、同じウィンドウで次の手順に進んでください。

## 使い方

実行する内容を確認します。何も変更しません。

```powershell
.\setup.ps1 -WhatIf
```

Windows PowerShell を管理者として開き、次の順に実行します。`Setup` の後は Windows を再起動してください。

```powershell
.\setup.ps1
```

```powershell
.\setup.ps1 Extra
```

```powershell
.\setup.ps1 Choco
```

Scoop は、管理者ではない通常のウィンドウで実行します。

```powershell
.\setup.ps1 Scoop
```

途中で失敗した項目があっても残りを実行し、最後に失敗した項目をまとめて表示します。何度でも実行し直せます。

## 手動で行うもの

次のものは、環境ごとの値が必要なので含めていません。

- Microsoft 365 以外の Office や、構成を変えた Microsoft 365: `Install-WUMicrosoftOffice -ConfigurationPath <構成ファイル>`（標準構成の Microsoft 365 は `Invoke-SetupExtra` でインストールします）
- cuDNN: `Install-WUCudnn -Version <バージョン> -CudaMajorVersion <CUDA のメジャーバージョン>`

## アプリを追加する

[WinSetup.psm1](WinSetup.psm1) の関数に 1 行追加します。次の順に探し、最初に見つかった方法を使います。Chocolatey と Scoop は最小限にします。

1. PSWinUtil の `Install-WU*`（`Invoke-SetupExtra`）
2. WinGet のパッケージを指定した `Install-WUWingetPackage -Id`（`Invoke-SetupExtra`）
3. Chocolatey（`Invoke-SetupChoco`）又は Scoop（`Invoke-SetupScoop`）

## テスト

PSWinUtil を読み込んだ Windows PowerShell で、Pester 5 以降を使って実行します。

```powershell
Invoke-Pester -Path .\tests
```
