# POC 4 - .NET DLL via MakeSfxCA

MSI executes a managed .NET CustomAction DLL directly. The DLL is wrapped into a native DLL by MakeSfxCA so the MSI engine can load it as a standard CustomAction.

## How it works

1. `build.ps1` compiles a CreateThread .NET DLL using `generateLoader.py` with `-M` (MSI mode) and `-dv v2` (.NET 2.0)
2. `MakeSfxCA.exe` wraps the managed DLL + its config + `Microsoft.Deployment.WindowsInstaller.dll` into a native `CustomAction.CA.dll`
3. The native DLL is embedded in the MSI Binary table
4. On install, a Type 7 CustomAction loads the CLR, finds the `[CustomAction]` entry point, and calls it
5. The entry point allocates RWX memory, copies shellcode, spawns a thread, sleeps 5 seconds, and returns `ActionResult.Success` - calc appears

## Key WXS elements

- `<Binary>` - stores `CustomAction.CA.dll` (the MakeSfxCA-wrapped native DLL)
- `<CustomAction>` Type 7 (`BinaryKey` + `DllEntry`) - invokes the managed entry point
- Must compile with .NET v2 (`csc v2.0.50727`) because `sfxca.dll` binds to CLR 2.0

## Why Sleep instead of WaitForSingleObject

The shellcode runs in-process inside `msiexec.exe`. `WaitForSingleObject(INFINITE)` would block the CustomAction forever and hang the MSI installation. `Sleep(5000)` gives the shellcode time to run, then returns control to the installer.

## Files

- `src/poc-4-dotnet.wxs` - WiX template
- `build.ps1` - builds managed DLL, wraps with MakeSfxCA, compiles MSI
- `run.bat` / `cleanup.bat` - install / uninstall
