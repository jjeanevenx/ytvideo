# Dependências de terceiros

A licença MIT em [LICENSE](LICENSE) cobre o código e a documentação próprios da CLI ytvideo. Ela não altera as licenças dos programas executados pela CLI.

## yt-dlp

- Projeto e código-fonte: https://github.com/yt-dlp/yt-dlp
- Releases oficiais: https://github.com/yt-dlp/yt-dlp/releases
- Licenças: https://github.com/yt-dlp/yt-dlp#licensing
- Avisos de terceiros: https://github.com/yt-dlp/yt-dlp/blob/master/THIRD_PARTY_LICENSES.txt

O código-fonte do yt-dlp utiliza Unlicense. O executável Windows distribuído pelo projeto contém componentes adicionais e é licenciado sob GPLv3 ou posterior, conforme a documentação oficial.

Este repositório não versiona o executável do yt-dlp. O script `instalar.ps1` baixa uma release diretamente do projeto original e verifica o SHA-256 publicado nessa mesma release. O empacotamento local da ferramenta inclui esse executável. A redistribuição de um pacote com o executável deve atender às licenças e aos requisitos de disponibilização de código-fonte dos componentes incluídos; a licença MIT desta CLI não cobre o executável de terceiros.

## FFmpeg e runtimes

FFmpeg, Node.js, Deno e .NET não são distribuídos neste repositório. São dependências instaladas separadamente e mantêm suas próprias licenças:

- FFmpeg: https://ffmpeg.org/legal.html
- Node.js: https://github.com/nodejs/node/blob/main/LICENSE
- Deno: https://github.com/denoland/deno/blob/main/LICENSE.md
- .NET: https://github.com/dotnet/runtime/blob/main/LICENSE.TXT
