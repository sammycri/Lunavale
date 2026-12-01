using System.Diagnostics;
using System.IO.Pipes;
using System.Text;
using System.Text.Json;
using LunavalePlaytestInput;

var farm = new GameView(true, true, false, "Farm", null, 1, 800, 0, 0, 2, 100, 270, "Sword");
var status = new BenchRequest("status");
var move = new InputStep(new[] { "D" }, 60);

if (args.SequenceEqual(new[] { "--simulate" }))
{
    using var life = new CancellationTokenSource(TimeSpan.FromSeconds(25));
    var sandbox = new InputSequence();
    sandbox.Observe(farm);
    LocalCommandPipe.Start(LocalCommandPipe.Name(Environment.ProcessId), sandbox,
        error => Console.Error.WriteLine(error.Message), life.Token);
    Console.WriteLine(Environment.ProcessId);
    while (!life.IsCancellationRequested)
    {
        sandbox.Dispatch(farm, _ => { });
        sandbox.Observe(farm);
        await Task.Delay(16);
    }
    return;
}

long now = 0;
var sequence = new InputSequence(() => now);
var moveRequest = new BenchRequest("run", new[] { move }, ExpectedLocation: "Farm", ExpectedMenu: "");
Check(!sequence.Handle(moveRequest).Ok, "commands require a current game sample");
sequence.Observe(farm);
Check(!sequence.Handle(moveRequest with { ExpectedLocation = "Town" }).Ok, "stale map rejected");
Check(!sequence.Handle(moveRequest with { ExpectedMenu = "GameMenu" }).Ok, "stale menu rejected");
Check(!sequence.Handle(moveRequest with { ExpectedEvent = true }).Ok, "stale event state rejected");
Check(!sequence.Handle(moveRequest with { Steps = new[] { new InputStep(new[] { "F8" }, 1) } }).Ok,
    "stop key cannot be submitted");
Check(!sequence.Handle(moveRequest with { Steps = new[] { new InputStep(new[] { "W", "w" }, 1) } }).Ok,
    "duplicate buttons rejected");
Check(!sequence.Handle(moveRequest with { Steps = new[] { new InputStep(Array.Empty<string>(), int.MaxValue) } }).Ok,
    "overlong step rejected");
Check(!sequence.Handle(moveRequest with
{
    Steps = new[] { new InputStep(new[] { "A" }, InputSequence.MaxTicks), move }
}).Ok, "cumulative duration bounded");

var steps = new[]
{
    new InputStep(new[] { "W", "D" }, 420),
    new InputStep(new[] { "C" }, 1),
    new InputStep(Array.Empty<string>(), 24),
    new InputStep(new[] { "C" }, 1),
    new InputStep(new[] { "S" }, 34)
};
BenchReply accepted = sequence.Handle(moveRequest with { Steps = steps });
Check(accepted.Ok && accepted.ActiveId.HasValue, "accepted the route and two strikes");
Check(!sequence.Handle(moveRequest).Ok, "parallel sequence rejected");
Check(!sequence.Handle(new BenchRequest("cancel", Id: accepted.ActiveId + 1)).Ok, "wrong cancel ID rejected");

var sent = new List<string>[480];
for (int i = 0; i < sent.Length; i++)
{
    sent[i] = new List<string>();
    Check(sequence.Dispatch(farm, sent[i].Add), "dispatch claimed an active step");
    sequence.Observe(farm with { X = i + 1 });
}
RunReport finished = sequence.Handle(status).Last!;
Check(finished.Result == "completed" && finished.TicksSent == 480 && finished.End.X == 480,
    "completion after the final update");
Check(finished.Steps.Select(mark => mark.TicksSent).SequenceEqual(new[] { 420, 421, 445, 446, 480 }),
    "step marks capture post-update progress");
Check(sent.Take(420).All(frame => frame.SequenceEqual(new[] { "W", "D" })), "held a chord continuously");
Check(sent[420].SequenceEqual(new[] { "C" }) && sent[445].SequenceEqual(new[] { "C" })
    && sent.Skip(421).Take(24).All(frame => frame.Count == 0), "strikes separated by neutral updates");

