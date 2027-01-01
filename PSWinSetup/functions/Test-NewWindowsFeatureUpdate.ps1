function Test-WSNewWindowsFeatureUpdate {
    [CmdletBinding()]
    param (
    )

    function Get-Windows10ReleaseInfomation {
        [CmdletBinding()]
        param (
        )

        $winReleaseHtmlStr = ''
        $winReleaseHtmlStr = (New-Object System.Net.WebClient).DownloadString('https://winreleaseinfoprod.blob.core.windows.net/winreleaseinfoprod/en-US.html')
        if (!$winReleaseHtmlStr) {
            return
        }

        $winReleaseHtml = (New-Object AngleSharp.Html.Parser.HtmlParser).ParseDocument($winReleaseHtmlStr)
        if (!$winReleaseHtml) {
            return
        }

        $versionTbodyTags = $winReleaseHtml.QuerySelectorAll('#winrelinfo_container .cells-centered tbody')

        if (!$versionTbodyTags.Length) {
            Write-Error "Cannot find version table from Windows10 Release Infomation."
            return
        }

        [PSCustomObject]@{
            'currentVersions' = [PSCustomObject]@{
                'semiAnnualChannel'                          = . {
                    $aTbodyTag = $versionTbodyTags[0]

                    $tableName = 'Semi-Annual Channel'

                    $thTagContents = @()
                    $thTagContents += $aTbodyTag.QuerySelectorAll('th') | Select-Object -ExpandProperty TextContent

                    $validThTagContents = @(
                        'Version'
                        'Servicing option'
                        'Availability date'
                        'OS build'
                        'Latest revision date'
                        'End of service: Home, Pro, Pro Education and Pro for Workstations'
                        'End of service: Enterprise, Education and IoT Enterprise'
                    )
                    if (!(@(Compare-Object $thTagContents $validThTagContents -SyncWindow 0).Length -eq 0)) {
                        Write-Debug ((@("The <th> tags of '$tableName':") + @($thTagContents | Format-Table | Out-String)) -join [System.Environment]::NewLine)
                        Write-Error ("The content of the <th> tags of '$tableName' has changed.")
                        break
                    }

                    $trTags = $aTbodyTag.QuerySelectorAll('tr') | Select-Object -SkipIndex 0

                    foreach ($aTrTag in $trTags) {
                        $tdTags = $aTrTag.QuerySelectorAll('td')

                        [PSCustomObject]@{
                            version                                                              = $tdTags[0] | Select-Object -ExpandProperty TextContent
                            servicingOption                                                      = $tdTags[1] | Select-Object -ExpandProperty TextContent
                            availabilityDate                                                     = $tdTags[2] | Select-Object -ExpandProperty TextContent
                            osBuild                                                              = $tdTags[3] | Select-Object -ExpandProperty TextContent
                            latestRevisionDate                                                   = $tdTags[4] | Select-Object -ExpandProperty TextContent
                            endOfServiceHomeAndProAndProEducationAndProForWorkstationsAndIoTCore = $tdTags[5] | Select-Object -ExpandProperty TextContent
                            endOfServiceEnterpriseAndEducationAndIotEnterprise                   = $tdTags[6] | Select-Object -ExpandProperty TextContent
                            microsoftRecommends                                                  = $tdTags.Length -eq 8 -and ($tdTags[7] | Select-Object -ExpandProperty TextContent) -eq 'Microsoft recommends'
                        }
                    }
                }
                'enterpriseAndIotEnterpriseLtsbLtscEditions' = . {
                    $aTbodyTag = $versionTbodyTags[1]

                    $tableName = 'Enterprise and IoT Enterprise LTSB/LTSC editions'

                    $thTagContents = @()
                    $thTagContents += $aTbodyTag.QuerySelectorAll('th') | Select-Object -ExpandProperty TextContent

                    $validThTagContents = @(
                        'Version'
                        'Servicing option'
                        'Availability date'
                        'OS build'
                        'Latest revision date'
                        'Mainstream support end date'
                        'Extended support end date'
                    )
                    if (!(@(Compare-Object $thTagContents $validThTagContents -SyncWindow 0).Length -eq 0)) {
                        Write-Debug ((@("The <th> tags of '$tableName':") + @($thTagContents | Format-Table | Out-String)) -join [System.Environment]::NewLine)
                        Write-Error ("The content of the <th> tags of '$tableName' has changed.")
                        break
                    }

                    $trTags = $aTbodyTag.QuerySelectorAll('tr') | Select-Object -SkipIndex 0

                    foreach ($aTrTag in $trTags) {
                        $tdTags = $aTrTag.QuerySelectorAll('td')

                        [PSCustomObject]@{
                            version                  = $tdTags[0] | Select-Object -ExpandProperty TextContent
                            servicingOption          = $tdTags[1] | Select-Object -ExpandProperty TextContent
                            availabilityDate         = $tdTags[2] | Select-Object -ExpandProperty TextContent
                            oSBuild                  = $tdTags[3] | Select-Object -ExpandProperty TextContent
                            latestRevisionDate       = $tdTags[4] | Select-Object -ExpandProperty TextContent
                            mainstreamSupportEndDate = $tdTags[5] | Select-Object -ExpandProperty TextContent
                            extendedSupportEndDate   = $tdTags[6] | Select-Object -ExpandProperty TextContent
                        }
                    }
                }
            }
            'releaseHistory'  = $versionTbodyTags |
            Select-Object -SkipIndex 0, 1 |
            ForEach-Object {
                $aTbodyTag = $_
                $tableName = 'Windows 10 release history'

                $thTagContents = @()
                $thTagContents += $aTbodyTag.QuerySelectorAll('th') | Select-Object -ExpandProperty TextContent

                $validThTagContents = @(
                    'OS build'
                    'Availability date'
                    'Servicing option'
                    'Kb article'
                )
                if (!(@(Compare-Object $thTagContents $validThTagContents -SyncWindow 0).Length -eq 0)) {
                    Write-Debug ((@("The <th> tags of '$tableName':") + @($thTagContents | Format-Table | Out-String)) -join [System.Environment]::NewLine)
                    Write-Error ("The content of the <th> tags of '$tableName' has changed.")
                    break
                }

                $trTags = $aTbodyTag.QuerySelectorAll('tr') | Select-Object -SkipIndex 0

                foreach ($aTrTag in $trTags) {
                    $tdTags = $aTrTag.QuerySelectorAll('td')

                    [PSCustomObject]@{
                        osBuild          = $tdTags[0] | Select-Object -ExpandProperty TextContent
                        availabilityDate = $tdTags[1] | Select-Object -ExpandProperty TextContent
                        servicingOption  = $tdTags[2] | Select-Object -ExpandProperty TextContent
                        kbArticle        = $tdTags[3] | Select-Object -ExpandProperty TextContent
                    }
                }
            }
        }
    }

    function Get-Windows10BuildVersionOfWindows10UpdateAssistant {
        [CmdletBinding()]
        param (
        )

        $updateAssistantManifestStr = ''
        $updateAssistantManifestStr = (New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/Ash258/Scoop-Ash258/main/bucket/Windows10UpdateAssistant.json')
        if (!$updateAssistantManifestStr) {
            return
        }

        $updateAssistantManifestJson = $updateAssistantManifestStr | ConvertFrom-Json
        if (!$updateAssistantManifestJson) {
            return
        }

        if (!($updateAssistantManifestJson | Get-Member -MemberType Properties | Where-Object { $_.Name -eq 'version' })) {
            Write-Error "Cannot find version in Windows10UpdateAssistant scoop manifest."
            return
        }

        try {
            $availabilityDateOfUpdateAssistant = [datetime]$updateAssistantManifestJson.version
        }
        catch {
            Write-Error "Cannot convert version in Windows10UpdateAssistant scoop manifest to Datetime."
            return
        }

        Get-Windows10ReleaseInfomation |
        Select-Object -ExpandProperty currentVersions |
        Select-Object -ExpandProperty semiAnnualChannel |
        Where-Object {
            $aWin10VersionInfo = $_
            $aWin10VersionAvailabilityDate = [datetime]$aWin10VersionInfo.availabilityDate
            if (!($aWin10VersionAvailabilityDate.Month -eq $availabilityDateOfUpdateAssistant.Month)) {
                return $false
            }
            if (!($aWin10VersionAvailabilityDate.Year -eq $availabilityDateOfUpdateAssistant.Year)) {
                return $false
            }
            return $true
        } |
        Select-Object -First 1 |
        Select-Object -ExpandProperty osBuild
    }

    PSWinUtil\Import-Assembly -Name 'AngleSharp'

    $OSVersion = ([System.Environment]::OSVersion).Version

    if ($OSVersion.Major -eq 10) {
        $latestOsBuild = Get-Windows10BuildVersionOfWindows10UpdateAssistant

        if (!$latestOsBuild) {
            Write-Error "Failed to get the latest build of Windows 10."
            return
        }

        if (!($latestOsBuild -match '^(?<osBuildNumber>\d+)')) {
            return
        }
        $latestOsBuildNumber = $Matches['osBuildNumber']

        Write-Debug "Latest OS Build Number: $latestOsBuildNumber"
        Write-Debug "Current OS Build Number: $($OSVersion.Build)"

        return (PSWinUtil\Test-Version -Version $OSVersion.Build -ExclusiveMinimumVersion $latestOsBuildNumber)
    }
}
