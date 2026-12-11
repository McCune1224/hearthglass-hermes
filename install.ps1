# hearthglass-hermes installer (Windows PowerShell, no admin, idempotent).
#
# Copies the 18 hearthglass skins and the desktop picker plugin into the
# Hermes home, resolving that home the way the desktop app does
# (electron/data-paths.mjs: normalizeHermesHomeRoot):
#   - $env:HERMES_HOME if set, with a trailing profiles\<name> stripped
#     back to the parent home (the app-level root, not the profile dir)
#   - otherwise %LOCALAPPDATA%\hermes (plus $env:HERMES_DATA_DIR_SUFFIX
#     when set), falling back to the legacy %USERPROFILE%\.hermes when
#     the default does not exist yet but the legacy directory does.
$ErrorActionPreference = 'Stop'

function Normalize-HermesHomeRoot {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return $Path }
    $resolved = [System.IO.Path]::GetFullPath($Path.Trim())
    $parent = Split-Path -Path $resolved -Parent
    $leaf = Split-Path -Path $parent -Leaf
    if ($leaf -ieq 'profiles') {
        return (Split-Path -Path $parent -Parent)
    }
    return $resolved
}

if (-not [string]::IsNullOrWhiteSpace($env:HERMES_HOME)) {
    $HermesRoot = Normalize-HermesHomeRoot $env:HERMES_HOME
} else {
    $localAppData = $env:LOCALAPPDATA
    if ([string]::IsNullOrWhiteSpace($localAppData)) {
        $localAppData = Join-Path $HOME 'AppData\Local'
    }
    $suffix = ''
    if (-not [string]::IsNullOrWhiteSpace($env:HERMES_DATA_DIR_SUFFIX)) {
        $suffix = $env:HERMES_DATA_DIR_SUFFIX
    }
    $HermesRoot = (Join-Path $localAppData 'hermes') + $suffix
    $legacy = Join-Path $HOME '.hermes'
    if (-not (Test-Path $HermesRoot) -and (Test-Path $legacy) -and [string]::IsNullOrEmpty($suffix)) {
        $HermesRoot = $legacy
    }
}

$scriptDir = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($scriptDir)) { $scriptDir = (Get-Location).Path }

$pluginSrc = Join-Path $scriptDir 'desktop-plugin\hearthglass-themes\plugin.js'
$skinsSrc = Join-Path $scriptDir 'skins'
if (-not (Test-Path $pluginSrc)) {
    throw "install.ps1: missing $pluginSrc (run this from a full clone of hearthglass-hermes)."
}
$skinFiles = @(Get-ChildItem -Path $skinsSrc -Filter '*.yaml' -File)
if ($skinFiles.Count -eq 0) {
    throw "install.ps1: no skins found in $skinsSrc (run this from a full clone of hearthglass-hermes)."
}
$skinCount = $skinFiles.Count

$pluginDestDir = Join-Path $HermesRoot 'desktop-plugins\hearthglass-themes'
New-Item -ItemType Directory -Force -Path $pluginDestDir | Out-Null
Copy-Item -Path $pluginSrc -Destination (Join-Path $pluginDestDir 'plugin.js') -Force
Write-Host "plugin: $(Join-Path $pluginDestDir 'plugin.js')"

$rootSkins = Join-Path $HermesRoot 'skins'
New-Item -ItemType Directory -Force -Path $rootSkins | Out-Null
Copy-Item -Path (Join-Path $skinsSrc '*.yaml') -Destination $rootSkins -Force
Write-Host "skins:  $rootSkins ($skinCount files)"

# Every existing profile gets the same skin files. Files are only added:
# a differently-named active skin in a profile is never touched or removed.
$profileCount = 0
$profilesDir = Join-Path $HermesRoot 'profiles'
if (Test-Path $profilesDir) {
    Get-ChildItem -Path $profilesDir -Directory | ForEach-Object {
        $profileSkins = Join-Path $_.FullName 'skins'
        New-Item -ItemType Directory -Force -Path $profileSkins | Out-Null
        Copy-Item -Path (Join-Path $skinsSrc '*.yaml') -Destination $profileSkins -Force
        Write-Host "skins:  $profileSkins ($skinCount files)"
        $script:profileCount++
    }
}

Write-Host ''
Write-Host "Installed into $HermesRoot"
Write-Host "  skins: $skinCount files (root + $profileCount existing profile(s))"
Write-Host '  plugin: desktop-plugins\hearthglass-themes\plugin.js'
Write-Host ''
Write-Host 'Next step: open Hermes Desktop and pick a hearthglass family in'
Write-Host 'Settings -> Appearance, or with Cmd-K. If a family does not appear,'
Write-Host 'run Cmd-K -> "Reload desktop plugins" (the app also hot-reloads'
Write-Host 'plugins within seconds).'
Write-Host ''
Write-Host 'For the CLI/TUI instead:'
Write-Host ''
Write-Host '  hermes config set display.skin hearthglass'
Write-Host ''
Write-Host '(other families: replace the last word, e.g. seaglass-light;'
Write-Host 'back to stock with: hermes config set display.skin default)'
