using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace LunavalePlaytestInput;

internal sealed record GameView(
    bool Ready, bool Focused, bool EventInProgress, string? Location, string? Menu, int? Day, int? Time,
    float? X, float? Y, int? Facing, int? Health, float? Energy, string? Item);

internal sealed record InputStep(string[] Keys, int Ticks);

internal sealed record BenchRequest(
    string Operation, InputStep[]? Steps = null, int? Id = null,
    string? ExpectedLocation = null, string? ExpectedMenu = null, bool ExpectedEvent = false);

internal sealed record StepMark(int Step, int TicksSent, GameView View);

internal sealed record RunReport(
    int Id, string Result, int TicksSent, GameView Start, GameView End, StepMark[] Steps);

internal sealed record BenchReply(
    bool Ok, GameView? View, int? ActiveId, RunReport? Last, string? Error = null);

internal sealed class InputSequence
{
    internal const int MaxTicks = 1200;
    private const int MaxSteps = 32;
    private const int MaxKeysPerStep = 4;
    private static readonly long MaxDuration = 25 * Stopwatch.Frequency;
    internal static readonly IReadOnlyList<string> Buttons = Array.AsReadOnly(new[]
    {
        "W", "A", "S", "D", "C", "X", "E", "F", "M", "Escape", "Tab", "Enter", "Space",
        "Up", "Down", "Left", "Right", "LeftShift", "RightShift",
        "D0", "D1", "D2", "D3", "D4", "D5", "D6", "D7", "D8", "D9",
        "ControllerA", "ControllerB", "ControllerX", "ControllerY", "ControllerStart",
        "DPadUp", "DPadDown", "DPadLeft", "DPadRight", "LeftShoulder", "RightShoulder"
    });
    private static readonly HashSet<string> allowedButtons = new(Buttons, StringComparer.OrdinalIgnoreCase);

    private readonly object gate = new();
    private readonly Func<long> timestamp;
    private GameView? view;
    private Run? active;
    private RunReport? last;
    private int nextId;

    internal InputSequence(Func<long>? timestamp = null)
    {
        this.timestamp = timestamp ?? Stopwatch.GetTimestamp;
    }

    private sealed class Run
    {
        internal Run(int id, InputStep[] steps, GameView start, long deadline)
        {
            Id = id;
            Steps = steps;
            Start = start;
            Deadline = deadline;
            Remaining = steps[0].Ticks;
        }

        internal int Id { get; }
        internal InputStep[] Steps { get; }
        internal GameView Start { get; }
        internal long Deadline { get; }
        internal int Index { get; set; }
        internal int Remaining { get; set; }
        internal int TicksSent { get; set; }
        internal List<StepMark> Marks { get; } = new();
    }

    internal BenchReply Handle(BenchRequest request)
    {
        lock (gate)
        {
            switch (request.Operation)
            {
                case "status":
                    return Reply();
                case "cancel":
                    if (request.Id is null || active?.Id != request.Id)
                        return Reply("No active sequence with that ID.");
                    Finish("cancelled");
                    return Reply();
                case "run":
                    return Start(request);
                default:
                    return Reply("Expected status, run or cancel.");
            }
        }
    }

    internal bool Dispatch(GameView current, Action<string> press)
    {
        lock (gate)
        {
            view = current;
            if (active is not { } run)
                return false;

            string? stop = StopReason(run, current);
            if (stop != null)
            {
                Finish(stop);
                return true;
            }

            if (run.Remaining > 0)
            {
                foreach (string key in run.Steps[run.Index].Keys)
                    press(key);
                run.Remaining--;
                run.TicksSent++;
            }
            return true;
        }
    }

    internal void Observe(GameView current)
    {
        lock (gate)
        {
            view = current;
            if (active is not { } run)
                return;

            bool stepEnded = run.Remaining == 0;
            if (stepEnded)
                run.Marks.Add(new StepMark(run.Index + 1, run.TicksSent, current));

            string? stop = StopReason(run, current);
            if (stop != null)
                Finish(stop);
            else if (stepEnded)
            {
                run.Index++;
                if (run.Index == run.Steps.Length)
                    Finish("completed");
                else
                    run.Remaining = run.Steps[run.Index].Ticks;
            }
        }
    }

    internal bool Stop(string reason)
    {
        lock (gate)
        {
            if (active == null)
                return false;
            Finish(reason);
            return true;
        }
    }

    internal void Deactivate()
    {
        lock (gate)
        {
            if (view != null)
                view = view with { Focused = false };
            if (active != null)
                Finish("focus_lost");
        }
    }

    private BenchReply Start(BenchRequest request)
    {
        if (active != null)
            return Reply("A sequence is already running.");
        if (view is not { Ready: true, Focused: true } current)
            return Reply("The isolated single-player game must be open and focused.");
        if (request.ExpectedEvent != current.EventInProgress)
            return Reply("The cutscene state changed since it was observed.");
        if (request.ExpectedLocation != null && request.ExpectedLocation != current.Location)
            return Reply("The location changed since it was observed.");
        if (request.ExpectedMenu != null && request.ExpectedMenu != (current.Menu ?? string.Empty))
            return Reply("The menu changed since it was observed.");
        if (request.Steps is not { Length: >= 1 and <= MaxSteps } steps)
            return Reply("Expected 1 to 32 input steps.");

        var copy = new InputStep[steps.Length];
        int totalTicks = 0;
        for (int i = 0; i < steps.Length; i++)
        {
            InputStep step = steps[i];
            if (step == null || step.Ticks is < 1 or > MaxTicks || (totalTicks += step.Ticks) > MaxTicks)
                return Reply("Expected positive durations with a total of at most 1200 updates.");
            if (step.Keys is not { Length: <= MaxKeysPerStep } keys
                || keys.Any(key => key == null || !allowedButtons.Contains(key))
                || keys.Distinct(StringComparer.OrdinalIgnoreCase).Count() != keys.Length)
                return Reply("Each step must contain up to four distinct allowed buttons or an empty list.");
            copy[i] = new InputStep((string[])keys.Clone(), step.Ticks);
        }

        active = new Run(++nextId, copy, current, timestamp() + MaxDuration);
        return Reply();
    }

    private string? StopReason(Run run, GameView current)
    {
        if (!current.Ready)
            return "world_unavailable";
        if (!current.Focused)
            return "focus_lost";
        if (run.Start.Location != current.Location)
            return "map_changed";
        if (run.Start.Menu != current.Menu)
            return "menu_changed";
        if (run.Start.Day != current.Day)
            return "day_changed";
        if (run.Start.EventInProgress != current.EventInProgress)
            return current.EventInProgress ? "event_started" : "event_ended";
        return timestamp() >= run.Deadline ? "timed_out" : null;
    }

    private void Finish(string result)
    {
        Run run = active!;
        last = new RunReport(run.Id, result, run.TicksSent, run.Start, view!, run.Marks.ToArray());
        active = null;
    }

    private BenchReply Reply(string? error = null) => new(error == null, view, active?.Id, last, error);
}
