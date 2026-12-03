# MSI Tradecraft - Fortra & Outflank Giveaway Training (December 2026)

Hands-on lab materials for the December 2026 Fortra / Outflank giveaway session on MSI-based tradecraft for initial access in ethical Red Team engagements.

The training walks through how Windows Installer packages and transforms can be abused to deliver payloads, and provides ready-to-build proof-of-concept exercises they can run in their own labs.

## Setup

Requires **Windows 10/11** with **Python 3.13+** and an internet connection.

```powershell
.\install.ps1
```

The installer checks prerequisites (Python, uv, .NET Framework 3.5), downloads the target MSI files, and creates virtual environments for every Python tool in the repo.

## Repository layout

| Folder | Contents |
| -------- | ---------- |
| `pocs/` | Proof-of-concept exercises (see below) |
| `loader/` | Shellcode loader generator - compiles shellcode into EXEs and .NET DLLs |
| `tools/` | MSISnatcher, msidump, universal-mst, plus bundled third-party utilities (WiX, GadgetToJScript, SuperOrca, lessmsi) |
| `target/` | Download script that fetches legitimate MSI installers used as backdoor targets |
| `shellcode/` | Benign calc-launching shellcode for safe testing |

## POCs

Each POC lives in its own folder with a `build.ps1` that produces the payload, a `run.bat` to install it, and a `cleanup.bat` to uninstall. By default every POC uses calculator shellcode so nothing dangerous runs outside your lab.

POCs are split into two categories:

**`pocs/msi/`** - Backdoored MSI installers (modified copies of a real installer):

| # | Technique |
| --- | ----------- |
| 1-exe | Embedded EXE via Binary table |
| 2-jscript | JScript custom action (GadgetToJScript) |
| 3-post-actions | Post-install PowerShell stager |
| 4-dotnet | .NET DLL custom action (compiled MSI) |
| 5-lnk | Shortcut dropped to Desktop |
| 6-com-hijack | COM hijack persistence via Registry table |
| 7-dotnet-backdoor | .NET DLL injected into an existing MSI |
| backdoor | Manual walkthrough (SuperOrca) |

**`pocs/mst/`** - MSI Transforms (`.mst` files applied to an unmodified installer):

| # | Technique |
| --- | ----------- |
| 1-exe | Embedded EXE via transform |
| 2-jscript | JScript custom action via transform |
| 3-post-actions | Post-install PowerShell stager via transform |
| 4-dotnet | .NET DLL custom action via transform |
| 5-lnk | Desktop shortcut via transform |

MST-based POCs use `universal-mst` to patch the transform so it applies to any MSI, not just the one it was built against.

## License

This project is MIT-licensed. Third-party tools are redistributed under their own licenses - see `LICENSE` for details. Target MSI installers are not included in the repository; they are downloaded from their publishers' official channels at setup time.
