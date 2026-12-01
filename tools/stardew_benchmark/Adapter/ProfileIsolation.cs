using System;
using System.IO;
using System.Reflection;
using HarmonyLib;
using StardewModdingAPI;
using StardewValley;

namespace LunavalePlaytestInput;

internal static class ProfileIsolation
{
    private static string profileDirectory = string.Empty;

    internal static void Activate(IMonitor monitor)
    {
        string? configured = Environment.GetEnvironmentVariable("LUNAVALE_STARDEW_PROFILE");
        string gameCopyRoot = Path.GetFullPath(Constants.GamePath);
        string? trialRoot = Path.GetDirectoryName(gameCopyRoot);
        if (string.IsNullOrWhiteSpace(configured) || trialRoot is null)
            throw new InvalidOperationException("Launch the benchmark with its isolated profile.");

        profileDirectory = Path.GetFullPath(configured);
        string expectedDirectory = Path.Combine(trialRoot, "Profile");
        if (!string.Equals(profileDirectory, expectedDirectory, StringComparison.OrdinalIgnoreCase)
            || !File.Exists(Path.Combine(profileDirectory, ".lunavale-stardew-benchmark")))
            throw new InvalidOperationException("The benchmark profile could not be verified.");

        Type program = typeof(Game1).Assembly.GetType("StardewValley.Program", throwOnError: true)!;
        MethodInfo saves = Require(program, "GetSavesFolder", Type.EmptyTypes);
        MethodInfo appData = Require(program, "GetAppDataFolder", new[] { typeof(string), typeof(bool) });
        MethodInfo localData = Require(program, "GetLocalAppDataFolder", new[] { typeof(string), typeof(bool) });
        var harmony = new Harmony("Lunavale.PlaytestInput.Profile");
        harmony.Patch(saves, prefix: new HarmonyMethod(typeof(ProfileIsolation), nameof(UseSaveFolder)));
        harmony.Patch(appData, prefix: new HarmonyMethod(typeof(ProfileIsolation), nameof(UseProfileFolder)));
        harmony.Patch(localData, prefix: new HarmonyMethod(typeof(ProfileIsolation), nameof(UseLocalFolder)));

        string expectedSaves = Path.Combine(profileDirectory, "Saves");
        if (!string.Equals(saves.Invoke(null, null) as string, expectedSaves, StringComparison.OrdinalIgnoreCase)
            || !string.Equals(appData.Invoke(null, new object[] { "Saves", true }) as string, expectedSaves, StringComparison.OrdinalIgnoreCase))
            throw new InvalidOperationException("Save path verification failed. Do not load a game.");

        monitor.Log("Benchmark profile verified. Only the isolated save folder is active.", LogLevel.Info);
    }

    private static MethodInfo Require(Type owner, string name, Type[] parameters)
    {
        return AccessTools.Method(owner, name, parameters)
            ?? throw new MissingMethodException(owner.FullName, name);
    }

    private static bool UseSaveFolder(ref string __result)
    {
        __result = MakeFolder(profileDirectory, "Saves", true);
        return false;
    }

    private static bool UseProfileFolder(string? __0, bool __1, ref string __result)
    {
        __result = MakeFolder(profileDirectory, __0, __1);
        return false;
    }

    private static bool UseLocalFolder(string? __0, bool __1, ref string __result)
    {
        __result = MakeFolder(Path.Combine(profileDirectory, "Local"), __0, __1);
        return false;
    }

    private static string MakeFolder(string root, string? child, bool create)
    {
        string target = string.IsNullOrEmpty(child) ? root : Path.GetFullPath(Path.Combine(root, child));
        if (target != root && !target.StartsWith(root + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
            throw new InvalidOperationException("Unexpected benchmark data path.");
        if (create)
            Directory.CreateDirectory(target);
        return target;
    }
}
