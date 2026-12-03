"""
Make an MST transform universal -- applicable to ANY MSI.

Patches the SummaryInformation stream:
  PID 16 (CharCount) high word = validation_flags = 0  (skip all checks)
  PID 16 (CharCount) low word  = error_conditions = 0x1F (suppress all errors)
"""

from __future__ import annotations

import argparse
import ctypes
import shutil
import sys
from ctypes import wintypes
from pathlib import Path

msi = ctypes.windll.msi

PID_SUBJECT = 3
PID_TEMPLATE = 7
PID_LASTAUTHOR = 8
PID_REVNUMBER = 9
PID_WORDCOUNT = 15
PID_CHARCOUNT = 16

VT_I4 = 3
VT_LPSTR = 30


def open_summary(path: str, update_count: int = 0) -> int:
    h = wintypes.HANDLE()
    rc = msi.MsiGetSummaryInformationW(0, path, update_count, ctypes.byref(h))

    if rc != 0:
        raise RuntimeError(f"MsiGetSummaryInformation failed: rc={rc}")

    assert h.value is not None
    return h.value


def get_int_property(h: int, pid: int) -> int | None:
    dt = wintypes.UINT()
    val = ctypes.c_int()
    rc = msi.MsiSummaryInfoGetPropertyW(
        h, pid, ctypes.byref(dt), ctypes.byref(val), None, None, None
    )

    if rc != 0 or dt.value != VT_I4:
        return None

    return val.value & 0xFFFFFFFF


def get_str_property(h: int, pid: int) -> str | None:
    dt = wintypes.UINT()
    buf = ctypes.create_unicode_buffer(4096)
    sz = wintypes.DWORD(4096)
    rc = msi.MsiSummaryInfoGetPropertyW(
        h, pid, ctypes.byref(dt), None, None, buf, ctypes.byref(sz)
    )

    if rc != 0 or dt.value != VT_LPSTR:
        return None

    return buf.value


def set_int_property(h: int, pid: int, val: int) -> None:
    rc = msi.MsiSummaryInfoSetPropertyW(h, pid, VT_I4, val, None, None)

    if rc != 0:
        raise RuntimeError(f"MsiSummaryInfoSetProperty(PID {pid}) failed: rc={rc}")


def persist(h: int) -> None:
    rc = msi.MsiSummaryInfoPersist(h)

    if rc != 0:
        raise RuntimeError(f"MsiSummaryInfoPersist failed: rc={rc}")


def close(h: int) -> None:
    msi.MsiCloseHandle(h)


def main() -> None:
    p = argparse.ArgumentParser(
        description="Patch an MST to be universal (applicable to any MSI)."
    )
    p.add_argument("input", help="Input MST file")
    p.add_argument("output", help="Output MST file")
    p.add_argument("-v", "--verbose", action="store_true")
    args = p.parse_args()

    inp = Path(args.input)
    out = Path(args.output)

    if not inp.exists():
        print(f"[!] Input not found: {inp}", file=sys.stderr)
        return

    h = open_summary(str(inp), 0)
    pid16 = get_int_property(h, PID_CHARCOUNT) or 0
    pid9 = get_str_property(h, PID_REVNUMBER) or ""
    close(h)

    old_vf = (pid16 >> 16) & 0xFFFF
    old_ec = pid16 & 0xFFFF

    print(f"[*] Input  : {inp}")
    print(f"    PID 16 : 0x{pid16:08X}")
    print(f"      validation_flags  = 0x{old_vf:04X}", end="")

    if old_vf == 0:
        print("  (already universal)")
    else:
        print("  (checks enabled)")

    print(f"      error_conditions  = 0x{old_ec:04X}", end="")

    if old_ec == 0x1F:
        print("  (all suppressed)")
    else:
        print()

    if args.verbose and pid9:
        print(f"    PID  9 : {pid9}")

    new_vf = 0
    new_ec = 0x1F
    new_pid16 = (new_vf << 16) | new_ec

    if inp.resolve() != out.resolve():
        shutil.copy2(inp, out)

    h = open_summary(str(out), 20)
    set_int_property(h, PID_CHARCOUNT, new_pid16)
    persist(h)
    close(h)

    h = open_summary(str(out), 0)
    verify = get_int_property(h, PID_CHARCOUNT) or 0
    close(h)

    if verify != new_pid16:
        print(
            f"[!] Verification failed: expected 0x{new_pid16:08X}, got 0x{verify:08X}"
        )
        return

    print(f"\n[+] Output : {out}")
    print(f"    PID 16 : 0x{new_pid16:08X}")
    print(f"      validation_flags  = 0x{new_vf:04X}  (universal)")
    print(f"      error_conditions  = 0x{new_ec:04X}  (all suppressed)")


if __name__ == "__main__":
    main()
