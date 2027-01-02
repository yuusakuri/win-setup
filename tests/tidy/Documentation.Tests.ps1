# Checks that the documents match the steps. Run like the other tests, after importing PSWinUtil 2.

BeforeDiscovery {
    $chapters = @(
        @{ Name = 'Setup'; File = 'Invoke-Setup.ps1' }
        @{ Name = 'Extra'; File = 'Invoke-SetupExtra.ps1' }
        @{ Name = 'Choco'; File = 'Invoke-SetupChoco.ps1' }
        @{ Name = 'Scoop'; File = 'Invoke-SetupScoop.ps1' }
    )
}

BeforeAll {
    $script:root = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
    $script:reference = Get-Content -LiteralPath "$script:root\docs\reference\setup-steps.md" -Encoding UTF8

    # Returns the cells of every table row in the chapter, such as '## 2 Setup', without the escapes of Markdown.
    function Get-ChapterRow {
        param([string]$Name)

        $inChapter = $false
        foreach ($line in $script:reference) {
            if ($line -match '^## ') {
                $inChapter = $line -match "^## \d+ $Name$"
            } elseif ($inChapter -and $line -match '^\| (.+) \|$') {
                , @($Matches[1] -split ' (?<!\\)\| ' | ForEach-Object { $_.Replace('\|', '|') })
            }
        }
    }
}

Describe 'Documentation' {
    It 'lists the steps of <Name> in order' -ForEach $chapters {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile("$script:root\presets\$File", [ref]$null, [ref]$null)
        # The reference leaves out error handling, output, and confirmation.
        $steps = @($ast.FindAll({ $args[0] -is [System.Management.Automation.Language.ScriptBlockExpressionAst] }, $true) |
                ForEach-Object {
                    $_.ScriptBlock.EndBlock.Extent.Text -replace ' \| Out-Null$' -replace ' -ErrorAction Stop' -replace
                    ' -ContinueExitCodes \d+(, \d+)*' -replace ' -Confirm:\$false'
                })

        $documented = @(Get-ChapterRow -Name $Name | Where-Object { $_[1] -match '^`.+`$' } | ForEach-Object { $_[1].Trim('`') })

        $steps.Count | Should -BeGreaterThan 0
        $documented | Should -Be $steps
    }

    It 'lists the apps to remove in order' {
        $apps = (Get-Content -LiteralPath "$script:root\config\appx.json" -Raw -Encoding UTF8 | ConvertFrom-Json).name

        # Only the table of apps has code in the first column.
        $documented = @(Get-ChapterRow -Name 'Setup' | Where-Object { $_[0] -match '^`.+`$' } | ForEach-Object { $_[0].Trim('`') })

        $documented | Should -Be $apps
    }

    It 'names only PSWinUtil commands that exist' {
        $documents = Get-Item -Path "$script:root\*.md", "$script:root\docs\*\*.md"
        $names = $documents | ForEach-Object { [regex]::Matches((Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8), '\b[A-Z][a-z]+-WU\w+') } |
            ForEach-Object Value | Sort-Object -Unique

        $names.Count | Should -BeGreaterThan 100
        $names | Where-Object { -not (Get-Command -Name $_ -Module 'PSWinUtil' -ErrorAction Ignore) } | Should -BeNullOrEmpty
    }

    It 'links only to files that exist' {
        $missing = foreach ($document in Get-Item -Path "$script:root\*.md", "$script:root\docs\*\*.md") {
            foreach ($link in [regex]::Matches((Get-Content -LiteralPath $document.FullName -Raw -Encoding UTF8), '\]\((?!https?:|#)([^)#]+)')) {
                $target = Join-Path -Path $document.DirectoryName -ChildPath $link.Groups[1].Value
                if (-not (Test-Path -LiteralPath $target)) { "$($document.Name): $($link.Groups[1].Value)" }
            }
        }

        $missing | Should -BeNullOrEmpty
    }
}
