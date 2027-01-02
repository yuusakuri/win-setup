# Windows 11を初期設定する

## 1 はじめに

### 1.1 概要

本書は、WinSetupでWindows 11を初期設定する手順を説明します。

### 1.2 背景

実行する手順の全ては、[初期設定の手順一覧](../reference/setup-steps.md)に記載しています。

## 2 前提条件

開始する前に、次の条件を満たします。

- Windows 11で、管理者権限のあるアカウントにサインインしています。
- インターネットに接続しています。
- [READMEのインストール](../../README.md#インストール)が完了しています。

コマンドは、Windows PowerShell 5.1で、WinSetupのディレクトリから実行します。

## 3 初期設定

1. Windows PowerShellを管理者として開きます。

2. 実行する手順を確認します。

   ```powershell
   .\setup.ps1 -WhatIf
   ```

3. 初期設定を実行します。

   ```powershell
   .\setup.ps1
   ```

4. Windowsを再起動します。

5. Windows PowerShellを管理者として開きます。

6. 開発ツールとアプリをインストールします。

   ```powershell
   .\setup.ps1 Extra
   ```

7. NVIDIAのGPUがある場合は、GeForceドライバーをインストールします。

   ```powershell
   .\setup.ps1 Choco
   ```

8. Windows PowerShellを、管理者ではない通常のウィンドウで開きます。

9. NirSoftのツールをインストールします。

   ```powershell
   .\setup.ps1 Scoop
   ```

10. Windowsを再起動します。

## 4 環境に合わせた値が必要なソフトウェア

次のソフトウェアは、必要な場合に、管理者として開いたWindows PowerShellでインストールします。

- cuDNNは、使用するソフトウェアが対応するバージョンを指定してインストールします。`<バージョン>`はcuDNNのバージョンに、`<CUDAのメジャーバージョン>`は`12`のような数値に置き換えます。

  ```powershell
  Install-WUCudnn -Version <バージョン> -CudaMajorVersion <CUDAのメジャーバージョン>
  ```

- Microsoft 365以外のOfficeは、Office展開ツールの構成ファイルを指定してインストールします。`<構成ファイル>`は、構成ファイルのパスに置き換えます。

  ```powershell
  Install-WUMicrosoftOffice -ConfigurationPath <構成ファイル>
  ```

## 5 結果の確認

`setup.ps1`は、実行中の手順を`[Setup 1/33]`のような番号とともに表示します。エラーを表示せずに終了した場合は、全ての手順が成功しています。

## 6 失敗した場合の対処

一部の手順が失敗した場合も、`setup.ps1`は残りの手順を実行し、失敗した手順を最後にまとめて表示します。

エラーの原因と対処は、[表1](#table-1)によります。

<a id="table-1"></a>表1−エラーの原因と対処

| エラー | 原因 | 対処 |
| --- | --- | --- |
| `PSWinUtil 2.0.0 or later is required.` | PSWinUtil 2.0.0以降がインストールされていません。 | [READMEのインストール](../../README.md#インストール)の手順を実行します。 |
| `Run Setup in an elevated Windows PowerShell window.` | 管理者ではないウィンドウで実行しています。 | Windows PowerShellを管理者として開き、同じコマンドを実行します。 |
| `Setup finished with 1 failure(s).` | 続けて表示された手順が失敗しています。 | 表示された原因を解消し、同じコマンドを実行します。 |
