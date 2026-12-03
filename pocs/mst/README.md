# MST Transform POCs

MSI Transform (.mst) files modify an MSI at install time without touching the original file. An attacker prepares a malicious transform offline, then applies it during installation: `msiexec /i legit.msi TRANSFORMS=evil.mst /q`.

The original MSI stays digitally signed and unmodified - the transform injects backdoor records at runtime.

## Pipeline

Each POC follows the same 3-step flow:

1. **build.ps1** copies the target MSI, backdoors the copy with `msisnatcher`, then uses `torch.exe` to extract the diff as an MST
2. **run.bat** installs the original MSI with the MST applied
3. **cleanup.bat** uninstalls

## POCs

| # | Technique | msisnatcher mode | What happens |
|---|-----------|-----------------|--------------|
| 1 | EXE in Binary table | `run-exe` | Embeds EXE, runs it via CustomAction during install |
| 2 | JScript in Binary table | `script` | Embeds JScript, executes function via CustomAction |
| 3 | System command execution | `execute` | Adds CustomAction that runs a system command |
| 4 | .NET DLL CustomAction | `dotnet` | Embeds MakeSfxCA-wrapped .NET DLL, calls managed method |
| 5 | Desktop shortcut drop | `shortcut` | Adds Shortcut table entry; installer creates .lnk on Desktop |

## Limitations

MST transforms capture table-level diffs (Binary, CustomAction, Shortcut, etc.). They do NOT carry:

- **_Streams / embedded CABs** - so `drop-files` mode (which inserts a new cabinet) cannot work via MST
- **COM hijacking** via MST is not straightforward since it requires both Registry and file changes

These techniques require direct MSI modification instead.
