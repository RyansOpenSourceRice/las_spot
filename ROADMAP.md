# Roadmap

Living direction doc. Updated as part of the change that shifts direction.

## Now (las_spot v0.1)

- LAS 1.4 header + PDRF 0-10 read/write, SPARK Silver, AUnit + E2E vectors.
- PDRF 4/5/9/10 waveform packets (field tables: LAZ 1.4 R1 App. A).
- `Validate`: whole-file structural check (counts, geometry, chains).
- Extra Bytes VLR decoding (LASF_Spec / 4) + mismatch invalidation.
- Streaming reads: multi-point chunks, VLR/EVLR payload slices.
- LAZ-marker detection (`laszip encoded`/22204 + compressor); no decoding.
- WKT payload views (LASF_Projection 2111/2112) + CRS coherence
  validation (single-WKT rule, PDRF 6-10 require the WKT bit).
- Fuzz corpus (`fuzz/seeds`, 13 malformed shapes) + no-raise harness.
- Example tools (`examples/`: `las_info`, `las_validate`).
- Alire publish-ready metadata, tagged `v0.1.0`.

## Next

- `laz_spot` sibling: LAZ 1.4 chunk/layer decode on top of `las_spot`, per OGC 24-070r1.
  Item layouts + chunk-table format already captured from LAZ 1.4 R1.

## Non-goals

- No LAZ code in this repo.
- No reprojection, tiling, or viewer.
- No premium tier.
