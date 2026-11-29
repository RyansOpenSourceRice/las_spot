# Examples

Small command-line tools showing how to use `las_spot`. They are a
separate Alire crate (`las_spot_examples`) pinned to the library by
path, so the published library crate stays lean.

## Build

From the repo root:

```sh
eval "$(alr printenv)"
cd examples
alr build
```

Binaries land in `examples/bin/`:

- `las_info FILE.las` — header summary + validation verdict.
  Read-only; exit 0 on success, 2 when the file cannot be read.
- `las_validate FILE.las [...]` — one `VALID` / `INVALID` /
  `UNREADABLE` line per file. Exit 0 when every file is valid,
  1 when any file fails, 2 on missing arguments. Suitable for
  scripts and CI gates.

## Try them

```sh
./bin/las_info ../fuzz/seeds/huge_count.las
./bin/las_validate ../fuzz/seeds/*.las; echo "exit: $?"
```
