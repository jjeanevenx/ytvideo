# Como contribuir

Contribuições de código, documentação, testes e relatos de problemas são bem-vindas. A comunicação pode ser em português ou inglês. Trate outras pessoas com respeito e mantenha as discussões focadas no projeto.

## Relatar problemas e propor melhorias

1. Pesquise as [issues existentes](https://github.com/jjeanevenx/ytvideo/issues).
2. Abra uma issue com o comportamento esperado, o resultado observado e os passos para reproduzir.
3. Inclua a versão do Windows, do PowerShell (`$PSVersionTable.PSVersion`), do .NET (`dotnet --info`) e da CLI (`ytvideo --version`).
4. Remova tokens, cookies, dados pessoais e caminhos privados dos logs antes de compartilhá-los.

Para mudanças grandes, descreva a proposta em uma issue antes de implementar. Falhas que acontecem diretamente no yt-dlp podem exigir uma atualização ou um relato ao projeto original.

## Preparar o ambiente

Use Windows x64, Git, PowerShell 7 e SDK do .NET 10. A execução dos testes da CLI não baixa vídeos nem precisa instalar a ferramenta globalmente.

Faça um fork e clone o seu fork:

```powershell
git clone https://github.com/SEU_USUARIO/ytvideo.git
cd ytvideo
git switch -c minha-contribuicao
dotnet build -c Release
pwsh -File .\tests\Test-Cli.ps1
```

Para testar downloads manualmente, instale também as dependências descritas no [README](README.md) e baixe o yt-dlp:

```powershell
.\instalar.ps1
dotnet run -- "LINK_DE_UM_VIDEO_QUE_VOCE_PODE_BAIXAR"
```

## Verificações antes de enviar

```powershell
dotnet build -c Release
pwsh -File .\tests\Test-Cli.ps1

# Verificar também a instalação isolada do pacote, sem alterar o PATH.
.\instalar.ps1
dotnet pack -c Release -o artifacts
pwsh -File .\tests\Test-Package.ps1
```

Os testes cobrem ajuda, versão, entrada vazia e rejeição de argumentos, domínios e links inválidos. O teste do pacote confirma a presença do yt-dlp e executa a CLI instalada fora da pasta do projeto. Nenhum desses testes faz download de vídeo; mudanças no download, cancelamento ou retomada também precisam de verificação manual apropriada.

## Enviar um pull request

1. Mantenha a alteração focada em um problema ou melhoria.
2. Siga o estilo do código existente e preserve os códigos de saída da CLI.
3. Adicione testes quando houver mudança de comportamento e atualize a documentação dos comandos afetados.
4. Não envie binários, vídeos, credenciais ou diretórios gerados (`bin`, `obj`, `tools`, `artifacts`).
5. Faça commit, envie sua branch e abra um pull request para `main`.
6. Descreva o problema resolvido, a mudança e as verificações executadas.

As contribuições próprias passam a fazer parte do projeto sob a [licença MIT](LICENSE). Dependências de terceiros mantêm suas licenças; consulte [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
