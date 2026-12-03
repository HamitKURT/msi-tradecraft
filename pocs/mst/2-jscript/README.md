# MST POC 2 - JScript Execution via Transform

MST transform injects JScript into the MSI's Binary table and a CustomAction that calls a function in it. The script runs inside `msiexec.exe` during installation.

## How it works

1. `build.ps1` compiles a .NET DLL shellcode loader, converts it to JScript via GadgetToJScript, wraps it in a callable function
2. `msisnatcher` in `script` mode inserts the JScript into the Binary table + CustomAction
3. `torch.exe` extracts the MST from the diff
4. At install time, the MST adds the script to the Binary table and the JScript CustomAction fires

## Notes

GadgetToJScript payloads are commonly detected by AMSI on modern Windows. This POC demonstrates the MST delivery mechanism; the payload may need to be adapted for the target environment.

## Files

- `build.ps1` - builds JScript payload, backdoors MSI, extracts MST
- `run.bat` / `cleanup.bat` - install / uninstall
