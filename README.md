# las_spot

[![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat-square)](LICENSE)
[![Alire](https://img.shields.io/badge/alire-las__spot-teal?style=flat-square)](https://alire.ada.dev)
[![SPARK](https://img.shields.io/badge/SPARK-Silver-green?style=flat-square)](SPECIFICATION.md)
[![CI](https://img.shields.io/badge/CI-pre--commit%20%7C%20test%20%7C%20OpenGrep-orange?style=flat-square)](.github/workflows/ci.yml)

Independent Ada/SPARK library for reading/writing point-cloud data compatible with the publicly available LAS 1.4 format (ASPRS LAS 1.4-R15).

Scope is LAS core only: header, VLR/EVLR, point formats 0-10, Extra Bytes. LAZ compression lives in the sibling `laz_spot` crate which depends on this one.

Unofficial implementation. No affiliation with, endorsement by, or ownership claim over the Ada language stewards, AdaCore, ASPRS, OGC, or LAStools/rapidlasso/LASzip authors.

## Install

```sh
alr with las_spot;
```

## Minimal example

```ada
with Las_Spot; -- SPARK_Mode => On, Silver level
```

Full contract in `SPECIFICATION.md`. Design rationale in `DESIGN.md`.
