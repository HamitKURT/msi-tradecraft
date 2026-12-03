# POC 5 - Malicious LNK Shortcut

MSI drops a `.lnk` shortcut to the user's Desktop. When clicked, the shortcut runs a hidden PowerShell stager that downloads and executes a .NET DLL, then opens a decoy URL as cover.

## How it works

1. `build.ps1` compiles a CreateThread .NET DLL using `generateLoader.py` and places it in `www/`
2. The WXS uses a `<Shortcut>` element to drop `Report-2027.lnk` to `DesktopFolder`
3. The shortcut targets `cmd.exe` with arguments that:
   - Launch a hidden PowerShell process to download and reflectively load the .NET DLL
   - Open a decoy Gartner URL in the default browser (social engineering cover)
4. When the user clicks the LNK, the stager fetches `loader.dll` from the attacker's HTTP server, loads it via `[Reflection.Assembly]::Load()`, and calls `Execute()` - calc appears
5. The decoy browser tab opens simultaneously to mask the activity

## Key WXS elements

- `<Shortcut>` - creates the .lnk file via MSI's Shortcut table
- `Target="[System64Folder]cmd.exe"` - the LNK runs cmd.exe with embedded PowerShell stager
- No CustomAction needed - execution is deferred until the user clicks the shortcut

## Prerequisites

Start the HTTP server before clicking the LNK: `start-server.bat`

## Files

- `src/poc-5-lnk.wxs` - WiX template with `%%LNK_ARGUMENTS%%` placeholder
- `build.ps1` - builds DLL into `www/`, stamps stager into LNK arguments, compiles MSI
- `run.bat` / `cleanup.bat` - install / uninstall
- `start-server.bat` - launches Python HTTP server on port 8000
- `www/` - serves `loader.dll`
