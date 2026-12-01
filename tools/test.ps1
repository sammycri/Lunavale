[CmdletBinding()]
param(
    [string]$GodotPath = $env:GODOT_BIN,
    [string]$EvidenceRoot,
    [switch]$PreflightOnly
)
$ErrorActionPreference = 'Stop'
$successor = Join-Path $PSScriptRoot 'test-wayfinding-release84.ps1'
$arguments = @{}
if ($GodotPath) { $arguments.GodotPath = $GodotPath }
if ($EvidenceRoot) { $arguments.EvidenceRoot = $EvidenceRoot }
if ($PreflightOnly) { $arguments.PreflightOnly = $true }
$global:LASTEXITCODE = 0
& $successor @arguments
exit $global:LASTEXITCODE
