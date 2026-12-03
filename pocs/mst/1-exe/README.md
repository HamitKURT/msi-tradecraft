# MST POC 1 - Run EXE via Transform

MST transform injects an EXE into the MSI's Binary table and a CustomAction that runs it during installation. The EXE is extracted to `C:\Windows\Installer\MSIxxxx.tmp` and executed by `msiexec.exe`.

## How it works

1. `build.ps1` compiles a shellcode loader EXE using `generateLoader.py`
2. `msisnatcher` in `run-exe` mode inserts the EXE into the target MSI's Binary table + CustomAction + InstallExecuteSequence
3. `torch.exe` diffs the original and backdoored MSI to produce the transform
4. At install time, `msiexec` applies the MST, which adds the Binary/CustomAction records - the EXE runs during the install sequence

## Files

- `build.ps1` - builds loader EXE, backdoors MSI, extracts MST (default: calc shellcode, PuTTY target)
- `run.bat` - installs original MSI with MST applied
- `cleanup.bat` - uninstalls
