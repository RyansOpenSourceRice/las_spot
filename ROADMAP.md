# Roadmap

Living direction doc. Updated as part of the change that shifts direction.

## Now (las_spot v0.1)

- LAS 1.4 header + PDRF 0-10 read/write, SPARK Silver, AUnit + E2E vectors.
- Alire publish-ready metadata, tagged `v0.1.0`.

## Next

- `laz_spot` sibling: LAZ 1.4 chunk/layer decode on top of `las_spot`, per OGC 24-070r1.
- Fuzz corpus for malformed `.las`.

## Non-goals

- No LAZ code in this repo.
- No reprojection, tiling, or viewer.
- No premium tier.
