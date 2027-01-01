[CmdletBinding()]
param(
    [switch]$SkipGui,
    [switch]$SkipBuild,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$ForgeRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ToolRoot = Join-Path $ForgeRoot ".forge\toolchain\windows"
$QtInstallRoot = Join-Path $ToolRoot "qt"
$BuildRoot = Join-Path $ForgeRoot "out\build\windows-debug-local"
$QtVersion = "6.12.1"
$AqtVersion = "3.3.1"

function Write-Step([string]$Message) {
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Refresh-ProcessPath {
    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machinePath;$userPath"
}

function Get-CommandPath([string]$Name) {
    $command = Get-Command $Name -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    return $null
}

function Install-WinGetPackage([string]$Id, [string]$Name) {
    if (-not (Get-CommandPath "winget")) {
        throw "winget wurde nicht gefunden. Installiere zuerst 'App-Installer' aus dem Microsoft Store und starte PowerShell neu."
    }

    Write-Step "Installiere/prüfe $Name"
    & winget install --id $Id --exact --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        $list = & winget list --id $Id --exact 2>$null
        if ($LASTEXITCODE -ne 0 -or -not ($list -match [regex]::Escape($Id))) {
            throw "Installation von $Name fehlgeschlagen (winget exit code $LASTEXITCODE)."
        }
    }
    Refresh-ProcessPath
}

function Find-QtRoot([string]$Root) {
    $config = Get-ChildItem -Path $Root -Filter "Qt6Config.cmake" -File -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -match "[\\/]lib[\\/]cmake[\\/]Qt6[\\/]Qt6Config\.cmake$" } |
        Select-Object -First 1

    if (-not $config) { return $null }

    $qtRoot = $config.Directory.Parent.Parent.Parent.FullName
    return (Resolve-Path $qtRoot).Path
}

function Find-MingwRoot([string]$Root) {
    $compiler = Get-ChildItem -Path $Root -Filter "g++.exe" -File -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -match "[\\/]bin[\\/]g\+\+\.exe$" } |
        Select-Object -First 1

    if (-not $compiler) { return $null }
    return (Split-Path (Split-Path $compiler.FullName -Parent) -Parent)
}

Write-Step "Prüfe Windows-Architektur"
if (-not [Environment]::Is64BitOperatingSystem) {
    throw "Forge Windows-Bootstrap unterstützt derzeit nur Windows x64."
}

New-Item -ItemType Directory -Force -Path $ToolRoot | Out-Null
New-Item -ItemType Directory -Force -Path $QtInstallRoot | Out-Null

Install-WinGetPackage "Git.Git" "Git"
Install-WinGetPackage "Kitware.CMake" "CMake"
Install-WinGetPackage "Ninja-build.Ninja" "Ninja"
Install-WinGetPackage "Python.Python.3.12" "Python 3.12"

if (-not (Get-CommandPath "cmake")) { throw "CMake ist nach der Installation nicht im PATH." }
if (-not (Get-CommandPath "ninja")) { throw "Ninja ist nach der Installation nicht im PATH." }
if (-not (Get-CommandPath "git")) { throw "Git ist nach der Installation nicht im PATH." }

$cmakeVersion = (& cmake --version | Select-Object -First 1)
if ($cmakeVersion -notmatch "version\s+(\d+)\.(\d+)") { throw "CMake-Version konnte nicht erkannt werden: $cmakeVersion" }
if ([int]$Matches[1] -lt 3 -or ([int]$Matches[1] -eq 3 -and [int]$Matches[2] -lt 25)) {
    throw "Forge benötigt CMake 3.25 oder neuer. Gefunden: $cmakeVersion"
}

$Python = Get-CommandPath "python"
if (-not $Python) { throw "Python wurde installiert, aber python.exe ist nicht im PATH." }

$QtRoot = $null
$MingwRoot = $null

Write-Step "Installiere aqtinstall $AqtVersion"
& $Python -m pip install --user "aqtinstall==$AqtVersion"
if ($LASTEXITCODE -ne 0) { throw "aqtinstall konnte nicht installiert werden." }

# The compiler is required for CLI-only and GUI builds alike.
$MingwRoot = Find-MingwRoot $ToolRoot
if ($Force -or -not $MingwRoot) {
    Write-Step "Ermittle das passende MinGW 15.1 Paket aus dem Qt-Repository"
    $toolList = & $Python -m aqt list-tool windows desktop tools_mingw 2>&1 | Out-String
    $variantMatch = [regex]::Match($toolList, "qt\.tools\.win64_mingw1510")
    if (-not $variantMatch.Success) {
        throw "aqt list-tool lieferte kein Qt-MinGW-15.1-Paket. Ausgabe: $toolList"
    }

    $variant = $variantMatch.Value
    & $Python -m aqt install-tool --outputdir $QtInstallRoot windows desktop tools_mingw $variant
    if ($LASTEXITCODE -ne 0) { throw "MinGW 15.1 konnte nicht über das Qt-Repository installiert werden." }
    $MingwRoot = Find-MingwRoot $QtInstallRoot
}

