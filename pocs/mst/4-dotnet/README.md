# MST POC 4 - .NET DLL CustomAction via Transform

MST transform injects a MakeSfxCA-wrapped .NET DLL into the Binary table and a CustomAction that calls a managed method. The .NET assembly loads inside `msiexec.exe` and executes shellcode.

## How it works

1. `build.ps1` compiles a .NET CustomAction DLL with `generateLoader.py` (using `-M` for MSI CustomAction annotation)
2. `MakeSfxCA.exe` wraps the managed DLL into a native DLL with the annotated export
3. `msisnatcher` in `dotnet` mode inserts it into the Binary table + CustomAction
4. `torch.exe` extracts the MST from the diff
5. At install time, `msiexec` loads the native DLL, which bootstraps the CLR and calls the managed method - shellcode executes

## Files

- `build.ps1` - builds .NET DLL, wraps with MakeSfxCA, backdoors MSI, extracts MST
- `run.bat` / `cleanup.bat` - install / uninstall
