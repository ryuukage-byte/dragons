# Installs the "dragons" chill pack into a Minecraft 1.21.1 NeoForge game folder.
# Usage:  powershell -ExecutionPolicy Bypass -File install.ps1 -GameDir "C:\path\to\game\folder"
# Nothing is deleted: files that would be replaced or removed are moved into a backup folder.
param(
    [Parameter(Mandatory = $true)][string]$GameDir
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem

$repo = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
if (-not (Test-Path -LiteralPath $GameDir)) { New-Item -ItemType Directory -Force -Path $GameDir | Out-Null }
$GameDir = (Resolve-Path -LiteralPath $GameDir).Path
$backup = Join-Path $GameDir ('backup_before_dragons_' + (Get-Date -Format 'yyyyMMdd_HHmmss'))

$manifest = [IO.File]::ReadAllText((Join-Path $repo 'manifest.json'), $utf8) | ConvertFrom-Json

function Move-ToBackup([string]$path) {
    $relative = $path.Substring($GameDir.Length).TrimStart('\')
    $target = Join-Path $backup $relative
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    Move-Item -LiteralPath $path -Destination $target -Force
}

function Get-ZipText([string]$jar, [string]$entryName) {
    $zip = [IO.Compression.ZipFile]::OpenRead($jar)
    try {
        $reader = New-Object IO.StreamReader($zip.GetEntry($entryName).Open())
        try { return $reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $zip.Dispose() }
}

# Some jars need a one line metadata fix before NeoForge accepts them.
function Repair-Jar([string]$jar, $patch) {
    $text = (Get-ZipText $jar $patch.entry).Replace($patch.find, $patch.replace)
    $zip = [IO.Compression.ZipFile]::Open($jar, 'Update')
    try {
        $zip.GetEntry($patch.entry).Delete()
        $writer = New-Object IO.StreamWriter($zip.CreateEntry($patch.entry).Open(), $utf8)
        try { $writer.Write($text) } finally { $writer.Dispose() }
    } finally { $zip.Dispose() }
}

function Test-Installed([string]$path, $item) {
    if (-not (Test-Path -LiteralPath $path)) { return $false }
    if ($item.patch) {
        try { return (Get-ZipText $path $item.patch.entry).Contains($item.patch.replace) } catch { return $false }
    }
    return (Get-FileHash -LiteralPath $path -Algorithm SHA512).Hash -eq $item.sha512
}

# 1. Move mods that are not part of the pack out of the way, so they cannot break it.
$wanted = @{}
foreach ($item in $manifest) { if ($item.folder -eq 'mods') { $wanted[$item.name] = $true } }
$modsDir = Join-Path $GameDir 'mods'
if (Test-Path -LiteralPath $modsDir) {
    Get-ChildItem -LiteralPath $modsDir -Filter *.jar -File | Where-Object { -not $wanted.ContainsKey($_.Name) } |
        ForEach-Object { Write-Host "Backing up extra mod: $($_.Name)"; Move-ToBackup $_.FullName }
}

# 2. Download every mod, resource pack and shader from its official source and verify it.
$failed = @()
$web = New-Object Net.WebClient
$index = 0
foreach ($item in $manifest) {
    $index++
    $folder = Join-Path $GameDir $item.folder
    New-Item -ItemType Directory -Force -Path $folder | Out-Null
    $target = Join-Path $folder $item.name
    if (Test-Installed $target $item) { continue }

    Write-Host ("[{0}/{1}] {2}" -f $index, $manifest.Count, $item.name)
    $temp = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid().ToString() + '.tmp')
    $ok = $false
    foreach ($attempt in 1..3) {
        try {
            $web.Headers['User-Agent'] = 'dragons-pack-installer'
            $web.DownloadFile($item.url, $temp)
            if ((Get-FileHash -LiteralPath $temp -Algorithm SHA512).Hash -ne $item.sha512) { throw 'checksum mismatch' }
            $ok = $true
            break
        } catch {
            Write-Host "    attempt $attempt failed: $($_.Exception.Message)"
        }
    }
    if (-not $ok) { $failed += $item; continue }
    if (Test-Path -LiteralPath $target) { Move-ToBackup $target }
    Move-Item -LiteralPath $temp -Destination $target -Force
    if ($item.patch) { Repair-Jar $target $item.patch }
}

# 3. Copy configs and KubeJS scripts (existing files are backed up first).
$overrides = Join-Path $repo 'overrides'
$optionsSource = Join-Path $overrides 'options.txt'
Get-ChildItem -LiteralPath $overrides -Recurse -File | Where-Object { $_.FullName -ne $optionsSource } | ForEach-Object {
    $target = Join-Path $GameDir $_.FullName.Substring($overrides.Length).TrimStart('\')
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    if (Test-Path -LiteralPath $target) {
        if ((Get-FileHash -LiteralPath $target).Hash -eq (Get-FileHash -LiteralPath $_.FullName).Hash) { return }
        Move-ToBackup $target
    }
    Copy-Item -LiteralPath $_.FullName -Destination $target
}

# 4. Merge keybinds and settings into options.txt, keeping settings the pack does not define.
$optionsTarget = Join-Path $GameDir 'options.txt'
$merged = [ordered]@{}
if (Test-Path -LiteralPath $optionsTarget) {
    foreach ($line in [IO.File]::ReadAllLines($optionsTarget, $utf8)) {
        if ($line.Contains(':')) { $merged[$line.Split(':')[0]] = $line }
    }
    New-Item -ItemType Directory -Force -Path $backup | Out-Null
    Copy-Item -LiteralPath $optionsTarget -Destination (Join-Path $backup 'options.txt')
}
foreach ($line in [IO.File]::ReadAllLines($optionsSource, $utf8)) {
    if ($line.Contains(':')) { $merged[$line.Split(':')[0]] = $line }
}
[IO.File]::WriteAllLines($optionsTarget, [string[]]@($merged.Values), $utf8)

Write-Host ''
if (Test-Path -LiteralPath $backup) { Write-Host "Previous files were saved in: $backup" }
if ($failed.Count) {
    Write-Host "$($failed.Count) file(s) could not be downloaded. Run the script again, or get them by hand:"
    $failed | ForEach-Object { Write-Host "  $($_.folder)\$($_.name)  <-  $($_.url)" }
    exit 1
}
Write-Host "Done: $($manifest.Count) files installed into $GameDir"
