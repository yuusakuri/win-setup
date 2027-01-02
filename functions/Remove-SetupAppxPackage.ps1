# Removes the apps in config/appx.json, whose names can contain wildcards.
# Microsoft 365 installs Microsoft.Office.ActionsServer, so the list has no Microsoft.Office.* entry.
function Remove-SetupAppxPackage {
    $path = Join-Path -Path $PSScriptRoot -ChildPath '..\config\appx.json'
    foreach ($app in (Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json)) {
        Get-AppxPackage -Name $app.name | Remove-AppxPackage
    }
}
