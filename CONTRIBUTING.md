# 貢献方法

WinSetupの手順を変更し、テストして、PRを作成する方法を説明します。

## 開発環境

Windows 11のWindows PowerShell 5.1を使用します。

- PSWinUtil 2.0.0以降を、[PSWinUtilのREADME](https://github.com/yuusakuri/PSWinUtil/blob/master/README.ja.md)の手順でインストールします。
- Pester 5以降とPSScriptAnalyzerをインストールします。

```powershell
Install-Module -Name Pester, PSScriptAnalyzer -Scope CurrentUser -Force -SkipPublisherCheck
```

## 手順の変更

変更する内容に応じて、次のファイルを編集します。

| 変更する内容 | ファイル |
| --- | --- |
| 全てのPCに必要な設定と基本ツール | [`presets/Invoke-Setup.ps1`](presets/Invoke-Setup.ps1) |
| 好みの設定、開発ツール、アプリ | [`presets/Invoke-SetupExtra.ps1`](presets/Invoke-SetupExtra.ps1) |
| Chocolateyだけで提供されるもの | [`presets/Invoke-SetupChoco.ps1`](presets/Invoke-SetupChoco.ps1) |
| Scoopだけで提供されるもの | [`presets/Invoke-SetupScoop.ps1`](presets/Invoke-SetupScoop.ps1) |
| 削除するアプリ | [`config/appx.json`](config/appx.json) |

`presets/`には、1行に一つの手順を記載します。手順から呼び出す補助関数は、`functions/`に1ファイルに一つずつ置きます。

インストール方法は、[WinGetを優先する](docs/explanation/architecture.md#3-wingetを優先する)の順に選択します。

手順又は削除するアプリを変更した場合は、[初期設定の手順一覧](docs/reference/setup-steps.md)の同じ位置の行も変更します。

## テスト

PSWinUtilを読み込んだWindows PowerShellで、テストを実行します。`tests/tidy/`のテストは、手順とドキュメントの一致を検証します。

```powershell
Import-Module PSWinUtil
Invoke-Pester -Path .\tests
```

コードの問題を検査します。

```powershell
'setup.ps1', 'functions', 'presets', 'tests' | ForEach-Object { Invoke-ScriptAnalyzer -Path $_ -Recurse -Severity Error }
```

PRでは、同じテストと検査を[CI](.github/workflows/ci.yml)で実行します。
