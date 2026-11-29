# SPECIFICATION.md

> Audience: reviewer, tester, downstream user. What the contract is, not why.

## Scope

LAS 1.4 (ASPRS R15) core, uncompressed:

- Public header block read/write, VLR/EVLR passthrough.
- Point Data Record Formats 0-10, including Extra Bytes VLRs.
- Extra Bytes descriptors decoded (LASF_Spec / 4): type table,
  option bits, scale/offset/no-data/min/max; a VLR describing more
  bytes than points carry fails validation (R15 section 4.3).
- Waveform packets (PDRF 4/5/9/10, 29 bytes) per LAZ 1.4 R1 App. A.
- LAS 1.4 Domain Profile passthrough (no validation of profile semantics in v0.1).

References: ASPRS LAS 1.4-R15; LAZ Specification 1.4 R1 (rapidlasso,
https://downloads.rapidlasso.de/doc/LAZ_Specification_1.4_R1.pdf)
for wave-packet tables and the LAZ Special VLR layout.

Out of scope: LAZ compression (see `laz_spot`), reprojection, rendering.

## Contracts

- All public packages `SPARK_Mode => On`.
- Malformed input returns typed errors, never raises unhandled exceptions across the API boundary.
- Byte layout matches LAS 1.4-R15 little-endian structs. Round-trip `read->write` is bit-identical for supported formats.
- `gnatprove --mode=silver` clean. AUnit + E2E vector tests on every change.
- Validation: `IO.Validate_File` runs the full structural check; the
  verdict is `Validate.Is_Valid`, not the Boolean return (which only
  signals that validation ran). Raw point access requires
  `Validate.Points_Readable`.
- LAZ detection only: a `laszip encoded` / 22204 VLR marks compressed
  point data. This crate reports the marker + compressor value and
  refuses raw point reads (except compressor 0, plain LAS). All
  decoding lives in `laz_spot`.
- Tolerant reader: VLR payloads may end before `Offset_To_Points`
  (gap bytes allowed); anything exceeding it fails validation.
- Streaming: `Read_Points_Raw` returns whole points (`Got` count, 0 at
  clean EOF); `Read_Vlr_Data_Chunk` / `Read_Evlr_Data_Chunk` return
  payload slices (`Got` bytes, 0 at clean EOF). Each call opens the
  file once; prefer buffers >= 1 MiB for large scans.

## Versioning

SemVer. Any wire-format behavior change is minor/major with `CHANGELOG.md` entry.
