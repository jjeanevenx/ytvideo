$ErrorActionPreference = 'Stop'
$toolsDirectory = Join-Path $PSScriptRoot 'tools'
$executable = Join-Path $toolsDirectory 'yt-dlp.exe'
$temporaryFile = Join-Path $toolsDirectory 'yt-dlp.exe.download'

New-Item -ItemType Directory -Path $toolsDirectory -Force | Out-Null
try {
    # Resolve uma release uma unica vez para manter binario e checksum na mesma versao.
    $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest'
    $binaryAsset = $release.assets | Where-Object name -eq 'yt-dlp.exe' | Select-Object -First 1
    $checksumAsset = $release.assets | Where-Object name -eq 'SHA2-256SUMS' | Select-Object -First 1
    if (!$binaryAsset -or !$checksumAsset) { throw 'Release sem os arquivos esperados.' }

    Write-Host "Baixando yt-dlp $($release.tag_name)..."
    Invoke-WebRequest -Uri $binaryAsset.browser_download_url -OutFile $temporaryFile -UseBasicParsing
    $checksumContent = (Invoke-WebRequest -Uri $checksumAsset.browser_download_url -UseBasicParsing).Content
    $checksums = if ($checksumContent -is [byte[]]) {
        [System.Text.Encoding]::UTF8.GetString($checksumContent)
    } else {
        [string]$checksumContent
    }
    $checksumLine = ($checksums -split "`n") | Where-Object { $_ -match '\s+\*?yt-dlp\.exe\s*$' } | Select-Object -First 1
    if (!$checksumLine) { throw 'Checksum do executavel nao encontrado.' }
    $expectedHash = ($checksumLine.Trim() -split '\s+')[0]
    $actualHash = (Get-FileHash -LiteralPath $temporaryFile -Algorithm SHA256).Hash
    if ($actualHash -ne $expectedHash) { throw 'A verificacao do arquivo baixado falhou.' }

    Move-Item -LiteralPath $temporaryFile -Destination $executable -Force
    Write-Host 'Instalacao concluida. Execute: dotnet run'
}
finally {
    if (Test-Path -LiteralPath $temporaryFile) { Remove-Item -LiteralPath $temporaryFile }
}
