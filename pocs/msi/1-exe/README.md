# POC 1 - Embedded EXE via Binary Table

MSI embeds a shellcode loader EXE in its Binary table. A Type 1 CustomAction extracts and runs it during installation.

## How it works

1. `build.ps1` compiles an EarlyBird shellcode injector EXE using `generateLoader.py` (DynamicPInvoke, .NET)
2. The EXE is embedded into the MSI Binary table via `<Binary SourceFile="loader.exe"/>`
3. On install, a deferred CustomAction extracts the EXE to a temp path and executes it
4. The loader spawns `dllhost.exe` suspended, injects shellcode via `QueueUserAPC`, resumes it - calc appears
5. The EXE exits cleanly; msiexec finishes installation

## Key WXS elements

- `<Binary>` - stores the EXE inside the MSI
- `<CustomAction>` Type 1 (`BinaryKey` + `ExeCommand`) - runs the embedded EXE
- `Return="ignore"` - MSI does not wait for the child process tree

## Files

- `src/poc-1-exe.wxs` - WiX template
- `build.ps1` - builds loader EXE + compiles MSI (`-Shellcode`, `-Arch`)
- `run.bat` / `cleanup.bat` - install / uninstall
