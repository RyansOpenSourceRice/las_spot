# DESIGN.md

> Audience: next maintainer re-deriving the architecture. Why, not what (`SPECIFICATION.md`).

## What this is

`las_spot` is the LAS core crate: uncompressed LAS 1.4 read/write in Ada/SPARK Silver. Compression lives in sibling `laz_spot`.

## Why this shape

- **One Alire crate per repo.** Follows Alire `ada_spark_workflow` layout: root crate + `tests/` sub-crate. Keeps LAS stable while LAZ iterates on its arithmetic coder.
- **Split LAS/LAZ now.** LAZ carries its own entropy coder and patent-adjacent history (LASzip lineage). Isolation keeps attribution, risk, and versioning clean. `laz_spot` will `with las_spot;`.
- **SPARK Silver first.** Binary parsing (headers, VLRs, point formats) is bounds-checkable without pointers. Silver proves data-flow/initialization before any functional proof work.
- **Apache-2.0.** Library default for corporate reuse.
- **Root overflow documented.** §29 soft budget is 8 files / 8 dirs. This repo exceeds it (Alire + GPR + CI + planning docs). Intentional: legibility over count.

## Skipped CI jobs

- `container` Trivy: no container image or Helm chart.
- `dynamic` Nyx: no network runtime. Revisit with a file-fuzz harness in `laz_spot`.
- `reliability` Plumbline: no LLM/agent code.

## Rejected

- Single `las+laz` monorepo: rejected, couples stable core to experimental coder.
- C++ LASzip binding: rejected for v1, clean-room Ada keeps SPARK provability.
- Long descriptive repo name: rejected, `las_spot` is Alire-idiomatic.
