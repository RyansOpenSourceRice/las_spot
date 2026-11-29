#!/usr/bin/env python3
"""Generate the deterministic fuzz seed corpus for las_spot.

Each seed is a tiny hand-structured .las file exercising one malformed
(or hostile) shape: truncation, lies about counts/offsets/lengths,
bad signatures, reserved-bit abuse, and plain garbage. Regenerate with:

    python3 fuzz/mkseeds.py

from the repo root. Stdlib only, no randomness (fixed LCG stream), so
output is byte-identical on every run. Seeds must stay tiny: the
pre-commit large-files hook guards the repo.
"""

import os
import struct

SEEDS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "seeds")


def header(**kw):
    h = bytearray(375)
    h[0:4] = b"LASF"
    struct.pack_into("<H", h, 4, kw.get("fsid", 1))
    struct.pack_into("<H", h, 6, kw.get("enc", 1))
    h[24] = 1
    h[25] = 4
    h[26:58] = b"mkseeds".ljust(32)
    h[58:90] = b"mkseeds".ljust(32)
    struct.pack_into("<H", h, 90, 1)
    struct.pack_into("<H", h, 92, 2026)
    struct.pack_into("<H", h, 94, 375)
    struct.pack_into("<I", h, 96, kw.get("offset", 375))
    struct.pack_into("<I", h, 100, kw.get("vlr_count", 0))
    h[104] = kw.get("fmt", 0)
    struct.pack_into("<H", h, 105, kw.get("reclen", 20))
    struct.pack_into("<I", h, 107, kw.get("legacy", 0))
    struct.pack_into("<Q", h, 227, 0)
    struct.pack_into("<Q", h, 235, kw.get("evlr_off", 0))
    struct.pack_into("<I", h, 243, kw.get("evlr_count", 0))
    struct.pack_into("<Q", h, 247, kw.get("count", 0))
    return bytes(h)


def vlr(user=b"LASF_Projection", rec=34735, length=0):
    v = bytearray(54)
    v[2:18] = user[:16].ljust(16, b"\0")
    struct.pack_into("<H", v, 18, rec)
    struct.pack_into("<H", v, 20, length)
    return bytes(v)


def evlr(user=b"LASF_Spec", rec=4, length=0):
    v = bytearray(60)
    v[2:18] = user[:16].ljust(16, b"\0")
    struct.pack_into("<H", v, 18, rec)
    struct.pack_into("<Q", v, 20, length)
    return bytes(v)


def lcg_stream(n, seed=42):
    x = seed
    out = bytearray()
    for _ in range(n):
        x = (1103515245 * x + 12345) & 0x7FFFFFFF
        out.append((x >> 16) & 0xFF)
    return bytes(out)


def main():
    os.makedirs(SEEDS, exist_ok=True)
    seeds = {
        # 0 bytes: nothing to parse.
        "empty.las": b"",
        # Shorter than the 375-byte public header.
        "short.las": bytes(100),
        # Bad magic.
        "bad_sig.las": b"XXXX" + bytes(371),
        # Claims a VLR; file ends 10 bytes into its header.
        "trunc_vlr.las": header(vlr_count=1, offset=429) + bytes(10),
        # Point count beyond any real file; no point block.
        "huge_count.las": header(count=2**64 - 1, legacy=0, offset=375),
        # Points start past end of file.
        "offset_past_eof.las": header(offset=10000),
        # VLR header promises 60000 payload bytes; file ends.
        "vlr_len_lie.las": header(vlr_count=1, offset=429)
        + vlr(length=60000),
        # EVLR length wraps the address space.
        "evlr_wrap.las": header(evlr_count=1, evlr_off=375)
        + evlr(length=2**64 - 1),
        # Zero record length with points claimed.
        "rec_len_zero.las": header(reclen=0, count=5, legacy=5),
        # Unknown point format.
        "format_99.las": header(fmt=99, reclen=20),
        # Mutually exclusive waveform-location bits both set.
        "wave_bits_both.las": header(enc=0b110),
        # Reserved Global Encoding bit set.
        "reserved_bits.las": header(enc=0x0020),
        # Deterministic pseudo-random garbage.
        "garbage.las": lcg_stream(512),
    }
    for name, data in seeds.items():
        with open(os.path.join(SEEDS, name), "wb") as f:
            f.write(data)
        print(f"{name}: {len(data)} bytes")


if __name__ == "__main__":
    main()
