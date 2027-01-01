# win-setup

This is PowerShell scripts and configuration files for automating the settings and installation of each app after installing Windows 10.

You can run these setup scripts many times.

## System requirements

- Windows 10
- PowerShell 5.1 (or later)

## Usage

Start PowerShell and execute the following scripts in order.

### Step 1: Install win-setup

```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process, CurrentUser -Force

$scoopBuckets = @{
    'extras'    = ''
    'yuusakuri' = 'https://github.com/yuusakuri/scoop-bucket.git'
}
$scoopDepends = @(
    @{
        CmdName = 'win-setup'
        AppName = 'yuusakuri/win-setup'
    }
) |
Where-Object { !(Get-Command -Name $_.CmdName -ErrorAction Ignore) }

$installWuAppArgs = @{
    Optimize = @()
    Force    = $true
    Unsafe   = $true
}
if ($scoopDepends) {
    $installWuAppArgs += @{
        ScoopBucket = $scoopBuckets
        ScoopApp    = $scoopDepends.AppName
    }
    $installWuAppArgs.Optimize += 'Scoop'
}

if ($scoopDepends) {
    Invoke-Expression (New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/yuusakuri/PSWinUtil/master/functions/Install-App.ps1')
    PSWinUtil\Install-App @installWuAppArgs
}
```

### Step 2: Example

#### Get help

```
win-setup help
```

#### Setup Windows

##### Pattern 1

Full setup. It also installs GUI apps. You need administrator privileges. In addition, a manual reboot is required after the execution is complete. Task Scheduler automatically runs the rest of the setup process after a reboot.

```
win-setup setup
```

##### Pattern 2

Only execute processes that do not require administrator privileges. No administrator privileges are required. In addition, there is no need to reboot after the execution is complete.

```
win-setup setup -NoAdmin
```

##### Pattern 3

Minimal setup.

```
win-setup setup -Minimal
```
