# Tools

Utilities used by the POC build scripts and for manual MSI inspection.

## Python tools

| Tool | Purpose |
| ------ | --------- |
| **MSISnatcher** | Backdoors an MSI by injecting custom actions, embedded binaries, shortcuts, or registry entries. The core engine behind every automated POC. |
| **msidump** | Dumps and inspects MSI/MST internal tables, streams, and embedded files. Useful for verifying what a build produced. |
| **universal-mst** | Patches an MST transform's validation flags so it applies to any MSI, not just the one it was originally diffed against. |

## Third-party tools

| Tool | Purpose | License |
| ------ | --------- | --------- |
| **WiX Toolset 3.11** (`wix/`) | MSI compiler (`candle` + `light`), MST differ (`torch`), and `MakeSfxCA` for wrapping .NET DLLs into native MSI custom actions. | MS-RL |
| **GadgetToJScript** (`GadgetToJScript/`) | Converts a .NET assembly into a JScript/VBScript payload for script-based custom actions. | GPL-3.0 |
| **SuperOrca** (`SuperORCA/`) | GUI MSI table editor for manual inspection and the hands-on backdoor walkthrough POC. | Freeware |
| **lessmsi** (`lessmsi/`) | GUI and CLI tool for extracting and inspecting MSI contents without installing. | MIT |
