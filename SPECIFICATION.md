# SPECIFICATION.md

> Audience: reviewer, tester, downstream user. What the contract is, not why.

## Scope

LAS 1.4 (ASPRS R15) core, uncompressed:

- Public header block read/write, VLR/EVLR passthrough.
- Point Data Record Formats 0-10, including Extra Bytes VLRs.
- LAS 1.4 Domain Profile passthrough (no validation of profile semantics in v0.1).

Out of scope: LAZ compression (see `laz_spot`), reprojection, rendering.

## Contracts

- All public packages `SPARK_Mode => On`.
- Malformed input returns typed errors, never raises unhandled exceptions across the API boundary.
- Byte layout matches LAS 1.4-R15 little-endian structs. Round-trip `read->write` is bit-identical for supported formats.
- `gnatprove --mode=silver` clean. AUnit + E2E vector tests on every change.

## Versioning

SemVer. Any wire-format behavior change is minor/major with `CHANGELOG.md` entry.
