# las_spot

[![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat-square)](LICENSE)
[![SPARK](https://img.shields.io/badge/SPARK-Silver-green?style=flat-square)](SPECIFICATION.md)
[![CI](https://img.shields.io/badge/CI-pre--commit%20%7C%20test%20%7C%20OpenGrep-orange?style=flat-square)](.github/workflows/ci.yml)

Independent Ada/SPARK library for reading/writing point-cloud data compatible with the publicly available LAS 1.4 format (ASPRS LAS 1.4-R15).

Scope is LAS core only: header, VLR/EVLR, point formats 0-10, Extra Bytes. LAZ compression lives in the sibling `laz_spot` crate which depends on this one.

Unofficial implementation. No affiliation with, endorsement by, or ownership claim over the Ada language stewards, AdaCore, ASPRS, OGC, or LAStools/rapidlasso/LASzip authors.

## Install

Not yet published to the Alire index. Use from a local checkout:

```sh
git clone https://github.com/RyansOpenSourceRice/las_spot.git
cd las_spot
eval "$(alr printenv)"   # picks up the Alire-provided GNAT/GPRbuild
alr build
```

As a path dependency of your own crate, pin it locally:

```sh
alr pin las_spot --use=/path/to/las_spot
```

Alire publication (`alr publish`) is the end goal, tracked in `ROADMAP.md`;
the `alire.toml` at the root is already index-ready.

## Minimal example

```ada
with Las_Spot; -- SPARK_Mode => On, Silver level
```

Full contract in `SPECIFICATION.md`. Design rationale in `DESIGN.md`.

## Development

Prerequisites: [Alire](https://alire.ada.dev) with a GNAT + GPRbuild
toolchain (`alr toolchain --select`). Then one command does everything
the CI `test` job does:

```sh
./check.sh   # library build + tests build + AUnit/E2E run
```

Step by step, if you prefer:

```sh
eval "$(alr printenv)"   # expose the toolchain in this shell
alr build                # library, warning-free under -gnatwa
cd tests
alr pin las_spot --use=..  # one time: link the parent crate
alr build && ./bin/runner  # AUnit + E2E suite
```
