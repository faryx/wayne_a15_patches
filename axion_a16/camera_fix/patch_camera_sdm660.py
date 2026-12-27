#!/usr/bin/env python3
"""Idempotent binary patcher for Xiaomi Mi 6X (wayne) camera.sdm660.so.

Fixes private_handle_t::size (+0x34 -> +0x48) and offset (+0x38 -> +0x4c)
ABI mismatch against Android 16 QtiGrallocPriv.h across all 14 Thumb-2
instructions in QCamera3GrallocMemory / QCameraGrallocMemory /
QCameraGrallocVideoMemory.
"""

from pathlib import Path
import hashlib
import sys

ORIG_SHA256 = "5bf1c22f9bb69f308bd52146b58a797d462ef53d7716f372d0df9886916b4de9"
PATCHED_SHA256 = "120cdf271b33d802d5ba5ad9feb98fa6e4f102487465c3ab9902be988a5a5ec5"

PATCHES = [
    (0x0bc8d0, bytes.fromhex("d0e90d20"), bytes.fromhex("d0e91220")),
    (0x0bc8fc, bytes.fromhex("496b"),     bytes.fromhex("896c")),
    (0x0efe44, bytes.fromhex("496b"),     bytes.fromhex("896c")),
    (0x0efedc, bytes.fromhex("d1e90d31"), bytes.fromhex("d1e91231")),
    (0x0eff0e, bytes.fromhex("406b"),     bytes.fromhex("806c")),
    (0x0f0256, bytes.fromhex("496b"),     bytes.fromhex("896c")),
    (0x0f02ee, bytes.fromhex("d1e90d31"), bytes.fromhex("d1e91231")),
    (0x0f0320, bytes.fromhex("406b"),     bytes.fromhex("806c")),
    (0x0f077a, bytes.fromhex("496b"),     bytes.fromhex("896c")),
    (0x0f07c0, bytes.fromhex("d1e90d31"), bytes.fromhex("d1e91231")),
    (0x0f07f2, bytes.fromhex("406b"),     bytes.fromhex("806c")),
    (0x0f1204, bytes.fromhex("496b"),     bytes.fromhex("896c")),
    (0x0f1214, bytes.fromhex("d0e90d20"), bytes.fromhex("d0e91220")),
    (0x0f123e, bytes.fromhex("496b"),     bytes.fromhex("896c")),
]


def main() -> int:
    target = Path(
        sys.argv[1]
        if len(sys.argv) > 1
        else "vendor/xiaomi/wayne-common/proprietary/vendor/lib/hw/camera.sdm660.so"
    )
    if not target.is_file():
        print(f"ERROR: Target not found: {target}", file=sys.stderr)
        return 1

    raw = target.read_bytes()
    cur_sha = hashlib.sha256(raw).hexdigest()
    if cur_sha == PATCHED_SHA256:
        print(f"OK: {target} already patched ({PATCHED_SHA256})")
        return 0
    if cur_sha != ORIG_SHA256:
        print(f"ERROR: Unexpected SHA256 for {target}: {cur_sha}", file=sys.stderr)
        return 1

    buf = bytearray(raw)
    for off, old_b, new_b in PATCHES:
        got = bytes(buf[off:off + len(old_b)])
        if got != old_b:
            print(f"ERROR at 0x{off:x}: expected {old_b.hex()}, got {got.hex()}", file=sys.stderr)
            return 1
        buf[off:off + len(new_b)] = new_b

    out = bytes(buf)
    out_sha = hashlib.sha256(out).hexdigest()
    if out_sha != PATCHED_SHA256:
        print(f"ERROR: Post-patch SHA256 mismatch: {out_sha}", file=sys.stderr)
        return 1

    tmp = target.with_suffix(target.suffix + ".tmp")
    tmp.write_bytes(out)
    tmp.replace(target)
    print(f"PATCHED: {target} ({ORIG_SHA256[:12]} -> {PATCHED_SHA256[:12]})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
