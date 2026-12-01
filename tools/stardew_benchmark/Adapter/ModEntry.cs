using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using Microsoft.Xna.Framework;
using Microsoft.Xna.Framework.Graphics;
using Microsoft.Xna.Framework.Input;
using StardewModdingAPI;
using StardewModdingAPI.Events;
using StardewValley;

namespace LunavalePlaytestInput;

public sealed class ModEntry : Mod
{
    private enum ControlKind { Toggle, Duration, Direction, Key, Stop }

    private sealed record PanelButton(
        Rectangle Bounds, string Label, ControlKind Kind, int Duration = 0, SButton Key = SButton.None);

    private const int PanelWidth = 248;
    private const int PanelHeight = 137;
    private const int MaxPulseTicks = 150;
    private const double MaxPulseSeconds = 3.0;

    private static readonly PanelButton Toggle =
        new(new Rectangle(12, 12, PanelWidth, 25), "Bancada de teste", ControlKind.Toggle);

    private static readonly PanelButton[] Buttons =
    {
        new(new Rectangle(12, 40, 78, 24), "Curto", ControlKind.Duration, 8),
        new(new Rectangle(96, 40, 78, 24), "Medio", ControlKind.Duration, 36),
        new(new Rectangle(180, 40, 80, 24), "Longo", ControlKind.Duration, MaxPulseTicks),
        new(new Rectangle(12, 68, 44, 25), "W", ControlKind.Direction, Key: SButton.W),
        new(new Rectangle(60, 68, 44, 25), "A", ControlKind.Direction, Key: SButton.A),
        new(new Rectangle(108, 68, 44, 25), "S", ControlKind.Direction, Key: SButton.S),
        new(new Rectangle(156, 68, 44, 25), "D", ControlKind.Direction, Key: SButton.D),
        new(new Rectangle(204, 68, 56, 25), "Parar", ControlKind.Stop),
        new(new Rectangle(12, 97, 78, 23), "Usar C", ControlKind.Key, Key: SButton.C),
        new(new Rectangle(96, 97, 78, 23), "Agir X", ControlKind.Key, Key: SButton.X),
        new(new Rectangle(180, 97, 80, 23), "Bolsa E", ControlKind.Key, Key: SButton.E),
        new(new Rectangle(12, 124, 78, 23), "Diario F", ControlKind.Key, Key: SButton.F),
        new(new Rectangle(96, 124, 78, 23), "Mapa M", ControlKind.Key, Key: SButton.M),
        new(new Rectangle(180, 124, 80, 23), "Voltar", ControlKind.Key, Key: SButton.Escape),
    };

    private static readonly Dictionary<string, SButton> GameButtons =
        InputSequence.Buttons.ToDictionary(key => key, key => Enum.Parse<SButton>(key), StringComparer.OrdinalIgnoreCase);

    private readonly InputSequence sequence = new();
    private readonly HashSet<SButton> previousBatchButtons = new();
    private readonly HashSet<SButton> batchButtons = new();
    private int pulseTicks = 36;
    private bool collapsed = true;
    private SButton pending = SButton.None;
    private bool continuous;
    private int remaining;
    private long deadline;
    private Texture2D? pixel;
    private int drawWidth;
    private int drawHeight;

