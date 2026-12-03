# MST POC 5 - Desktop Shortcut Drop via Transform

MST transform injects a Shortcut table entry that creates a `.lnk` file on the Desktop when the MSI installs. No files are embedded in a CAB - the Windows Installer creates the shortcut from table metadata at install time.

## How it works

1. `build.ps1` runs `msisnatcher` in `shortcut` mode, which inserts Component, Registry (keypath), Shortcut, FeatureComponents, and RemoveFile table rows
2. `torch.exe` extracts the MST from the diff
3. At install time, the MST adds the table rows; the Windows Installer creates `Report-2027.lnk` on the Desktop pointing to the specified command (default: `calc.exe`)
4. On uninstall, the RemoveFile entry cleans up the shortcut

## Why this works via MST

The Shortcut table is a regular MSI table (not a _Streams/CAB entry). The Windows Installer engine synthesizes the `.lnk` file from table metadata at install time, so torch.exe captures it as a table-level diff.

## Custom arguments

For a stager demo (shortcut that downloads and executes a payload):

```powershell
.\build.ps1 -Command "cmd.exe" -Arguments '/c powershell -ep bypass -c "..."' -ShortcutName "Report-2027"
```

## Files

- `build.ps1` - uses msisnatcher shortcut mode, extracts MST (default: calc.exe, PuTTY target)
- `run.bat` / `cleanup.bat` - install / uninstall
