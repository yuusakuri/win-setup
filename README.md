# WinSetup

Windows 11の設定の変更、不要なアプリの削除及びアプリのインストールを、コマンドで実行するPowerShellスクリプトです。

設定の変更とアプリのインストールには、[PSWinUtil](https://github.com/yuusakuri/PSWinUtil)を使用します。

## セキュリティ

引数を省略して実行すると、次の設定が変更されます。

- ロック画面と、キーボードの操作によるPCのロックが無効になります。
- Windowsセキュリティの通知が、脅威の検出を含めて全て表示されなくなります。
- Windows Updateの通知が、再起動の警告を含めて全て表示されなくなります。

必要な設定は、[設定を元に戻す](docs/how-to/restore-settings.md)の手順で戻します。

## インストール

1. PSWinUtil 2.0.0以降を、[PSWinUtilのREADME](https://github.com/yuusakuri/PSWinUtil/blob/master/README.ja.md)の手順でインストールします。
2. このリポジトリをクローンします。

```powershell
git clone https://github.com/yuusakuri/win-setup.git
```

PSWinUtil 2.0.0のリリース前は、PSWinUtilのリポジトリで`.\dev.ps1 build`と`.\dev.ps1 import`を実行し、同じウィンドウでWinSetupを実行します。

## 使い方

`-WhatIf`を付けると、変更せずに、実行する手順だけを表示します。

```powershell
.\setup.ps1 -WhatIf
```

管理者として開いたWindows PowerShellで、初期設定を実行します。

```powershell
.\setup.ps1
```

引数で、実行する手順を選択します。

| 引数 | 内容 |
| --- | --- |
| なし | Windowsの設定、不要なアプリの削除、Windowsの機能、基本ツール、Windows Update |
| `Extra` | タスクバーの左寄せ、開発ツール、アプリ |
| `Choco` | GeForceドライバー |
| `Scoop` | NirSoftのMonitorInfoView、MultiMonitorTool、NirCmd |

実行する順序、再起動の時期及び失敗した場合の対処は、[Windows 11を初期設定する](docs/how-to/set-up-windows.md)に記載しています。

## ドキュメント

| 文書 | 内容 |
| --- | --- |
| [Windows 11を初期設定する](docs/how-to/set-up-windows.md) | 準備から実行結果の確認までの手順 |
| [設定を元に戻す](docs/how-to/restore-settings.md) | 変更した設定、機能及び削除したアプリを戻す手順 |
| [初期設定の手順一覧](docs/reference/setup-steps.md) | 引数ごとに変更する設定、削除するアプリ及びインストールするソフトウェアの一覧 |
| [手順を四つの引数に分けた理由](docs/explanation/architecture.md) | 引数の分け方、インストール方法の優先順位及びファイルの構成 |

## 貢献方法

[貢献方法](CONTRIBUTING.md)に、手順を変更する方法とテストの実行方法を記載しています。

## ライセンス

[MIT License](LICENSE)
