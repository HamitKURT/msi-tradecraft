# Target MSI Installers

Legitimate, unmodified MSI installers downloaded from their publishers' official channels. These serve as targets that the POCs backdoor during the build step.

## Download

```powershell
.\download.ps1
```

The script downloads each installer and verifies its SHA-256 checksum. Files already present and verified are skipped. This runs automatically as part of `install.ps1`.

## Included installers

| File | Software | Why included |
| ------ | ---------- | ------------- |
| `putty-0.67-installer.msi` | PuTTY 0.67 | Small, simple MSI - default target for most POCs |
| `KeePass-2.61.msi` | KeePass 2.61 | MSI with richer table structure |
| `gh_2.94.0_windows_amd64.msi` | GitHub CLI 2.94.0 | Large modern MSI |
| `npp.8.9.6.4.Installer.x64.msi` | Notepad++ 8.9.6.4 | Widely recognized installer |
| `wireguard-amd64-0.5.3.msi` | WireGuard 0.5.3 | Signed enterprise-grade MSI |

## Selecting a target in build.ps1

Most `build.ps1` scripts accept a `-TargetMsi` parameter and default to PuTTY:

```powershell
# Default (PuTTY)
.\build.ps1

# Specify a different target
.\build.ps1 -TargetMsi ..\..\target\KeePass-2.61.msi
```
