using System.Diagnostics;
using System.Text;
using System.Text.RegularExpressions;

Console.OutputEncoding = Encoding.UTF8;
return await RunAsync(args);

static async Task<int> RunAsync(string[] args)
{
    if (args.Contains("--help") || args.Contains("-h"))
    {
        Console.WriteLine("""
            YouTube Video Downloader

            Uso: ytvideo [LINK] [-o PASTA]

            Sem LINK, o programa solicita o endereço no console.
            -o, --output PASTA  Pasta de destino (padrão: Downloads na pasta atual).
            -h, --help         Exibe esta ajuda.
            --version          Exibe a versão da CLI.

            Exemplo: ytvideo "https://www.youtube.com/watch?v=ID_DO_VIDEO" -o "C:\Videos"
            """);
        return 0;
    }
    if (args is ["--version"])
    {
        Console.WriteLine($"ytvideo {System.Reflection.Assembly.GetExecutingAssembly().GetName().Version?.ToString(3)}");
        return 0;
    }

    string? link = null;
    string destination = Path.Combine(Environment.CurrentDirectory, "Downloads");
    for (int i = 0; i < args.Length; i++)
    {
        if (args[i] is "-o" or "--output")
        {
            if (++i >= args.Length || string.IsNullOrWhiteSpace(args[i]))
                return Error("Informe uma pasta depois de -o ou --output.", 2);
            destination = args[i];
        }
        else if (!args[i].StartsWith('-') && link is null)
        {
            link = args[i];
        }
        else
        {
            return Error($"Argumento inválido: {args[i]}. Use --help para ver a ajuda.", 2);
        }
    }

    Console.WriteLine("=== YouTube Video Downloader ===");
    if (link is null)
    {
        Console.Write("Cole o link do vídeo: ");
        link = Console.ReadLine();
    }
    link = link?.Trim();
    if (string.IsNullOrEmpty(link))
        return Error("Nenhum link informado.", 2);

    if (!Uri.TryCreate(link, UriKind.Absolute, out var uri)
        || (uri.Scheme != "https" && uri.Scheme != "http")
        || !IsYouTubeHost(uri.IdnHost)
        || !string.IsNullOrEmpty(uri.UserInfo))
    {
        return Error("Link inválido. Use um endereço https://www.youtube.com/... ou https://youtu.be/...", 2);
    }
    if (!IsVideoUrl(uri))
        return Error("Informe o link de um vídeo específico. Playlists e canais não são aceitos.", 2);

    var executable = FindDownloader();
    if (executable is null)
        return Error("yt-dlp não encontrado. Reinstale a CLI executando instalar-cli.ps1 na pasta do projeto.", 1);

    try
    {
        destination = Path.GetFullPath(destination);
        Directory.CreateDirectory(destination);
        Console.WriteLine($"Pasta de destino: {destination}");
        var start = new ProcessStartInfo(executable)
        {
            UseShellExecute = false,
            // O progresso e os avisos do yt-dlp aparecem diretamente no console.
        };
        foreach (var argument in new[]
        {
            "--ignore-config", "--no-playlist", "--no-overwrites",
            "--windows-filenames", "--trim-filenames", "180",
            "--format", HasCommand("ffmpeg") ? "bv*+ba/b" : "b[vcodec!=none][acodec!=none]",
            "--paths", destination,
            "--output", "%(title)s [%(id)s].%(ext)s",
        })
            start.ArgumentList.Add(argument);

        if (!HasCommand("ffmpeg"))
            Console.WriteLine("FFmpeg não encontrado: a qualidade ficará limitada aos formatos com áudio e vídeo juntos.");

        if (HasCommand("node"))
        {
            start.ArgumentList.Add("--js-runtimes");
            start.ArgumentList.Add("node");
        }

        start.ArgumentList.Add("--");
        start.ArgumentList.Add(link);

        using var process = new Process { StartInfo = start };
        using var cancellation = new CancellationTokenSource();
        ConsoleCancelEventHandler onCancel = (_, e) =>
        {
            e.Cancel = true;
            cancellation.Cancel();
        };
        Console.CancelKeyPress += onCancel;
        try
        {
            cancellation.Token.ThrowIfCancellationRequested();
            process.Start();
            await process.WaitForExitAsync(cancellation.Token);
        }
        catch (OperationCanceledException)
        {
            try
            {
                if (!process.HasExited)
                    process.Kill(entireProcessTree: true);
                await process.WaitForExitAsync();
            }
            catch (InvalidOperationException) { }
            return Error("Download cancelado. Execute novamente para retomar os arquivos parciais.", 130);
        }
        finally
        {
            Console.CancelKeyPress -= onCancel;
        }

        if (process.ExitCode != 0)
            return Error("Não foi possível baixar o vídeo. Confira os avisos acima, o link e sua conexão.", 1);

        Console.WriteLine($"Concluído! Vídeo disponível em: {destination}");
        return 0;
    }
    catch (Exception exception) when (exception is IOException or UnauthorizedAccessException
        or ArgumentException or NotSupportedException or System.ComponentModel.Win32Exception)
    {
        return Error($"Não foi possível iniciar ou concluir o download: {exception.Message}", 1);
    }
}

static bool IsYouTubeHost(string host) =>
    host.Equals("youtube.com", StringComparison.OrdinalIgnoreCase)
    || host.EndsWith(".youtube.com", StringComparison.OrdinalIgnoreCase)
    || host.Equals("youtu.be", StringComparison.OrdinalIgnoreCase);

static bool IsVideoUrl(Uri uri)
{
    var segments = uri.AbsolutePath.Split('/', StringSplitOptions.RemoveEmptyEntries);
    string? videoId = null;
    if (uri.IdnHost.Equals("youtu.be", StringComparison.OrdinalIgnoreCase) && segments.Length == 1)
        videoId = segments[0];
    else if (segments is ["watch"])
        videoId = uri.Query.TrimStart('?').Split('&')
            .Where(value => value.StartsWith("v=", StringComparison.Ordinal))
            .Select(value => Uri.UnescapeDataString(value[2..])).FirstOrDefault();
    else if (segments.Length == 2 && segments[0] is "shorts" or "embed" or "live")
        videoId = segments[1];
    return videoId is not null && Regex.IsMatch(videoId, @"\A[A-Za-z0-9_-]{11}\z");
}

static string? FindDownloader()
{
    var name = OperatingSystem.IsWindows() ? "yt-dlp.exe" : "yt-dlp";
    var candidate = Path.Combine(AppContext.BaseDirectory, "tools", name);
    if (File.Exists(candidate))
        return candidate;
    return FindCommand(name);
}

static bool HasCommand(string command) => FindCommand(command) is not null;

static string? FindCommand(string command)
{
    var name = OperatingSystem.IsWindows() && !command.EndsWith(".exe", StringComparison.OrdinalIgnoreCase)
        ? command + ".exe" : command;
    foreach (var directory in (Environment.GetEnvironmentVariable("PATH") ?? "").Split(Path.PathSeparator))
    {
        if (string.IsNullOrWhiteSpace(directory)) continue;
        var candidate = Path.Combine(directory.Trim('"'), name);
        if (File.Exists(candidate)) return candidate;
    }
    return null;
}

static int Error(string message, int code)
{
    Console.Error.WriteLine($"Erro: {message}");
    return code;
}
