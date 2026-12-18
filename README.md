# ytvideo

CLI open source em C# para baixar um vídeo do YouTube pelo link diretamente no PowerShell, de qualquer pasta. Usa o [yt-dlp](https://github.com/yt-dlp/yt-dlp), incluído no pacote instalado localmente.

```powershell
ytvideo "https://www.youtube.com/watch?v=ID_DO_VIDEO" -o "C:\Videos"
```

## Requisitos

- Windows x64 (plataforma suportada pelo instalador atual).
- [SDK do .NET 10 ou superior](https://dotnet.microsoft.com/download/dotnet/10.0).
- [Git](https://git-scm.com/downloads) para clonar o projeto.
- PowerShell e conexão com a internet.
- Node.js 22 ou superior, ou Deno, e FFmpeg são recomendados; veja as dependências abaixo.

## Instalar no seu usuário

No PowerShell, clone o repositório e execute o instalador:

```powershell
git clone https://github.com/jjeanevenx/ytvideo.git
cd ytvideo
.\instalar-cli.ps1
```

O instalador baixa o yt-dlp da release oficial, verifica o checksum, compila o projeto e registra o comando `ytvideo` como ferramenta global do .NET no seu usuário. O diretório `%USERPROFILE%\.dotnet\tools` é adicionado ao PATH caso necessário; se `DOTNET_CLI_HOME` estiver definido, usa esse diretório como base. Não exige administrador. Depois da instalação, a CLI funciona sem manter a pasta clonada.

O pacote é gerado e instalado localmente. Ele não está publicado no NuGet.org; use o instalador deste repositório.

Se o comando não aparecer em um terminal que já estava aberto, abra uma nova janela do PowerShell. Para atualizar uma janela existente:

```powershell
$env:PATH += ";$env:USERPROFILE\.dotnet\tools"
```

## Usar de qualquer pasta

```powershell
# Baixar um vídeo para a pasta Downloads do diretório atual.
ytvideo "https://www.youtube.com/watch?v=ID_DO_VIDEO"

# Escolher a pasta de destino.
ytvideo "https://youtu.be/ID_DO_VIDEO" -o "C:\Meus Videos"

# Digitar o link interativamente.
ytvideo

# Ajuda e versão.
ytvideo --help
ytvideo --version
```

Use aspas no link, especialmente quando ele contém `&`. Aceita links normais, Shorts, embed e live com o identificador de um vídeo. Playlists e canais são rejeitados; links de vídeos com parâmetros de playlist baixam apenas o vídeo indicado. `Ctrl+C` cancela o download; repetir o comando permite retomar arquivos parciais. Arquivos completos existentes não são sobrescritos.

Os códigos de saída são `0` para sucesso, `1` para falha no download ou nas dependências, `2` para argumentos inválidos e `130` para cancelamento.

## Dependências de download

- Internet para baixar os vídeos e instalar/atualizar o yt-dlp.
- Node.js 22 ou superior (detectado automaticamente), ou Deno no PATH, recomendado pelo yt-dlp para suporte completo ao YouTube.
- FFmpeg no PATH para unir áudio e vídeo na melhor qualidade disponível. Sem ele, o programa seleciona um formato com áudio e vídeo juntos, quando disponível.

O `yt-dlp.exe` é procurado junto à CLI instalada e depois no PATH. A CLI não depende da pasta de código-fonte depois da instalação. O formato final depende dos formatos disponíveis no YouTube. Vídeos privados, removidos ou com restrições podem não estar disponíveis.

## Problemas comuns

| Situação | O que fazer |
| --- | --- |
| `ytvideo` não foi encontrado | Abra uma nova janela do PowerShell ou atualize o PATH conforme indicado acima. |
| O comando `dotnet` não existe | Instale o SDK do .NET 10 e reabra o PowerShell. |
| O vídeo não está disponível | Confira o link, a conexão e os avisos exibidos pelo yt-dlp. Vídeos privados ou removidos podem não estar acessíveis. |
| Qualidade limitada ou erro ao unir faixas | Confirme que `ffmpeg` está disponível no PATH. |

## Desenvolver

```powershell
dotnet run -- --help
dotnet build -c Release
pwsh -File .\tests\Test-Cli.ps1

# Gerar e verificar o pacote local, com o yt-dlp instalado.
.\instalar.ps1
dotnet pack -c Release -o artifacts
pwsh -File .\tests\Test-Package.ps1
```

Os scripts de teste exigem PowerShell 7 e não baixam vídeos. A integração contínua verifica a compilação, os argumentos da CLI e a instalação isolada do pacote no Windows com .NET 10.

Para atualizar o yt-dlp incluído em uma nova distribuição, execute `instalar.ps1` e aumente a versão no projeto antes de reinstalar a CLI. Binários e pacotes gerados não são versionados neste repositório.

## Contribuir

Consulte [CONTRIBUTING.md](CONTRIBUTING.md) para preparar o ambiente, executar as verificações, relatar problemas e enviar pull requests. Sugestões e relatos podem ser abertos nas [issues](https://github.com/jjeanevenx/ytvideo/issues).

## Desinstalar

```powershell
dotnet tool uninstall --global VideoDownloader.Cli
```

## Licença

O código próprio desta CLI é distribuído sob a [licença MIT](LICENSE). O yt-dlp e as demais dependências mantêm suas próprias licenças; consulte [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Baixe apenas vídeos que você tem permissão para baixar.
