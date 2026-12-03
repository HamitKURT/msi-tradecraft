# MST POC 3 - System Command Execution via Transform

MST transform injects a CustomAction that runs an arbitrary system command during installation. No payload files are embedded - the command runs directly via `cmd.exe`.

## How it works

1. `build.ps1` backdoors the target MSI with `msisnatcher` in `execute` mode (default command: `calc`)
2. `torch.exe` extracts the MST from the diff
3. At install time, the MST adds a Type 34 CustomAction (Directory + ExeCommand) that runs the specified command

This is the simplest MST attack - just two table rows (CustomAction + InstallExecuteSequence).

## Files

- `build.ps1` - backdoors MSI with command, extracts MST (default: `calc`, override with `-Command`)
- `run.bat` / `cleanup.bat` - install / uninstall