    public override void Entry(IModHelper helper)
    {
        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("LUNAVALE_STARDEW_PROFILE")))
        {
            Monitor.Log("Bancada desativada: perfil de teste ausente.", LogLevel.Warn);
            return;
        }

        ProfileIsolation.Activate(Monitor);
        string pipe = LocalCommandPipe.Name(Environment.ProcessId);
        LocalCommandPipe.Start(pipe, sequence,
            error => Monitor.Log($"Input commands unavailable: {error.Message}", LogLevel.Error));
        Monitor.Log($"Local input commands: {pipe}. F8 cancels the current sequence.", LogLevel.Info);

        helper.Events.Input.ButtonPressed += OnPressed;
        helper.Events.GameLoop.GameLaunched += (_, _) =>
        {
            GameRunner.instance.Deactivated += (_, _) =>
            {
                Cancel();
                sequence.Deactivate();
            };
        };
        helper.Events.GameLoop.UpdateTicking += OnTicking;
        helper.Events.GameLoop.UpdateTicked += (_, _) => sequence.Observe(ReadGameView());
        helper.Events.GameLoop.ReturnedToTitle += (_, _) => StopAll("returned_to_title");
        helper.Events.GameLoop.DayEnding += (_, _) => StopAll("day_ending");
        helper.Events.Display.Rendered += OnRendered;
        helper.Events.Display.MenuChanged += (_, _) =>
        {
            if (continuous) Cancel();
        };
        helper.Events.Player.Warped += (_, e) =>
        {
            if (e.IsLocalPlayer) Cancel();
        };
    }

    private static bool CanUsePanel => Context.IsWorldReady && !Context.IsMultiplayer
        && GameRunner.instance?.IsActive == true;

    private void OnPressed(object? sender, ButtonPressedEventArgs e)
    {
        if (e.Button == SButton.F8)
        {
            if (StopAll("manual_stop"))
                Helper.Input.Suppress(e.Button);
            return;
        }
        if (e.Button == SButton.Escape)
        {
            Cancel();
            return;
        }
        if (e.Button != SButton.MouseLeft || !CanUsePanel || drawWidth < 1 || drawHeight < 1)
            return;

        sequence.Stop("manual_override");
        Rectangle client = GameRunner.instance.Window.ClientBounds;
        if (client.Width < 1 || client.Height < 1)
            return;
        MouseState mouse = Mouse.GetState();
        var point = new Point(
            (int)Math.Floor(mouse.X * (double)drawWidth / client.Width),
            (int)Math.Floor(mouse.Y * (double)drawHeight / client.Height) - PanelOffsetY);

        if (Toggle.Bounds.Contains(point))
        {
            Helper.Input.Suppress(e.Button);
            Cancel();
            collapsed = !collapsed;
            return;
        }
        if (collapsed)
            return;

        foreach (PanelButton button in Buttons)
        {
            if (!button.Bounds.Contains(point))
                continue;

            Helper.Input.Suppress(e.Button);
            Cancel();
            switch (button.Kind)
            {
                case ControlKind.Duration:
                    pulseTicks = button.Duration;
                    break;
                case ControlKind.Direction when Game1.activeClickableMenu == null:
                    Queue(button.Key, pulseTicks, repeat: true);
                    break;
                case ControlKind.Key:
                    Queue(button.Key, 1, repeat: false);
                    break;
            }
            return;
        }
        // Clicking outside the panel keeps native mouse interaction.
        Cancel();
    }

    private void Queue(SButton key, int ticks, bool repeat)
    {
        pending = key;
        remaining = ticks;
        continuous = repeat;
        deadline = Stopwatch.GetTimestamp() + (long)(MaxPulseSeconds * Stopwatch.Frequency);
    }

    private void OnTicking(object? sender, UpdateTickingEventArgs e)
    {
        GameView current = ReadGameView();
        batchButtons.Clear();
        bool ownedUpdate = sequence.Dispatch(current, key => batchButtons.Add(GameButtons[key]));
        if (current.Focused)
            ApplyBatchButtons();
        if (ownedUpdate)
        {
            Cancel();
            return;
        }

        if (remaining == 0)
            return;
        if (!CanUsePanel || Stopwatch.GetTimestamp() >= deadline || (continuous && Game1.activeClickableMenu != null))
        {
            Cancel();
            return;
        }

        Helper.Input.Press(pending);
        if (--remaining == 0)
            Cancel();
    }

    private void ApplyBatchButtons()
    {
        // An override may still be visible after the next input poll. Release
        // ended steps explicitly, without releasing a button held by the player.
        foreach (SButton button in previousBatchButtons)
        {
            if (!batchButtons.Contains(button) && !IsPhysicallyDown(button))
                Helper.Input.Suppress(button);
        }
        foreach (SButton button in batchButtons)
            Helper.Input.Press(button);
        previousBatchButtons.Clear();
        previousBatchButtons.UnionWith(batchButtons);
    }

    private static bool IsPhysicallyDown(SButton button)
    {
        if (button.TryGetKeyboard(out Keys key))
            return Keyboard.GetState().IsKeyDown(key);
        return button.TryGetController(out Microsoft.Xna.Framework.Input.Buttons controller)
            && GamePad.GetState(PlayerIndex.One).IsButtonDown(controller);
    }

    private bool StopAll(string reason)
    {
        bool hadPulse = remaining > 0;
        Cancel();
        return sequence.Stop(reason) || hadPulse;
    }

    private static GameView ReadGameView()
    {
        bool ready = Context.IsWorldReady && !Context.IsMultiplayer;
        bool focused = GameRunner.instance?.IsActive == true;
        if (!ready)
            return new GameView(false, focused, false, null, null, null, null, null, null, null, null, null, null);

        Farmer player = Game1.player;
        return new GameView(true, focused, Game1.eventUp, Game1.currentLocation?.NameOrUniqueName,
            Game1.activeClickableMenu?.GetType().Name, Game1.dayOfMonth, Game1.timeOfDay,
            player.Position.X, player.Position.Y, player.FacingDirection,
            player.health, player.Stamina, player.CurrentItem?.DisplayName);
    }

    private void Cancel()
    {
        pending = SButton.None;
        remaining = 0;
        continuous = false;
    }

    private int PanelOffsetY => Math.Max(0, drawHeight - PanelHeight - 22);

    private void OnRendered(object? sender, RenderedEventArgs e)
    {
        if (!Context.IsWorldReady || Context.IsMultiplayer)
        {
            drawWidth = 0;
            drawHeight = 0;
            return;
        }
        GraphicsDevice graphics = e.SpriteBatch.GraphicsDevice;
        drawWidth = graphics.Viewport.Width;
        drawHeight = graphics.Viewport.Height;
        if (pixel == null || pixel.IsDisposed)
        {
            pixel = new Texture2D(graphics, 1, 1);
            pixel.SetData(new[] { Color.White });
        }

        var background = new Rectangle(10, 10 + PanelOffsetY, PanelWidth + 4, collapsed ? 29 : PanelHeight + 4);
        e.SpriteBatch.Draw(pixel, background, new Color(20, 31, 30, 242));
        DrawButton(e.SpriteBatch, Toggle, collapsed ? "Bancada de teste [+]" : "Bancada de teste [-]", false);
        if (collapsed)
            return;
        foreach (PanelButton button in Buttons)
        {
            bool active = button.Kind == ControlKind.Duration && button.Duration == pulseTicks
                || button.Kind == ControlKind.Direction && remaining > 0 && button.Key == pending;
            DrawButton(e.SpriteBatch, button, button.Label, active);
        }
    }

    private void DrawButton(SpriteBatch batch, PanelButton button, string label, bool active)
    {
        Color fill = button.Kind == ControlKind.Stop ? new Color(116, 56, 53)
            : active ? new Color(53, 115, 91) : new Color(48, 63, 62);
        Rectangle bounds = button.Bounds;
        bounds.Offset(0, PanelOffsetY);
        batch.Draw(pixel!, bounds, fill);
        const float scale = 0.82f;
        Vector2 size = Game1.smallFont.MeasureString(label) * scale;
        Vector2 position = new(bounds.X + (bounds.Width - size.X) / 2,
            bounds.Y + (bounds.Height - size.Y) / 2);
        batch.DrawString(Game1.smallFont, label, position, Color.White, 0f, Vector2.Zero, scale, SpriteEffects.None, 0f);
    }
}
