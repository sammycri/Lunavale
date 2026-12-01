[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateRange(1, [int]::MaxValue)]
    [int]$GameProcessId,

    [ValidateSet('status', 'run', 'cancel')]
    [string]$Operation = 'status',

    [string]$SequencePath,
    [int]$SequenceId,
    [switch]$Wait
)

$ErrorActionPreference = 'Stop'
$pipeName = "lunavale-stardew-bench-$GameProcessId"
$utf8 = [System.Text.UTF8Encoding]::new($false)

function Invoke-InputRequest([hashtable]$Request) {
    $requestJson = $Request | ConvertTo-Json -Depth 8 -Compress
    if ($utf8.GetByteCount($requestJson) -gt 8192) { throw 'O comando excede 8 KiB.' }

    $pipeOptions = [System.IO.Pipes.PipeOptions]::Asynchronous -bor [System.IO.Pipes.PipeOptions]::CurrentUserOnly
    $pipe = [System.IO.Pipes.NamedPipeClientStream]::new('.', $pipeName, 'InOut', $pipeOptions)
    $reader = $null
    $writer = $null
    try {
        $pipe.Connect(2000)
        $writer = [System.IO.StreamWriter]::new($pipe, $utf8, 1024, $true)
        $reader = [System.IO.StreamReader]::new($pipe, $utf8, $false, 1024, $true)
        $writer.WriteLine($requestJson)
        $writer.Flush()
        $receive = $reader.ReadLineAsync()
        if (-not $receive.Wait(4500)) { throw 'A bancada não respondeu dentro do prazo.' }
        $responseJson = $receive.GetAwaiter().GetResult()
        if (-not $responseJson) { throw 'A bancada encerrou o canal sem responder.' }
        return $responseJson | ConvertFrom-Json
    } finally {
        if ($reader) { $reader.Dispose() }
        if ($writer) { $writer.Dispose() }
        $pipe.Dispose()
    }
}

$request = @{ operation = $Operation.ToLowerInvariant() }
if ($Operation -eq 'run') {
    if (-not $SequencePath) { throw 'Informe -SequencePath para executar uma sequência.' }
    $sequence = Get-Content -LiteralPath $SequencePath -Raw | ConvertFrom-Json
    $request.steps = $sequence.steps
    $request.expectedLocation = $sequence.expectedLocation
    $request.expectedMenu = $sequence.expectedMenu
    $request.expectedEvent = $sequence.expectedEvent -eq $true
} elseif ($Operation -eq 'cancel') {
    if ($SequenceId -lt 1) { throw 'Informe o ID da sequência com -SequenceId.' }
    $request.id = $SequenceId
}

$result = Invoke-InputRequest $request
if (-not $result.ok) { throw $result.error }

if ($Wait -and $Operation -eq 'run') {
    $runningId = $result.activeId
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    while ($result.last.id -ne $runningId) {
        if ($timer.Elapsed.TotalSeconds -ge 30) {
            throw "Sequência $runningId sem confirmação. Consulte status antes de enviar outra."
        }
        Start-Sleep -Milliseconds 120
        $result = Invoke-InputRequest @{ operation = 'status' }
        if ($result.activeId -ne $runningId -and $result.last.id -ne $runningId) {
            throw "A sequência $runningId foi substituída antes de o cliente ler o recibo."
        }
    }
}

$result | ConvertTo-Json -Depth 8
