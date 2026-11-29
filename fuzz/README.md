# Fuzz corpus

Malformed-`.las` seeds that pin the no-raise contract: every public
reader must answer `True`/`False`, never let an exception escape.
`Fuzz_Tests.Check_Corpus_Safe` (in `tests/`) runs every seed through
`Read_Header`, `Validate_File`, and the point/VLR/EVLR readers plus
the streaming chunk readers. Survival is the assertion; AUnit reports
any escaping exception as an unexpected error.

## Layout

- `mkseeds.py` — deterministic generator (stdlib only, fixed LCG
  stream). Regenerate from the repo root with `python3 fuzz/mkseeds.py`.
- `seeds/*.las` — the committed corpus. Keep every seed tiny (the
  `check-added-large-files` hook guards the repo).

## Seeds

| File | Shape exercised |
|---|---|
| `empty.las` | Zero bytes |
| `short.las` | Truncated inside the public header |
| `bad_sig.las` | Wrong magic |
| `trunc_vlr.las` | File ends inside a VLR header |
| `huge_count.las` | Point count of 2**64 - 1, no point block |
| `offset_past_eof.las` | Points start past end of file |
| `vlr_len_lie.las` | VLR promises 60000 payload bytes, file ends |
| `evlr_wrap.las` | EVLR length wraps the address space |
| `rec_len_zero.las` | Zero record length with points claimed |
| `format_99.las` | Unknown point format |
| `wave_bits_both.las` | Mutually exclusive waveform bits both set |
| `reserved_bits.las` | Reserved Global Encoding bit set |
| `garbage.las` | Deterministic pseudo-random bytes |

## Adding seeds

Prefer extending `mkseeds.py` (keeps provenance explicit), then
re-run it and commit the new file. Hand-built files are acceptable
for shapes the generator cannot express; note the shape in the table
above and keep the file under 1 KiB.
