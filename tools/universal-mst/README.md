# Universal MST

Patches an MST transform file so it applies to **any** MSI, regardless of ProductCode, version, language, or UpgradeCode.

## Background

When `msiexec` applies a transform, it calls `ValidateTransformCore` in `msi.dll` which reads the **validation flags** from the MST's `SummaryInformation` stream (PID 16, high word). Each bit enables a specific check:

```plain
Bit 0  (0x001): Validate language
Bit 1  (0x002): Validate product code
Bit 3  (0x008): Validate major version only
Bit 4  (0x010): Validate major+minor version
Bit 5  (0x020): Validate full version
Bit 6  (0x040): Target version < transform version
Bit 7  (0x080): Target version <= transform version
Bit 8  (0x100): Target version == transform version
Bit 9  (0x200): Target version >= transform version
Bit 10 (0x400): Target version > transform version
Bit 11 (0x800): Validate upgrade code
```

When **all bits are 0**, every check is skipped - the transform is unconditionally accepted.

The low word of PID 16 controls **error conditions** - what happens when the transform encounters schema mismatches (adding a row that exists, deleting one that doesn't, etc.). Setting it to `0x1F` suppresses all such errors, making the transform maximally robust across different MSI schemas.

## How the script works

`makeItUniversal.py` uses the Windows MSI API (`msi.dll`) via `ctypes` to:

1. Open the MST's `SummaryInformation` stream with `MsiGetSummaryInformation`
2. Read PID 16 (CharCount) with `MsiSummaryInfoGetProperty`
3. Set PID 16 to `0x0000001F`:
   - High word `0x0000` = validation_flags = 0 (no checks)
   - Low word `0x001F` = error_conditions = all suppressed
4. Persist with `MsiSummaryInfoPersist`
5. Verify the written value

No external dependencies - only Python stdlib (`ctypes`, `shutil`, `argparse`).

## Usage

```cmd
uv run tools/universal-mst/makeItUniversal.py input.mst output.mst
```

Or directly:

```cmd
py tools/universal-mst/makeItUniversal.py input.mst output.mst [-v]
```

The `-v` flag shows PID 9 (RevNumber) which contains the source/target ProductCode and UpgradeCode identifiers embedded in the MST.

## Example

```plain
> py tools/universal-mst/makeItUniversal.py transform.mst universal.mst

[*] Input  : transform.mst
    PID 16 : 0x08030000
      validation_flags  = 0x0803  (checks enabled)
      error_conditions  = 0x0000

[+] Output : universal.mst
    PID 16 : 0x0000001F
      validation_flags  = 0x0000  (universal)
      error_conditions  = 0x001F  (all suppressed)
```

The resulting `universal.mst` can then be applied to any MSI:

```cmd
msiexec /i any-target.msi TRANSFORMS=universal.mst /qn
```

## Why this works

An MST only needs **overlapping table schemas** with the target MSI. The tables used by our POCs - `Binary`, `CustomAction`, `InstallExecuteSequence`, `Shortcut`, `Component`, `Registry`, `FeatureComponents` - are present in virtually every MSI. The transform adds rows to these existing tables; it does not add new tables.

## Limitations

- **TransformsSecure**: if the target MSI sets the `TransformsSecure` property (or the machine policy `TransformsSecure` is enabled), `msiexec` runs `CMsiSecureRepairManager` checks on injected custom actions. Type 2 (EXE from Binary) and Type 34/50 (EXE from Directory/Property) are hash-checked. Script-based CAs (Type 5/6 JScript/VBScript) and DLL CAs (Type 1) are **not** hash-checked.
- **Table additions vs. row additions**: if the target MSI lacks a table the transform tries to add rows to (e.g., no `Shortcut` table), the Windows Installer creates the table on the fly. This works for most MSIs but may cause issues with `SecureRepair` on some signed packages.
