# Simple .NET Shellcode Loader

Takes raw shellcode and produces a .NET assembly (EXE or DLL) or C# source file. The generated binary uses `VirtualAlloc` + `CreateThread` to execute the shellcode in-process.

This loader does not intend to be stealthy, OPSEC safe and operation ready - it is only a simple reference loader producing artifacts for this training needs.

## Usage

```powershell
# EXE (standalone)
uv run generateLoader.py shellcode.bin -o loader.exe -c x64

# DLL with custom entry point (for MSI custom actions)
uv run generateLoader.py shellcode.bin -o loader.dll -c x64 -M -m RunAction

# Target .NET Framework version (v2 or v4)
uv run generateLoader.py shellcode.bin -o loader.exe -c x64 -dv v4

# Source only (no compilation)
uv run generateLoader.py shellcode.bin -o loader.cs
```

## Key flags

| Flag | Purpose |
| ------ | --------- |
| `-c x64/x86` | Target architecture |
| `-o <path>` | Output file (.exe, .dll, or .cs) |
| `-M` | Build as DLL (library) instead of EXE |
| `-m <name>` | Entry point method name (default: `Execute`) |
| `-dv v2/v4` | .NET Framework version for csc.exe |
| `-t createthread/earlybird` | Shellcode injection template |

## Templates

- **createthread** - `VirtualAlloc` + `CreateThread` + `WaitForSingleObject`. Simple and reliable.
- **earlybird** - Early bird APC injection into a suspended child process.
