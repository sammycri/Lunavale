[CmdletBinding()]
param(
    [string] $Godot = "godot",
    [ValidateSet("desktop", "headless")]
    [string] $Mode = "desktop",
    [ValidateRange(320, 7680)]
    [int] $Width = 1920,
    [ValidateRange(180, 4320)]
    [int] $Height = 1080,
    [switch] $TransitionInput,
    [switch] $TerrainStages,
    [ValidateRange(0, 30)]
    [int] $SoakMinutes = 0
)

$ErrorActionPreference = "Stop"
$project = Split-Path -Parent $PSScriptRoot
$engine = (Get-Command $Godot -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
if ($engine.EndsWith("_console.exe", [StringComparison]::OrdinalIgnoreCase)) {
    $windowEngine = $engine.Substring(0, $engine.Length - "_console.exe".Length) + ".exe"
    if (Test-Path -LiteralPath $windowEngine -PathType Leaf) { $engine = $windowEngine }
}
$runDirectory = Join-Path ([IO.Path]::GetTempPath()) ("lunavale-e5-perf-" + [Guid]::NewGuid().ToString("N"))
$null = New-Item -ItemType Directory -Path $runDirectory
$output = Join-Path $runDirectory "baseline.json"
$log = Join-Path $runDirectory "godot.log"

# Desktop mode creates a private Windows desktop and never activates it. The
# game can create its regular hardware context there without stealing focus.
if (-not ("LunavalePerfProcess" -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Text;

public sealed class LunavalePerfProcess : IDisposable
{
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct StartupInfo
    {
        public int Size;
        public string Reserved, Desktop, Title;
        public int X, Y, XSize, YSize, XChars, YChars, FillAttribute, Flags;
        public short ShowWindow, Reserved2Size;
        public IntPtr Reserved2, StandardInput, StandardOutput, StandardError;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct ProcessInfo
    {
        public IntPtr Process, Thread;
        public int ProcessId, ThreadId;
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern IntPtr CreateDesktop(string name, IntPtr device, IntPtr mode, int flags, int access, IntPtr security);
    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool CloseDesktop(IntPtr desktop);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool CreateProcess(string exe, StringBuilder command, IntPtr processAttributes,
        IntPtr threadAttributes, bool inheritHandles, int creationFlags, IntPtr environment, string directory,
        ref StartupInfo startup, out ProcessInfo process);
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool CloseHandle(IntPtr handle);
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GetExitCodeProcess(IntPtr process, out int exitCode);

    private IntPtr desktop;
    private IntPtr processHandle;
    public int Id { get; private set; }
    public int ExitCode
    {
        get {
            int exitCode;
            if (!GetExitCodeProcess(processHandle, out exitCode))
                throw new Win32Exception(Marshal.GetLastWin32Error());
            return exitCode;
        }
    }

    public LunavalePerfProcess(string executable, string command, string directory, bool visibleOnPrivateDesktop)
    {
        var startup = new StartupInfo { Size = Marshal.SizeOf(typeof(StartupInfo)) };
        if (visibleOnPrivateDesktop) {
            startup.Desktop = "LunavalePerf-" + Guid.NewGuid().ToString("N");
            desktop = CreateDesktop(startup.Desktop, IntPtr.Zero, IntPtr.Zero, 0, 0x01ff, IntPtr.Zero);
            if (desktop == IntPtr.Zero) throw new Win32Exception(Marshal.GetLastWin32Error());
        }
        ProcessInfo process;
        const int CreateNoWindow = 0x08000000;
        bool launched = CreateProcess(executable, new StringBuilder(command), IntPtr.Zero, IntPtr.Zero, false,
            CreateNoWindow, IntPtr.Zero, directory, ref startup, out process);
        if (!launched) {
            int error = Marshal.GetLastWin32Error();
            Dispose();
            throw new Win32Exception(error);
        }
        Id = process.ProcessId;
        processHandle = process.Process;
        CloseHandle(process.Thread);
    }

    public void Dispose()
    {
        if (processHandle != IntPtr.Zero) {
            CloseHandle(processHandle);
            processHandle = IntPtr.Zero;
        }
        if (desktop == IntPtr.Zero) return;
        CloseDesktop(desktop);
        desktop = IntPtr.Zero;
    }
}
'@
}

$variables = @{
    APPDATA = $runDirectory
    LOCALAPPDATA = $runDirectory
    LUNAVALE_E5_PERF_PROFILE = $runDirectory
    LUNAVALE_E5_PERF_JSON = $output
    LUNAVALE_E5_INPUT_APPDATA = $runDirectory
    LUNAVALE_E5_PERF_TERRAIN = [string][int]$TerrainStages.IsPresent
    LUNAVALE_E5_PERF_SOAK_SECONDS = [string]($SoakMinutes * 60)
}
$previous = @{}
foreach ($name in $variables.Keys) {
    $previous[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
    [Environment]::SetEnvironmentVariable($name, $variables[$name], "Process")
}

$privateDesktop = $null
$process = $null
$memory = [Collections.Generic.List[object]]::new()
$timer = [Diagnostics.Stopwatch]::StartNew()
$timeoutSeconds = $SoakMinutes * 60 + 180
try {
    $options = "--resolution {0}x{1} --disable-vsync" -f $Width, $Height
    if ($Mode -eq "headless") { $options = "--headless" }
    $entryPoint = if ($TransitionInput) { "test_e5_transition_input.gd" } else { "benchmark_e5_preview.gd" }
    $command = '"{0}" {1} --path "{2}" --log-file "{3}" --script res://tests/{4} -- --e3-preview --e5-playtest=campanha-a' -f $engine, $options, $project, $log, $entryPoint
    Write-Output "Perfil temporário e log em $runDirectory"
    $privateDesktop = [LunavalePerfProcess]::new($engine, $command, $project, ($Mode -eq "desktop"))
    $process = [Diagnostics.Process]::GetProcessById($privateDesktop.Id)
    while (-not $process.HasExited) {
        $process.Refresh()
        try {
            $memory.Add([ordered]@{
                elapsed_ms = $timer.ElapsedMilliseconds
                working_set_mib = [math]::Round($process.WorkingSet64 / 1MB, 2)
                private_memory_mib = [math]::Round($process.PrivateMemorySize64 / 1MB, 2)
                process_cpu_ms = [math]::Round($process.TotalProcessorTime.TotalMilliseconds, 1)
            })
        } catch [InvalidOperationException] {
            if (-not $process.HasExited) { throw }
        }
        if ($timer.Elapsed.TotalSeconds -ge $timeoutSeconds) {
            throw "Medição excedeu $timeoutSeconds segundos. Consulte $log."
        }
        $null = $process.WaitForExit(250)
    }
    $exitCode = $privateDesktop.ExitCode
    if ($exitCode -ne 0 -or (-not $TransitionInput -and -not (Test-Path -LiteralPath $output -PathType Leaf))) {
        if (Test-Path -LiteralPath $log -PathType Leaf) { Get-Content -LiteralPath $log -Tail 18 | Write-Host }
        throw "A medição terminou sem dados válidos. Código $exitCode. Consulte $log."
    }
    $runner = [ordered]@{
        mode = $Mode
        isolated_windows_desktop = $Mode -eq "desktop"
        requested_window_pixels = @($Width, $Height)
        requested_soak_minutes = $SoakMinutes
        elapsed_ms = $timer.ElapsedMilliseconds
        sampled_peak_working_set_mib = ($memory | ForEach-Object { $_.working_set_mib } | Measure-Object -Maximum).Maximum
        sampled_peak_private_memory_mib = ($memory | ForEach-Object { $_.private_memory_mib } | Measure-Object -Maximum).Maximum
        samples = $memory
    }
    $runner | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $runDirectory "process.json") -Encoding UTF8
    if ($TransitionInput) {
        Select-String -LiteralPath $log -Pattern '^(E5 input|PASS:|FAIL:)' | ForEach-Object { $_.Line }
        Write-Output $log
    } else {
        Write-Output $output
    }
} finally {
    if ($null -ne $process) {
        if (-not $process.HasExited) { $process.Kill(); $null = $process.WaitForExit(5000) }
        $process.Dispose()
    }
    if ($null -ne $privateDesktop) { $privateDesktop.Dispose() }
    foreach ($name in $previous.Keys) {
        [Environment]::SetEnvironmentVariable($name, $previous[$name], "Process")
    }
}

