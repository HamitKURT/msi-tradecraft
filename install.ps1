#Requires -Version 5.1
<#
.SYNOPSIS
    Installs prerequisites and syncs Python environments for all tools.
.DESCRIPTION
    1. Checks for Python >= 3.13. If missing, installs via winget or choco.
    2. Installs uv (astral-sh/uv) for running scripts.
    3. Checks for .NET Framework 3.5 (needed by WiX MakeSfxCA).
    4. Runs uv sync in each Python project to create .venv and install deps.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --- helpers ----------------------------------------------------------------

function Write-Step([string]$msg) { Write-Host "`n>> $msg" -ForegroundColor Cyan }
function Write-Ok([string]$msg)   { Write-Host "   $msg" -ForegroundColor Green }
function Write-Warn([string]$msg) { Write-Host "   $msg" -ForegroundColor Yellow }

function Test-Command([string]$name) {
    [bool](Get-Command $name -ErrorAction SilentlyContinue)
}

function Get-PythonVersion {
    foreach ($cmd in @('python', 'python3', 'py')) {
        if (-not (Test-Command $cmd)) { continue }
        try {
            $raw = if ($cmd -eq 'py') {
                & py -3 --version 2>$null
            } else {
                & $cmd --version 2>$null
            }
            if ($raw -match 'Python (\d+\.\d+\.\d+)') {
                $v = [version]$Matches[1]
                if ($v -ge [version]'3.13.0') { return $v }
            }
        } catch {}
    }
    return $null
}

function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
}

$baseDir = $PSScriptRoot

# --- Python -----------------------------------------------------------------

Write-Step 'Checking for Python >= 3.13'

$pyVer = Get-PythonVersion
if ($pyVer) {
    Write-Ok "Found Python $pyVer"
} else {
    Write-Warn 'Python >= 3.13 not found. Installing...'

    if (Test-Command 'winget') {
        Write-Step 'Installing Python via winget'
        winget install --id Python.Python.3.13 --accept-source-agreements --accept-package-agreements
    } elseif (Test-Command 'choco') {
        Write-Step 'Installing Python via choco'
        choco install python313 -y
    } else {
        Write-Error 'Neither winget nor choco found. Install Python 3.13+ manually from https://www.python.org/downloads/'
    }

    Refresh-Path
    $pyVer = Get-PythonVersion
    if (-not $pyVer) {
        Write-Error 'Python was installed but is not on PATH. Restart your terminal and re-run this script.'
    }
    Write-Ok "Python $pyVer installed"
}

# --- uv --------------------------------------------------------------------

Write-Step 'Checking for uv'

if (Test-Command 'uv') {
    $uvVer = (& uv --version 2>$null) -replace '^uv\s+', ''
    Write-Ok "Found uv $uvVer"
} else {
    Write-Warn 'uv not found. Installing...'

    if (Test-Command 'winget') {
        Write-Step 'Installing uv via winget'
        winget install --id astral-sh.uv --accept-source-agreements --accept-package-agreements
    } elseif (Test-Command 'choco') {
        Write-Step 'Installing uv via choco'
        choco install uv -y
    } else {
        Write-Step 'Installing uv via official installer'
        irm https://astral.sh/uv/install.ps1 | iex
    }

    Refresh-Path
    if (-not (Test-Command 'uv')) {
        Write-Error 'uv was installed but is not on PATH. Restart your terminal and re-run this script.'
    }
    $uvVer = (& uv --version 2>$null) -replace '^uv\s+', ''
    Write-Ok "uv $uvVer installed"
}

# --- .NET Framework 3.5 (needed by WiX SfxCA host for dotnet custom actions) -

Write-Step 'Checking for .NET Framework 3.5'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
try {
    $net35 = Get-WindowsOptionalFeature -Online -FeatureName NetFx3 -ErrorAction Stop
    if ($net35.State -eq 'Enabled') {
        Write-Ok '.NET Framework 3.5 is enabled'
    } else {
        if ($isAdmin) {
            Write-Warn '.NET Framework 3.5 not enabled. Installing...'
            Enable-WindowsOptionalFeature -Online -FeatureName NetFx3 -All -NoRestart | Out-Null
            Write-Ok '.NET Framework 3.5 enabled'
        } else {
            Write-Warn '.NET Framework 3.5 not enabled. Run install.ps1 as admin to install it, or enable manually.'
        }
    }
} catch {
    Write-Warn ".NET Framework 3.5 check requires elevation. Skipping (only needed for dotnet custom-action POCs)."
}

# --- target MSI installers ---------------------------------------------------

Write-Step 'Downloading target MSI installers'

$dlScript = Join-Path $baseDir "target\download.ps1"
if (Test-Path $dlScript) {
    & $dlScript
} else {
    Write-Warn 'target\download.ps1 not found, skipping MSI downloads'
}

# --- uv sync for all Python projects ----------------------------------------

Write-Step 'Syncing Python environments (uv sync)'

$projects = @(
    @{ Name = "loader";        Path = Join-Path $baseDir "loader" }
    @{ Name = "MSISnatcher";   Path = Join-Path $baseDir "tools\MSISnatcher" }
    @{ Name = "msidump";       Path = Join-Path $baseDir "tools\msidump" }
    @{ Name = "universal-mst"; Path = Join-Path $baseDir "tools\universal-mst" }
)

$failed = @()
foreach ($proj in $projects) {
    $toml = Join-Path $proj.Path "pyproject.toml"
    if (-not (Test-Path $toml)) {
        Write-Warn "$($proj.Name): pyproject.toml not found, skipping"
        continue
    }
    Write-Host "   $($proj.Name)... " -NoNewline
    Push-Location $proj.Path
    $prevEAP = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $syncOut = & uv sync 2>&1
    $syncExit = $LASTEXITCODE
    $ErrorActionPreference = $prevEAP
    Pop-Location
    if ($syncExit -eq 0) {
        Write-Host "OK" -ForegroundColor Green
    } else {
        Write-Host "FAIL" -ForegroundColor Red
        $syncOut | ForEach-Object { Write-Warn "  $_" }
        $failed += $proj.Name
    }
}

if ($failed.Count -gt 0) {
    Write-Warn "Failed to sync: $($failed -join ', ')"
}

# --- done -------------------------------------------------------------------

Write-Step 'Ready'
Write-Host @"

  All Python environments synced. Usage:

    uv run --project tools\MSISnatcher tools\MSISnatcher\msisnatcher.py --help
    uv run --project tools\msidump tools\msidump\msidump.py --help
    uv run --project loader loader\generateLoader.py --help

  Build a POC:
    cd pocs\msi\1-exe
    .\build.ps1

"@
