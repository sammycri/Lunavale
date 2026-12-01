using System;
using System.IO;
using System.IO.Pipes;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;

namespace LunavalePlaytestInput;

internal static class LocalCommandPipe
{
    private const int MaxMessageBytes = 8192;
    private static readonly byte[] lineEnd = { 10 };
    private static readonly JsonSerializerOptions json = new(JsonSerializerDefaults.Web)
    {
        MaxDepth = 8
    };

    internal static string Name(int processId) => $"lunavale-stardew-bench-{processId}";

    internal static void Start(
        string name, InputSequence sequence, Action<Exception> reportFailure,
        CancellationToken shutdown = default)
    {
        _ = Task.Run(async () =>
        {
            try
            {
                while (!shutdown.IsCancellationRequested)
                {
                    using var pipe = new NamedPipeServerStream(name, PipeDirection.InOut, 1,
                        PipeTransmissionMode.Byte, PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly);
                    await pipe.WaitForConnectionAsync(shutdown).ConfigureAwait(false);
                    using var exchange = CancellationTokenSource.CreateLinkedTokenSource(shutdown);
                    exchange.CancelAfter(TimeSpan.FromSeconds(3));
                    try
                    {
                        await Serve(pipe, sequence, exchange.Token).ConfigureAwait(false);
                    }
                    catch (IOException)
                    {
                        // The local client disconnected.
                    }
                    catch (OperationCanceledException) when (exchange.IsCancellationRequested)
                    {
                        // A partial request reached its deadline.
                    }
                }
            }
            catch (OperationCanceledException) when (shutdown.IsCancellationRequested)
            {
            }
            catch (Exception error)
            {
                reportFailure(error);
            }
        });
    }

    private static async Task Serve(Stream stream, InputSequence sequence, CancellationToken token)
    {
        BenchReply reply;
        try
        {
            BenchRequest request = await ReadRequest(stream, token).ConfigureAwait(false);
            reply = sequence.Handle(request);
        }
        catch (JsonException error)
        {
            reply = new BenchReply(false, null, null, null, error.Message);
        }

        await stream.WriteAsync(JsonSerializer.SerializeToUtf8Bytes(reply, json), token).ConfigureAwait(false);
        await stream.WriteAsync(lineEnd, token).ConfigureAwait(false);
        await stream.FlushAsync(token).ConfigureAwait(false);
    }

    private static async Task<BenchRequest> ReadRequest(Stream stream, CancellationToken token)
    {
        byte[] buffer = new byte[MaxMessageBytes + 1];
        int length = 0;
        while (length < buffer.Length)
        {
            int count = await stream.ReadAsync(buffer.AsMemory(length), token).ConfigureAwait(false);
            if (count == 0)
                throw new JsonException("Expected one newline-terminated JSON request.");
            int end = Array.IndexOf(buffer, (byte)10, length, count);
            if (end >= 0)
                return JsonSerializer.Deserialize<BenchRequest>(buffer.AsSpan(0, end), json)
                    ?? throw new JsonException("Expected a JSON object.");
            length += count;
        }
        throw new JsonException("The request exceeds 8192 bytes.");
    }
}
