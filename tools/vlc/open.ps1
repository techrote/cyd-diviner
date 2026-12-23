[CmdletBinding()]
param(
    [ValidatePattern('^COM[1-9][0-9]{0,4}$')]
    [string]$Port = 'COM21',

    [ValidateRange(50, 2000)]
    [int]$CachingMs = 150,

    [string]$VlcPath = (Join-Path $env:ProgramFiles 'VideoLAN\VLC\vlc.exe'),

    [string]$PluginDirectory,

    # A local media file permits host qualification without a serial endpoint.
    [string]$InputFile,

    [string]$LogFile
)

$ErrorActionPreference = 'Stop'
if (-not $PSBoundParameters.ContainsKey('PluginDirectory')) {
    $PluginDirectory = Join-Path $PSScriptRoot '..\..\.pio\vlc-plugin'
}
if (-not (Test-Path -LiteralPath $VlcPath -PathType Leaf)) {
    throw 'VLC was not found. Pass the path to VLC 3.0.24 (Windows x64) with -VlcPath.'
}
if (-not (Test-Path -LiteralPath (Join-Path $PluginDirectory 'libcydpcm_plugin.dll') -PathType Leaf)) {
    throw 'The CYD PCM plugin is missing. Build it with tools/vlc/build.ps1 first.'
}

$VlcPath = (Resolve-Path -LiteralPath $VlcPath).ProviderPath
$media = "cydpcm://$Port"
if ($PSBoundParameters.ContainsKey('InputFile')) {
    if (-not (Test-Path -LiteralPath $InputFile -PathType Leaf)) {
        throw 'InputFile must name an existing local media file.'
    }
    $media = '"' + (Resolve-Path -LiteralPath $InputFile).ProviderPath + '"'
}
$vlcArguments = @('--ignore-config', '--no-one-instance', '--no-plugins-cache', "--live-caching=$CachingMs")
if ($LogFile) {
    $vlcArguments += @('--file-logging', '--log-verbose=2', ('--logfile="' + [IO.Path]::GetFullPath($LogFile) + '"'))
}
$windowStyle = 'Normal'
if ($InputFile) {
    $vlcArguments += @('--intf=dummy', '--aout=dummy', '--vout=dummy', '--play-and-exit')
    $windowStyle = 'Hidden'
}
$vlcArguments += $media
$originalPluginPath = $env:VLC_PLUGIN_PATH
try {
    $env:VLC_PLUGIN_PATH = (Resolve-Path -LiteralPath $PluginDirectory).ProviderPath
    Start-Process -FilePath $VlcPath -WindowStyle $windowStyle -ArgumentList $vlcArguments -PassThru
} finally {
    $env:VLC_PLUGIN_PATH = $originalPluginPath
}
