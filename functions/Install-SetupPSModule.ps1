function Install-SetupPSModule {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Name
    )

    Install-PackageProvider -Name 'NuGet' -MinimumVersion '2.8.5.201' -Scope CurrentUser -Force | Out-Null
    foreach ($moduleName in $Name) {
        if (-not (Get-Module -Name $moduleName -ListAvailable)) {
            Install-Module -Name $moduleName -Repository PSGallery -Scope CurrentUser -Force -AllowClobber
        }
    }
}
