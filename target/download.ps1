#Requires -Version 5.1
<#
.SYNOPSIS
    Downloads target MSI installers used as backdoor demo targets.
.DESCRIPTION
    Downloads specific versions of legitimate MSI installers and verifies
    their SHA-256 checksums. These are unmodified copies of official releases
    used solely as targets for the security training POCs.
#>

$ErrorActionPreference = 'Stop'

function Get-Sha256([string]$path) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $stream = [System.IO.File]::OpenRead($path)
        try {
            $bytes = $sha.ComputeHash($stream)
            return [BitConverter]::ToString($bytes).Replace('-','').ToLower()
        } finally { $stream.Close() }
    } finally { $sha.Dispose() }
}

$targets = @(
    @{
        Name   = "PuTTY 0.67"
        File   = "putty-0.67-installer.msi"
        Url    = "https://the.earth.li/~sgtatham/putty/0.67/x86/putty-0.67-installer.msi"
        Sha256 = "70710aadc1360deb779f780f73953334d35267a43b5d2fecc18b2bd74c53afe7"
    }
    @{
        Name   = "KeePass 2.61"
        File   = "KeePass-2.61.msi"
        Url    = "https://sourceforge.net/projects/keepass/files/KeePass%202.x/2.61/KeePass-2.61.msi/download"
        Sha256 = "c7d1b38c6bbc953e857ac6197d01adfd66ff50824b65d9ed470fe8db0113c6ca"
    }
    @{
        Name   = "GitHub CLI 2.94.0"
        File   = "gh_2.94.0_windows_amd64.msi"
        Url    = "https://github.com/cli/cli/releases/download/v2.94.0/gh_2.94.0_windows_amd64.msi"
        Sha256 = "a44e43d3da36b537c48f200b316c72c1158dee86ace2641af2f912ad9c80667c"
    }
    @{
        Name   = "Notepad++ 8.9.6.4"
        File   = "npp.8.9.6.4.Installer.x64.msi"
        Url    = "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.9.6.4/npp.8.9.6.4.Installer.x64.msi"
        Sha256 = "caf99c55acf3b9dc40bd0b1c414a2df3addd580e2c0184da9a1f8a3c4bec3f7a"
    }
    @{
        Name   = "WireGuard 0.5.3"
        File   = "wireguard-amd64-0.5.3.msi"
        Url    = "https://download.wireguard.com/windows-client/wireguard-amd64-0.5.3.msi"
        Sha256 = "76fcec042c5989c5b816cd32eaed1e5b1c3b998a4b1c9eca55f299e3314ef7e4"
    }
)

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$outDir = $PSScriptRoot
$ok = 0
$fail = 0

foreach ($t in $targets) {
    $dest = Join-Path $outDir $t.File

    if (Test-Path $dest) {
        $hash = Get-Sha256 $dest
        if ($hash -eq $t.Sha256) {
            Write-Host "[=] $($t.Name) already present and verified." -ForegroundColor Green
            $ok++
            continue
        }
        Write-Host "[!] $($t.Name) exists but hash mismatch -- re-downloading." -ForegroundColor Yellow
    }

    Write-Host "[>] Downloading $($t.Name)..." -ForegroundColor Cyan
    try {
        $wc = New-Object System.Net.WebClient
        $wc.DownloadFile($t.Url, $dest)
    } catch {
        Write-Host "[X] FAILED to download $($t.Name): $_" -ForegroundColor Red
        $fail++
        continue
    }

    $hash = Get-Sha256 $dest
    if ($hash -eq $t.Sha256) {
        Write-Host "[+] $($t.Name) OK (SHA-256 verified)" -ForegroundColor Green
        $ok++
    } else {
        Write-Host "[X] $($t.Name) HASH MISMATCH!" -ForegroundColor Red
        Write-Host "    Expected: $($t.Sha256)" -ForegroundColor Red
        Write-Host "    Got:      $hash" -ForegroundColor Red
        Remove-Item $dest -Force
        $fail++
    }
}

# Copy PuTTY MSI into the backdoor POC directory (used as its pre-staged target)
$putty = Join-Path $outDir "putty-0.67-installer.msi"
$backdoorDir = Join-Path (Split-Path $outDir) "pocs\msi\backdoor"
if ((Test-Path $putty) -and (Test-Path $backdoorDir)) {
    Copy-Item $putty (Join-Path $backdoorDir "putty-0.67-installer.msi") -Force
    Write-Host "[+] Copied PuTTY MSI to pocs\msi\backdoor\" -ForegroundColor Green
}

Write-Host "`n[*] Done: $ok OK, $fail failed." -ForegroundColor $(if ($fail -eq 0) { 'Green' } else { 'Yellow' })
if ($fail -gt 0) { exit 1 }