foreach ((GameView end, string reason) in new[]
{
    (farm with { Location = "Town" }, "map_changed"),
    (farm with { Menu = "DialogueBox" }, "menu_changed"),
    (farm with { Day = 2 }, "day_changed"),
    (farm with { EventInProgress = true }, "event_started"),
    (farm with { Ready = false }, "world_unavailable")
})
{
    sequence.Observe(farm);
    Check(sequence.Handle(moveRequest).Ok, "started transition test");
    sequence.Dispatch(farm, _ => { });
    sequence.Observe(end);
    RunReport stopped = sequence.Handle(status).Last!;
    Check(stopped.Result == reason && stopped.TicksSent == 1 && stopped.End == end, reason);
    Check(!sequence.Dispatch(end, _ => throw new Exception("unexpected input")), "no input after transition");
}

sequence.Observe(farm);
Check(sequence.Handle(moveRequest).Ok, "started deactivation test");
sequence.Deactivate();
Check(sequence.Handle(status).Last?.Result == "focus_lost" && !sequence.Handle(moveRequest).Ok,
    "deactivation discards pending input and invalidates the sample");
sequence.Observe(farm);
Check(sequence.Handle(moveRequest).Ok, "started deadline test");
now += Stopwatch.Frequency * 26;
sequence.Dispatch(farm, _ => throw new Exception("expired request sent a button"));
Check(sequence.Handle(status).Last?.Result == "timed_out", "wall clock deadline");

using var shutdown = new CancellationTokenSource(TimeSpan.FromSeconds(12));
string name = LocalCommandPipe.Name(Environment.ProcessId);
var failed = new TaskCompletionSource<Exception>();
LocalCommandPipe.Start(name, sequence, error => failed.TrySetResult(error), shutdown.Token);
Check((await Exchange("{]")).GetProperty("ok").GetBoolean() == false, "malformed JSON rejected");
JsonElement oversized = await Exchange(new string(' ', 8193), terminate: false);
Check(!oversized.GetProperty("ok").GetBoolean()
    && oversized.GetProperty("error").GetString() == "The request exceeds 8192 bytes.", "oversized message rejected");

JsonElement run = await Exchange("{\"operation\":\"run\",\"steps\":[{\"keys\":[\"W\"],\"ticks\":30}]}");
Check(run.GetProperty("ok").GetBoolean(), "local pipe accepted sequence");
int id = run.GetProperty("activeId").GetInt32();
sequence.Dispatch(farm, _ => { });
JsonElement cancelled = await Exchange($"{{\"operation\":\"cancel\",\"id\":{id}}}");
Check(cancelled.GetProperty("last").GetProperty("result").GetString() == "cancelled", "local cancellation acknowledged");
Check(cancelled.GetProperty("last").GetProperty("ticksSent").GetInt32() == 1, "receipt includes sent updates");
Check(!failed.Task.IsCompleted, "local pipe stayed available");
shutdown.Cancel();

Console.WriteLine("PASS: route, held chord, two strikes, tick trace, transition guards, focus, deadline and local pipe.");

static void Check(bool condition, string label)
{
    if (!condition) throw new InvalidOperationException(label);
}

async Task<JsonElement> Exchange(string wire, bool terminate = true)
{
    using var pipe = new NamedPipeClientStream(".", name, PipeDirection.InOut,
        PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly);
    await pipe.ConnectAsync(shutdown.Token);
    await pipe.WriteAsync(Encoding.UTF8.GetBytes(terminate ? wire + "\n" : wire), shutdown.Token);
    using var reader = new StreamReader(pipe, Encoding.UTF8, false, 1024, true);
    string? response = await reader.ReadLineAsync().WaitAsync(shutdown.Token);
    using JsonDocument json = JsonDocument.Parse(response ?? throw new IOException("missing response"));
    return json.RootElement.Clone();
}
