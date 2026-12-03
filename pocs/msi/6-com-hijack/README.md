# POC 6 - COM Hijacking

MSI plants a COM hijack by dropping a DLL and writing HKCU registry entries that redirect a system COM object. When any application instantiates the hijacked COM class, Windows loads the malicious DLL instead of the legitimate one.

## How it works

1. The MSI drops `sneaky.dll` (precompiled C++ DLL that spawns calc) to `%LOCALAPPDATA%\VcRedist\`
2. It creates HKCU registry entries that override the WBEM Locator COM server:

   ```plain
   HKCU\Software\Classes\CLSID\{4590F811-1D3A-11D0-891F-00AA004B2E24}\InProcServer32
     (Default) = "C:\Users\<user>\AppData\Local\VcRedist\sneaky.dll"
     ThreadingModel = "Both"
   ```

3. HKCU takes precedence over HKLM for COM resolution - no admin rights needed
4. `run.bat` triggers the hijack by running `getmac`, which internally instantiates the WBEM Locator COM object - calc appears
5. Any other WBEM consumer (PowerShell `Get-WmiObject`, `wmic`, etc.) would also trigger it

## Key WXS elements

- `<File>` - drops `sneaky.dll` into the install directory (actual file in the cabinet, unlike other PoCs)
- `<RegistryKey>` with `ForceCreateOnInstall` / `ForceDeleteOnUninstall` - creates and cleans the COM redirect
- No CustomAction - the hijack is entirely passive (registry + DLL placement)

## Why this is different

Unlike the other PoCs, execution is not triggered during MSI installation. The MSI only stages the hijack. Code runs later, when a victim application consumes the hijacked COM object.

## Files

- `src/poc-6-com-hijack.wxs` - WiX template
- `build.ps1` - copies DLL, stamps GUIDs, compiles MSI
- `run.bat` - installs MSI + triggers via `getmac`
- `cleanup.bat` - uninstalls MSI (removes DLL + registry)
- `bin/sneaky.dll` - precompiled COM proxy DLL (x64)
