$psWinSetupDir = Convert-Path $PSScriptRoot
$psWinSetupTaskDir = Join-Path $psWinSetupDir 'task'
$psWinSetupFunctionDir = Join-Path $psWinSetupDir 'functions'

# Public functions
$functionScripts = Get-ChildItem -LiteralPath $psWinSetupFunctionDir -Recurse -File
foreach ($aFunctionScript in $functionScripts) {
    . $aFunctionScript.FullName
    Set-Alias -Name $aFunctionScript.BaseName -Value ($aFunctionScript.BaseName -replace '-', '-WS')
}

# Resolve dependencies
$argsOfInstallPackageAndPackageManager = @{}
$depends = @{
    ScoopAppName = @(
        @{
            CommandName = 'PSWinUtil\Find-Path'
            PackageName = 'yuusakuri/pswinutil'
        }
    )

    ScoopBucket  = @{
        'yuusakuri' = 'https://github.com/yuusakuri/scoop-bucket.git'
    }
}
foreach ($dependType in ([string[]]$depends.Keys)) {
    if ($dependType -eq 'ScoopBucket') {
        continue
    }

    if (!$depends.$dependType) {
        continue
    }

    $dependsToInstall = @()
    $dependsToInstall += $depends.$dependType |
    Where-Object { 'CommandName' -in $depends.$dependType.Keys -and !(Get-Command -Name $_.CommandName -ErrorAction Ignore) } |
    Select-Object -ExpandProperty PackageName

    if (!$dependsToInstall) {
        continue
    }

    $argsOfInstallPackageAndPackageManager += @{
        $dependType = $dependsToInstall
    }

    if ($dependType -eq 'ScoopAppName') {
        if ('ScoopBucket' -in $depends.Keys) {
            $argsOfInstallPackageAndPackageManager += @{
                ScoopBucket = $depends.ScoopBucket
            }
        }

        $argsOfInstallPackageAndPackageManager += @{
            PackageManagerToReinstallFailedPackage = 'Scoop'
        }
    }
}

if ($argsOfInstallPackageAndPackageManager.Count -ne 0) {
    Write-Verbose "Resolving dependencies..."
    Invoke-Expression (New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/yuusakuri/PSWinUtil/master/functions/Install-PackageAndPackageManager.ps1')
    PSWinUtil\Install-PackageAndPackageManager @argsOfInstallPackageAndPackageManager -SkipIntegrityVerification
}
