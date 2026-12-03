# MSI Backdoor POCs

Each POC takes a legitimate MSI installer, injects a payload using a different technique, and produces a backdoored copy. By default all POCs use calculator shellcode.

## Usage

```powershell
cd pocs\msi\1-exe
.\build.ps1              # build with calc shellcode (default)
.\run.bat                # install the backdoored MSI
.\cleanup.bat            # uninstall
```

To use custom shellcode or a different target MSI:

```powershell
.\build.ps1 -Shellcode C:\path\to\payload.bin -TargetMsi C:\path\to\installer.msi
```

## POCs

| # | Folder | Technique | Description |
| --- | -------- | ----------- | ------------- |
| 1 | `1-exe` | Embedded EXE | Shellcode compiled into an EXE, stored in the MSI Binary table, executed via CustomAction |
| 2 | `2-jscript` | JScript CA | Shellcode wrapped into a JScript payload (via GadgetToJScript), runs as a script custom action |
| 3 | `3-post-actions` | PowerShell stager | Post-install custom action runs PowerShell to download and load a .NET DLL from a local HTTP server |
| 4 | `4-dotnet` | .NET DLL CA | Shellcode compiled into a .NET DLL, wrapped with MakeSfxCA, executed as a managed custom action |
| 5 | `5-lnk` | Desktop shortcut | Drops a .lnk file to the Desktop that points to a PowerShell stager fetching a .NET DLL |
| 6 | `6-com-hijack` | COM hijack | Writes a registry-based COM hijack that triggers when a target CLSID is loaded |
| 7 | `7-dotnet-backdoor` | .NET DLL injection | Injects a MakeSfxCA-wrapped .NET DLL into an existing MSI (no WiX compilation needed) |
| - | `backdoor` | Manual walkthrough | Hands-on exercise using SuperOrca to manually edit MSI tables |
