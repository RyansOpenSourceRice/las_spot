# Changelog

All notable changes follow [Keep a Changelog](https://keepachangelog.com/) (`Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`). Updated as part of the change.

## [Unreleased]

### Added
- Repo bootstrap: `alire.toml`, `las_spot.gpr`, `src/` stub, planning docs, CI skeleton.
- `GOVERNANCE.md` with open maintainership and succession.
- `CITATION.cff` with full author name by operator direction.
- Phase 1 LAS core: `Las_Spot.Types` LE codecs, `Las_Spot.Header`
  375-byte parse/serialize/validate, `Las_Spot.Point_Format_0`,
  `Las_Spot.IO` file boundary (SPARK off, parsers SPARK on).
- `tests/` AUnit sub-crate (path-linked, lockfiled): 5 tests —
  signature, bad-signature reject, header round-trip, point-0
  round-trip + bit fields, E2E file write/read. All passing.
- Toolchain notes: GNAT 16.1.0 + GPRbuild via `alr printenv`;
  `gnatprove` absent on this box — Silver proof runs in CI/future.
  Root crate carries no test deps; `config/` + `alire/` deployment
  dirs gitignored, lockfiles kept.
- `check.sh`: one-command local verify (lib build + tests build +
  AUnit/E2E run), also used by the CI `test` job. CI installs Alire
  via `setup-alire` and selects the toolchain non-interactively.
- Slice 2 point formats: PDRF 1/2/3 (GPS-time, RGB, both — composed
  on Format 0) and PDRF 6/7/8 (LAS 1.4 layouts with 4-bit returns,
  channel/flag nibbles, 16-bit scan angle, color, NIR). New
   `Point_Tests` suite + `All_Suites` combiner; 10/10 passing.
   PDRF 4/5/9/10 waveform formats landed in Slice 5.
- Slice 3 VLR/EVLR + point reader: `Types` user-ID/description
  helpers, `Las_Spot.Vlr` (54-byte, known LASF IDs, offset math),
  `Las_Spot.Evlr` (60-byte, 64-bit lengths), `IO` raw R/W, VLR/EVLR
  chain walking, header-geometry point reader/writer.
  New `Vlr_Tests` incl. full-layout E2E (header + 2 VLRs + payload +
  2 points, 13/13 passing). `Stream_IO` Append_File covers in-place
  writes after `Set_Index`.
- Slice 4 GeoTIFF payloads: `Las_Spot.Geo_Tiff` zero-copy views
  (key directory with truncation guard, doubles, pipe-separated
  ASCII), `IO.Read_Vlr_Data`, E2E upgraded to a real key directory
  payload. 15/15 passing, warning-free.
- Slice 5 waveforms + validation + streaming: `Types` F32 codecs,
  `Las_Spot.Wave_Packet` (29-byte descriptor shared by PDRF 4/5 and
  9/10) plus `Point_Format_4/5/9/10` (57/63/59/67 bytes; field tables
  per LAZ 1.4 R1 App. A). New `Las_Spot.Validate` (version, header,
  offset, format, length, legacy-vs-64-bit counts, point fit,
  waveform/EVLR offsets) with `IO.Validate_File` refining VLR/EVLR
  chain geometry and scanning the `laszip encoded`/22204 LAZ marker
  (detection only — decoding lives in `laz_spot`). New streaming
  reads: `Read_Points_Raw` (whole-point chunks), `Read_Vlr_Data_Chunk`
  / `Read_Evlr_Data_Chunk` (payload slices for gigabyte EVLRs),
  `File_Size`, `Points_That_Fit`. New `Validate_Tests` (valid file,
   wire sizes, legacy/offset/fit negatives, LAZ compressors 2 and 0,
   point + EVLR streaming reassembly). 25/25 passing, warning-free.
- Slice 6 Extra Bytes: `Las_Spot.Extra_Bytes` (192-byte descriptors
  per LAS 1.4-R15 section 4.3: data-type table, option bits,
  scale/offset/no-data/min/max, undocumented-type byte counts).
  `Validate_File` sums described bytes across record-4 VLRs and
   trips `Extra_Ok` on proven over-description. 27/27 passing,
   warning-free.
- Slice 7 WKT + fuzz: `Las_Spot.Wkt` (LASF_Projection 2111/2112
  payload text, upper-cased keyword, quote-aware bracket balance,
  known WKT 1/WKT 2 CRS roots; R15 section 3.2). `Validate` gains
  `Encoding_Ok` (reserved bits clear, waveform bits exclusive) and
  `Crs_Ok` (single-WKT rule, PDRF 6-10 require the WKT bit, set bit
  promises one WKT record). New `fuzz/` corpus: deterministic
  `mkseeds.py` + 13 malformed seeds + `Fuzz_Tests` no-raise harness.
  30/30 passing, warning-free.
- Slice 8 examples: `examples/` crate (`las_spot_examples`, path-pinned)
  with `las_info` (header summary + verdict) and `las_validate`
  (exit-code gate: VALID / INVALID / UNSUPPORTED / UNREADABLE).
  `check.sh` builds examples and smoke-runs `las_info`.
- Fixed: EVLR length guards compared in an order that wrapped on
  lengths near 2**64-1; `evlr_wrap.las` now correctly fails the
  chain check instead of validating.
- Hardened gates: betterleaks rev fixed (`v1.3.2` never existed;
  now `v1.8.0`, verified passing), codespell ignores Alire's
  `fulfilment` spelling, `*.pdf` gitignored so reference specs
  (LAS/LAZ PDFs, kept beside the checkout) can never be committed.

### Fixed
- `alire.toml` manifest validity: description <= 72 chars, email on
  maintainers, dropped invalid `tag` key.
- README: no Alire index claims — crate is unpublished. Install is
  local-checkout + path pin; Alire publish stays a ROADMAP goal.
