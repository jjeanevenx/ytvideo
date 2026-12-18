#requires -Version 7.0
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$version = ([xml](Get-Content -LiteralPath (Join-Path $projectRoot 'VideoDownloader.csproj') -Raw)).Project.PropertyGroup.Version
$packages = Join-Path $projectRoot 'artifacts'
$package = Join-Path $packages "VideoDownloader.Cli.$version.nupkg"
$testRoot = Join-Path $packages ('smoke-' + [Guid]::NewGuid().ToString('N'))
$toolDirectory = Join-Path $testRoot 'cli'

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($package)
try {
    if (!($archive.Entries | Where-Object FullName -eq 'tools/net10.0/any/tools/yt-dlp.exe')) {
        throw 'O pacote nao inclui o executavel yt-dlp.exe.'
    }
}
finally { $archive.Dispose() }

& dotnet tool install VideoDownloader.Cli --tool-path $toolDirectory --source $packages --version $version
if ($LASTEXITCODE -ne 0) { throw 'Falha na instalacao isolada do pacote.' }

# Executa a ferramenta a partir de outra pasta, sem depender do diretorio do projeto.
Push-Location $testRoot
try {
    & (Join-Path $PSScriptRoot 'Test-Cli.ps1') -CliPath (Join-Path $toolDirectory 'ytvideo.exe')
    $engine = Join-Path $toolDirectory ".store\videodownloader.cli\$version\videodownloader.cli\$version\tools\net10.0\any\tools\yt-dlp.exe"
    & $engine --version
    if ($LASTEXITCODE -ne 0) { throw 'O yt-dlp incluido nao conseguiu iniciar.' }
    Write-Host 'OK: pacote instalado e executado fora da pasta do projeto.'
}
finally { Pop-Location }
