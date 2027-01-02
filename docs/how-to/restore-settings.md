# 設定を元に戻す

## 1 はじめに

### 1.1 概要

本書は、WinSetupが変更した設定、Windowsの機能及び削除したアプリを戻す手順を説明します。

### 1.2 背景

戻すコマンドは、[初期設定の手順一覧](../reference/setup-steps.md)の“戻すコマンド”の列に、設定ごとに記載しています。

## 2 前提条件

開始する前に、次の条件を満たします。

- 設定を変更したアカウントにサインインしています。
- PSWinUtil 2.0.0以降をインストールしています。

## 3 設定及びWindowsの機能

1. Windows PowerShellを管理者として開きます。

2. [初期設定の手順一覧](../reference/setup-steps.md)で、戻す設定のコマンドを確認します。

3. 確認したコマンドを実行します。次の例は、PCのロックとWindowsセキュリティの通知を戻します。

   ```powershell
   Enable-WULockScreen
   Enable-WULockWorkstation
   Enable-WUWindowsSecurityAllNotifications
   Enable-WUWindowsSecurityNonCriticalNotifications
   ```

4. Windowsを再起動します。

5. 戻した設定を確認します。PCのロックを戻した場合は、Windowsキーを押しながらLキーを押すと、PCがロックされます。

## 4 サウンド

1. Windows PowerShellで、サウンドの設定画面を開きます。

   ```powershell
   control.exe mmsys.cpl,,2
   ```

2. “サウンド設定”で“Windows 標準”を選択します。

3. “OK”を選択します。

4. “サウンド”タブをもう一度開き、“サウンド設定”に“Windows 標準”が表示されることを確認します。

## 5 削除したアプリ

1. Microsoft Storeを開きます。

2. 削除したアプリを検索し、インストールします。

3. スタートにアプリが表示されることを確認します。

Microsoft Storeで提供が終了したアプリは、再インストールが不可能です。
