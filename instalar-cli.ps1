$ErrorActionPreference = 'Stop'
$project = Join-Path $PSScriptRoot 'VideoDownloader.csproj'
$packages = Join-Path $PSScriptRoot 'artifacts'
$downloader = Join-Path $PSScriptRoot 'tools\yt-dlp.exe'
$packageVersion = ([xml](Get-Content -LiteralPath $project -Raw)).Project.PropertyGroup.Version

if (!(Get-Command dotnet -ErrorAction SilentlyContinue)) {
    throw 'Instale o SDK do .NET 10 ou superior antes de continuar.'
}
if (!(Test-Path -LiteralPath $downloader)) {
    & (Join-Path $PSScriptRoot 'instalar.ps1')
}

& dotnet pack $project -c Release -o $packages --nologo --disable-build-servers
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel gerar o pacote da CLI.' }

# A fonte local evita publicar o pacote ou consultar feeds externos na instalacao.
& dotnet tool update --global VideoDownloader.Cli --source $packages --version $packageVersion
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel instalar a CLI no usuario atual.' }

$cliHome = if ($env:DOTNET_CLI_HOME) { $env:DOTNET_CLI_HOME } else { [Environment]::GetFolderPath('UserProfile') }
$cliDirectory = Join-Path $cliHome '.dotnet\tools'
$cliExecutable = Join-Path $cliDirectory 'ytvideo.exe'
if (!(Test-Path -LiteralPath $cliExecutable)) {
    throw "O executavel nao foi encontrado em $cliExecutable. Confira se DOTNET_CLI_HOME aponta para outra pasta."
}

# Adiciona apenas quando necessario, preservando as demais entradas do PATH.
$userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
$userEntries = @($userPath -split ';' | Where-Object { $_ })
if (!($userEntries | Where-Object { $_.TrimEnd('\') -ieq $cliDirectory.TrimEnd('\') })) {
    $newPath = (@($userEntries) + $cliDirectory) -join ';'
    [Environment]::SetEnvironmentVariable('PATH', $newPath, 'User')
}
if (!(($env:PATH -split ';') | Where-Object { $_.TrimEnd('\') -ieq $cliDirectory.TrimEnd('\') })) {
    $env:PATH = "$env:PATH;$cliDirectory"
}

& $cliExecutable --version
if ($LASTEXITCODE -ne 0) { throw 'A CLI foi instalada, mas nao conseguiu iniciar.' }
Write-Host 'Pronto! Use: ytvideo "LINK"'
Write-Host 'Em terminais que ja estavam abertos, abra uma nova janela se o comando nao for encontrado.'