if (-not $SkipGui) {
    $QtRoot = Find-QtRoot $QtInstallRoot
    if ($Force -or -not $QtRoot) {
        Write-Step "Installiere Qt $QtVersion (MinGW x64)"
        & $Python -m aqt install-qt --outputdir $QtInstallRoot windows desktop $QtVersion win64_mingw
        if ($LASTEXITCODE -ne 0) {
            throw "Qt $QtVersion konnte nicht installiert werden. Prüfe, ob diese Qt-Version/Architektur im Qt-Archiv verfügbar ist."
        }
        $QtRoot = Find-QtRoot $QtInstallRoot
    }

    if (-not $QtRoot) { throw "Qt6Config.cmake wurde nach der Installation nicht gefunden." }
}

if (-not $MingwRoot) { throw "g++.exe wurde nach der Installation nicht gefunden." }

foreach ($tool in @("g++.exe", "gcc.exe", "windres.exe", "ar.exe")) {
    if (-not (Test-Path (Join-Path (Join-Path $MingwRoot "bin") $tool))) {
        throw "Erforderliches MinGW-Werkzeug fehlt: $MingwRoot\bin\$tool"
    }
}

$env:Path = (Join-Path (Join-Path $MingwRoot "bin") "") + ";" + $env:Path
Write-Host "MinGW: $MingwRoot"
& (Join-Path (Join-Path $MingwRoot "bin") "g++.exe") --version
if ($LASTEXITCODE -ne 0) { throw "MinGW-Compiler lässt sich nicht starten." }
if (-not $SkipGui) { Write-Host "Qt:    $QtRoot" }

Write-Step "Erzeuge lokale CMakeUserPresets.json"
$userPresetPath = Join-Path $ForgeRoot "CMakeUserPresets.json"

$guiValue = if ($SkipGui) { "OFF" } else { "ON" }
$cacheVariables = [ordered]@{
    CMAKE_BUILD_TYPE = "Debug"
    CMAKE_EXPORT_COMPILE_COMMANDS = "ON"
    FORGE_BUILD_GUI = $guiValue
}

$cacheVariables["FORGE_MINGW_ROOT"] = ($MingwRoot -replace "\\", "/")
if (-not $SkipGui) {
    $cacheVariables["CMAKE_PREFIX_PATH"] = ($QtRoot -replace "\\", "/")
}

$userPresets = [ordered]@{
    version = 6
    configurePresets = @(
        [ordered]@{
            name = "windows-debug-local"
            displayName = "Windows Debug (local bootstrap)"
            inherits = "windows-debug"
            cacheVariables = $cacheVariables
        }
    )
    buildPresets = @(
        [ordered]@{
            name = "windows-debug-local"
            configurePreset = "windows-debug-local"
        }
    )
    testPresets = @(
        [ordered]@{
            name = "windows-debug-local"
            configurePreset = "windows-debug-local"
            output = [ordered]@{ outputOnFailure = $true }
        }
    )
}
[System.IO.File]::WriteAllText($userPresetPath, ($userPresets | ConvertTo-Json -Depth 10), [System.Text.UTF8Encoding]::new($false))

Write-Host "Lokale Konfiguration geschrieben: $userPresetPath"

if ($SkipBuild) {
    Write-Host "Bootstrap abgeschlossen. Build wurde mit -SkipBuild ausgelassen." -ForegroundColor Green
    exit 0
}

Write-Step "Konfiguriere Forge"
& cmake --preset windows-debug-local
if ($LASTEXITCODE -ne 0) { throw "CMake-Konfiguration fehlgeschlagen." }

Write-Step "Baue Forge"
& cmake --build $BuildRoot --parallel
if ($LASTEXITCODE -ne 0) { throw "Forge-Build fehlgeschlagen." }

Write-Step "Führe Unit-Tests aus"
& ctest --test-dir $BuildRoot --output-on-failure
if ($LASTEXITCODE -ne 0) { throw "Mindestens ein Test ist fehlgeschlagen." }

Write-Host "Forge wurde erfolgreich eingerichtet, gebaut und getestet." -ForegroundColor Green
Write-Host "Build-Verzeichnis: $BuildRoot"
