#requires -Version 7.0
param(
    [string]$CliPath = (Join-Path $PSScriptRoot '..\bin\Release\net10.0\VideoDownloader.dll')
)

$ErrorActionPreference = 'Stop'
$CliPath = (Resolve-Path -LiteralPath $CliPath).Path

function Invoke-TestCli {
    param([string[]]$Arguments = @())
    $start = [System.Diagnostics.ProcessStartInfo]::new()
    $start.FileName = if ([IO.Path]::GetExtension($CliPath) -eq '.dll') { 'dotnet' } else { $CliPath }
    if ([IO.Path]::GetExtension($CliPath) -eq '.dll') { $start.ArgumentList.Add($CliPath) }
    foreach ($argument in $Arguments) { $start.ArgumentList.Add($argument) }
    $start.UseShellExecute = $false
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.RedirectStandardInput = $true
    $process = [System.Diagnostics.Process]::new()
    $process.StartInfo = $start
    try {
        [void]$process.Start()
        $process.StandardInput.Close()
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        if (!$process.WaitForExit(15000)) {
            $process.Kill($true)
            throw 'A CLI excedeu o tempo limite de 15 segundos.'
        }
        return @{ Code = $process.ExitCode; Output = $stdout.GetAwaiter().GetResult() + $stderr.GetAwaiter().GetResult() }
    }
    finally { $process.Dispose() }
}

$cases = @(
    @{ Name = 'ajuda'; Arguments = @('--help'); Code = 0; Text = 'Uso: ytvideo' }
    @{ Name = 'ajuda curta'; Arguments = @('-h'); Code = 0; Text = 'Uso: ytvideo' }
    @{ Name = 'ajuda com link'; Arguments = @('https://youtu.be/BaW_jenozKc', '--help'); Code = 0; Text = 'Uso: ytvideo' }
    @{ Name = 'versao'; Arguments = @('--version'); Code = 0; Text = 'ytvideo ' }
    @{ Name = 'entrada vazia'; Arguments = @(); Code = 2; Text = 'Nenhum link' }
    @{ Name = 'opcao desconhecida'; Arguments = @('--invalido'); Code = 2; Text = 'Argumento' }
    @{ Name = 'destino ausente'; Arguments = @('-o'); Code = 2; Text = 'Informe uma pasta' }
    @{ Name = 'destino vazio'; Arguments = @('-o', ''); Code = 2; Text = 'Informe uma pasta' }
    @{ Name = 'dois links'; Arguments = @('https://youtu.be/BaW_jenozKc', 'https://youtu.be/BaW_jenozKc'); Code = 2; Text = 'Argumento' }
    @{ Name = 'dominio externo'; Arguments = @('https://example.com/watch?v=BaW_jenozKc'); Code = 2; Text = 'Link inv' }
    @{ Name = 'dominio semelhante'; Arguments = @('https://youtube.com.example.org/watch?v=BaW_jenozKc'); Code = 2; Text = 'Link inv' }
    @{ Name = 'protocolo local'; Arguments = @('file:///C:/video.mp4'); Code = 2; Text = 'Link inv' }
    @{ Name = 'credenciais na URL'; Arguments = @('https://user@youtube.com/watch?v=BaW_jenozKc'); Code = 2; Text = 'Link inv' }
    @{ Name = 'playlist'; Arguments = @('https://www.youtube.com/playlist?list=PL123'); Code = 2; Text = 'Playlists' }
    @{ Name = 'canal'; Arguments = @('https://www.youtube.com/@canal'); Code = 2; Text = 'Playlists' }
    @{ Name = 'video sem identificador'; Arguments = @('https://www.youtube.com/watch'); Code = 2; Text = 'Playlists' }
    @{ Name = 'identificador invalido'; Arguments = @('https://youtu.be/curto'); Code = 2; Text = 'Playlists' }
)

foreach ($case in $cases) {
    $result = Invoke-TestCli -Arguments $case.Arguments
    if ($result.Code -ne $case.Code -or !$result.Output.Contains($case.Text)) {
        throw "Falha: $($case.Name). Codigo: $($result.Code). Saida: $($result.Output)"
    }
    Write-Host "OK: $($case.Name)"
}
Write-Host "$($cases.Count) verificacoes passaram."
