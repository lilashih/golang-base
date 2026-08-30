$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$env:GOCACHE = Join-Path $root '.gocache'
$release = Join-Path $root 'release'
$versionInfoJson = Join-Path $root 'versioninfo.json'
$resourceSyso = Join-Path $root 'resource.syso'
$outputExe = Join-Path $release 'app.exe'
$temporaryExe = Join-Path $release 'app.build.exe'
$goversioninfoVersion = 'v1.5.0'

function Invoke-GoCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $Arguments
    )

    & go @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "go $($Arguments -join ' ') 執行失敗，結束碼：$LASTEXITCODE"
    }
}

function Read-AppMetadata {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "找不到應用程式設定檔：$Path"
    }

    $content = Get-Content -LiteralPath $Path -Raw
    $nameMatch = [regex]::Match($content, '(?m)^\s*AppName\s*=\s*"([^"]+)"')
    $versionMatch = [regex]::Match($content, '(?m)^\s*AppVersion\s*=\s*"([^"]*)"')

    if (-not $nameMatch.Success) {
        throw 'src\core\config\app.go 缺少有效的 AppName 常數。'
    }
    if (-not $versionMatch.Success) {
        throw 'src\core\config\app.go 缺少 AppVersion 常數。'
    }

    $version = $versionMatch.Groups[1].Value
    $numericVersionMatch = [regex]::Match($version, '^(\d+)\.(\d+)\.(\d+)$')
    if (-not $numericVersionMatch.Success) {
        throw "AppVersion 必須是三段非負整數，例如 1.2.3；目前為：$version"
    }

    $versionParts = @()
    for ($index = 1; $index -le 3; $index++) {
        [uint16] $value = 0
        if (-not [uint16]::TryParse($numericVersionMatch.Groups[$index].Value, [ref] $value)) {
            throw "AppVersion 每一段必須介於 0 至 65535；目前為：$version"
        }
        $versionParts += $value
    }

    return [pscustomobject]@{
        Name = $nameMatch.Groups[1].Value
        Version = $version
        Major = $versionParts[0]
        Minor = $versionParts[1]
        Patch = $versionParts[2]
    }
}

function New-VersionInfoJson {
    param(
        [Parameter(Mandatory = $true)]
        [pscustomobject] $Metadata,

        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $versionInfo = [ordered]@{
        FixedFileInfo = [ordered]@{
            FileVersion = [ordered]@{
                Major = $Metadata.Major
                Minor = $Metadata.Minor
                Patch = $Metadata.Patch
                Build = 0
            }
            ProductVersion = [ordered]@{
                Major = $Metadata.Major
                Minor = $Metadata.Minor
                Patch = $Metadata.Patch
                Build = 0
            }
            FileFlagsMask = '3f'
            FileFlags = '00'
            FileOS = '040004'
            FileType = '01'
            FileSubType = '00'
        }
        StringFileInfo = [ordered]@{
            Comments = ''
            CompanyName = ''
            FileDescription = $Metadata.Name
            FileVersion = $Metadata.Version
            InternalName = $Metadata.Name
            LegalCopyright = ''
            LegalTrademarks = ''
            OriginalFilename = 'app.exe'
            PrivateBuild = ''
            ProductName = $Metadata.Name
            ProductVersion = $Metadata.Version
            SpecialBuild = ''
        }
        VarFileInfo = [ordered]@{
            Translation = [ordered]@{
                LangID = '0404'
                CharsetID = '04B0'
            }
        }
    }

    $json = $versionInfo | ConvertTo-Json -Depth 5
    [System.IO.File]::WriteAllText($Path, $json, [System.Text.UTF8Encoding]::new($false))
}

New-Item -ItemType Directory -Force -Path $release | Out-Null
Push-Location $root

try {
    $metadata = Read-AppMetadata -Path (Join-Path $root 'src\core\config\app.go')

    $runningApp = Get-Process -Name ([System.IO.Path]::GetFileNameWithoutExtension($outputExe)) -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -eq $outputExe }
    if ($runningApp) {
        throw "無法覆寫 $outputExe：程式目前正在執行中，請先關閉它後再重新打包。"
    }

    Invoke-GoCommand -Arguments @('test', './...')
    New-VersionInfoJson -Metadata $metadata -Path $versionInfoJson
    Invoke-GoCommand -Arguments @(
        'run',
        "github.com/josephspurrier/goversioninfo/cmd/goversioninfo@$goversioninfoVersion",
        '-o',
        $resourceSyso
    )
    Invoke-GoCommand -Arguments @(
        'build',
        '-trimpath',
        '-ldflags=-H windowsgui',
        '-o',
        $temporaryExe,
        '.'
    )

    if (Test-Path -LiteralPath $outputExe) {
        Remove-Item -LiteralPath $outputExe -Force
    }
    Move-Item -LiteralPath $temporaryExe -Destination $outputExe
    Write-Host "Windows 執行檔已建立：$outputExe"
} finally {
    if (Test-Path -LiteralPath $versionInfoJson) {
        Remove-Item -LiteralPath $versionInfoJson -Force
    }
    if (Test-Path -LiteralPath $resourceSyso) {
        Remove-Item -LiteralPath $resourceSyso -Force
    }
    if (Test-Path -LiteralPath $temporaryExe) {
        Remove-Item -LiteralPath $temporaryExe -Force
    }
    Pop-Location
}
