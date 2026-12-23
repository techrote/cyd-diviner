[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$VlcPath,
    [string]$OutputDirectory = (Join-Path ([IO.Path]::GetTempPath()) ('cyd-vlc-runtime-' + [guid]::NewGuid().ToString('N')))
)
$ErrorActionPreference = 'Stop'
$VlcPath = (Resolve-Path -LiteralPath $VlcPath).ProviderPath
$built = Join-Path $PSScriptRoot '..\..\.pio\vlc-plugin\libcydpcm_plugin.dll'
if (-not (Test-Path -LiteralPath $built -PathType Leaf)) { throw 'Build the plugin first.' }
$runtimePlugins = Join-Path (Split-Path $VlcPath) 'plugins'
if (Get-ChildItem -LiteralPath $runtimePlugins -Filter libcydpcm_plugin.dll -Recurse -ErrorAction SilentlyContinue) {
    throw 'Use a clean VLC runtime without an already installed CYD plugin, so the selected path is tested independently.'
}
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$OutputDirectory = (Resolve-Path -LiteralPath $OutputDirectory).ProviderPath
$fixture = Join-Path $OutputDirectory 'safe plugin fixture.xspf'
# PortName rejects this string before the plugin can call CreateFileA.
'<?xml version="1.0"?><playlist version="1" xmlns="http://xspf.org/ns/0/"><trackList><track><location>cydpcm://host-fixture-invalid</location></track></trackList></playlist>' | Set-Content -LiteralPath $fixture
$caller = Join-Path $OutputDirectory 'caller plugin path'
$invalid = Join-Path $OutputDirectory 'invalid plugin control'
New-Item -ItemType Directory -Path $caller,$invalid -Force | Out-Null
Copy-Item -LiteralPath $built -Destination $caller
[IO.File]::WriteAllBytes((Join-Path $invalid 'libcydpcm_plugin.dll'), [byte[]]@(0))
$rows = @()
foreach ($mode in @('default','explicit','invalid-control')) {
    $log = Join-Path $OutputDirectory "$mode.log"
    $before = $env:VLC_PLUGIN_PATH
    $arguments = @{ VlcPath=$VlcPath; InputFile=$fixture; LogFile=$log }
    if ($mode -eq 'explicit') { $arguments.PluginDirectory=$caller }
    if ($mode -eq 'invalid-control') { $arguments.PluginDirectory=$invalid }
    $process = & (Join-Path $PSScriptRoot 'open.ps1') @arguments
    if (-not $process.WaitForExit(25000)) { $process.Kill(); throw "VLC $mode timed out" }
    if ($env:VLC_PLUGIN_PATH -ne $before) { throw 'VLC_PLUGIN_PATH was not restored.' }
    $text = Get-Content -LiteralPath $log -Raw
    $executed = $text -match 'cydpcm error: Expected a Windows COM port'
    if ($executed -ne ($mode -ne 'invalid-control')) { throw "Unexpected plugin execution for $mode" }
    if ($process.ExitCode -ne 0) { throw "VLC $mode exit code was $($process.ExitCode)" }
    $rows += [PSCustomObject]@{ mode=$mode; exit_code=$process.ExitCode; plugin_executed=$executed; environment_restored=$true; log_sha256=(Get-FileHash -LiteralPath $log).Hash.ToLowerInvariant() }
}
$receipt = [ordered]@{
    scope='Real Windows process launch; invalid-location plugin callback; no serial-open call, hardware or audio playback'
    vlc_sha256=(Get-FileHash -LiteralPath $VlcPath).Hash.ToLowerInvariant()
    plugin_sha256=(Get-FileHash -LiteralPath $built).Hash.ToLowerInvariant()
    launcher_sha256=(Get-FileHash -LiteralPath (Join-Path $PSScriptRoot 'open.ps1')).Hash.ToLowerInvariant()
    fixture_sha256=(Get-FileHash -LiteralPath $fixture).Hash.ToLowerInvariant()
    checks=$rows
}
$receipt | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'receipt.json')
$receipt | ConvertTo-Json -Depth 5
