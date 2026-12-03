# POC 2 - JScript via GadgetToJScript

MSI embeds a JScript payload in its Binary table. The JScript deserializes a .NET DLL at runtime using GadgetToJScript gadget chains, which then runs shellcode.

## How it works

1. `build.ps1` compiles an EarlyBird .NET DLL using `generateLoader.py`
2. `GadgetToJScript.exe` converts the DLL into a JScript file that reconstructs and loads the assembly via .NET deserialization gadgets
3. The JScript is wrapped in a `RunPayload()` function and embedded into the MSI Binary table
4. On install, a Type 5 CustomAction (`JScriptCall`) invokes `RunPayload()`
5. The deserialized .NET DLL spawns `dllhost.exe` suspended, injects shellcode via QueueUserAPC - calc appears

## Key WXS elements

- `<Binary>` - stores the JScript payload inside the MSI
- `<CustomAction>` Type 5 (`BinaryKey` + `JScriptCall`) - executes the named JScript function

## Files

- `src/poc-2-jscript.wxs` - WiX template
- `build.ps1` - builds .NET DLL, converts to JScript, compiles MSI
- `run.bat` / `cleanup.bat` - install / uninstall
