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

### Fixed
- `alire.toml` manifest validity: description <= 72 chars, email on
  maintainers, dropped invalid `tag` key.
- README: no Alire index claims — crate is unpublished. Install is
  local-checkout + path pin; Alire publish stays a ROADMAP goal.
