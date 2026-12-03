# MSI Attack Techniques

PoCs demonstrating different ways to weaponize Windows Installer (MSI) packages for code execution. Each builds a per-user MSI (no UAC) that spawns `calc`.

## PoCs

| # | Technique | MSI Mechanism | Requires HTTP |
| --- | ----------- | --------------- | --------------- |
| 1-exe | Embedded EXE | Binary table + Type 1 CustomAction | No |
| 2-jscript | JScript via GadgetToJScript | Binary table + Type 5 JScriptCall CustomAction | No |
| 3-post-actions | PowerShell stager | Directory + ExeCommand CustomAction (Type 34) | Yes |
| 4-dotnet | .NET DLL (MakeSfxCA) | Binary table + Type 7 managed CustomAction | No |
| 5-lnk | Malicious LNK shortcut | Shortcut table drops .lnk to Desktop | Yes |
| 6-com-hijack | COM Hijacking | File + Registry entries (no CustomAction) | No |

## Usage

Each PoC directory contains:

- `build.ps1` - compiles the MSI (run first)
- `run.bat` - quiet-installs the MSI
- `cleanup.bat` - quiet-uninstalls the MSI
- `start-server.bat` - starts HTTP server (PoCs 3 and 5 only)
- `src/*.wxs` - WiX source template with `CHANGEME_N` markers

## Shared Resources

- `shellcode/` - calc shellcode (`x64/calc64.bin`, `x86/calc86.bin`)
- `loader/` - `generateLoader.py` builds .NET shellcode loaders (DynamicPInvoke)
- `tools/wix/` - WiX 3.x toolchain (candle, light, MakeSfxCA)
- `tools/GadgetToJScript/` - .NET-to-JScript converter
