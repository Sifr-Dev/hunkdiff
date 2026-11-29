<div align="center">

<img src="assets/banner.svg" alt="hunkdiff — byte-preserving line diff" width="100%">

# hunkdiff

**Zero-dependency, byte-preserving unified line diff in Rust.**

<p>
  <img alt="Rust 2021" src="https://img.shields.io/badge/RUST-2021-dea584?style=for-the-badge&logo=rust&logoColor=white&labelColor=05070a">
  <img alt="Build: Cargo" src="https://img.shields.io/badge/BUILD-CARGO-c8cdd7?style=for-the-badge&labelColor=05070a">
  <img alt="Tests: 12 cargo + 1018 oracle cases" src="https://img.shields.io/badge/TESTS-12_CARGO_%2B_1018_ORACLE-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/hunkdiff/actions/workflows/ci.yml/badge.svg">
</p>

</div>

> hunkdiff prints unified hunks you can apply, over bytes
> you never had to decode, and tells you which of its own choices are policy
> rather than luck.

<p align="center"><a href="README.ar.md">العربية</a> · <strong>English</strong></p>

## What it is

This is a line-oriented diff with a fixed, documented policy. It splits
input on LF only, compares raw byte lines, computes a minimum-edit LCS alignment
with deletion-first tie-breaking, and emits unified hunks with three context
lines. Exit status is `0` for identical input, `1` for differences and `2` for
an error, so it can replace `diff -u` in scripts that only check status.

The crate and binary are both named `hunkdiff`.

## Current capabilities

- **Byte-preserving diff** — LF-delimited lines, no encoding conversion, no CR
  stripping, invalid UTF-8 and NUL bytes pass through unchanged (`read_lines`,
  `write_unified`, `src/main.rs`).
- **Deterministic LCS alignment** — suffix DP matrix with deletion-first ties, so
  repeated identical lines align the same way on every run and every platform
  (`compute_ops`; unit test `equal_lcs_choices_delete_first`).
- **GNU-style unified hunks** — `@@ -a,b +c,d @@`, three context lines, merge at
  six common lines and split at seven, `\ No newline at end of file` markers, no
  file/timestamp headers (`split_hunks`, `write_unified`; test
  `hunk_context_merges_at_six_and_splits_at_seven`).
- **Bounded allocation** — checked arithmetic before allocating the DP matrix; at
  most 67,108,864 cells (256 MiB) and a clean error above that (`checked_dp_cells`,
  `docs/architecture.md`).
- **stdin support** — `-` reads standard input once; `- -` compares that stream
  with itself, matching `diff - -` (`run`, `src/main.rs`).
- **Exit-code contract** — 0 identical, 1 different, 2 error (`main`).
- **12 Cargo tests** (6 unit, 6 process-level CLI in `tests/cli.rs`).
- **Independent oracle** — `tests/differential.py` reimplements the documented
  policy, validates every output structurally and twice per case, checks optimal
  LCS length and reconstruction, and compares against GNU `diff -u`
  (`docs/verification.md`).
- **Three-OS CI** — `cargo fmt --check`, `cargo test`, `cargo clippy -D warnings`
  on Ubuntu, macOS and Windows, plus the Python differential job on Ubuntu.
- **Arch package recipe** — `packaging/arch/PKGBUILD`.

## Quick start

```sh
git clone https://github.com/Sifr-Dev/hunkdiff.git
cd hunkdiff
cargo build --release
./target/release/hunkdiff a.txt b.txt
cat b.txt | ./target/release/hunkdiff a.txt -
```

```console
$ hunkdiff old.txt new.txt
@@ -1,3 +1,3 @@
 same
-old
+new
 end
$ hunkdiff same.txt same.txt; echo $?
0
```

## Verification

```sh
cargo build --release --locked
cargo test --locked
cargo clippy --locked --all-targets -- -D warnings
cargo fmt --check
python3 tests/differential.py target/debug/hunkdiff --cases 1000 --seed 20261120
```

Observed on this machine (2026-11-28; Rust 1.100.0, Python 3.14.10, AMD Ryzen 7
7435HS, Linux 7.3.4):

```text
running 6 tests (unit)  ... 6 passed; 0 failed
running 6 tests (cli)   ... 6 passed; 0 failed
PASS: 1018 cases (1000 random, seed 20261120); 182 uniquely aligned;
      GNU semantic checks 1018, exact hunk-body matches 900;
      each output validated twice
```

The gap between 1018 semantic matches and 900 exact hunk-body matches is
expected: both outputs are valid minimum-edit alignments, but ambiguous
repeated-line cases can choose different (equally short) hunks than GNU diff.
`docs/verification.md` records the policy and the earlier runs;
`docs/architecture.md` documents the pipeline and resource limits.

## Architecture

| Path | Responsibility |
|---|---|
| `src/main.rs` | Line splitting, DP matrix, op computation, hunk splitting, unified writer, CLI |
| `tests/cli.rs` | Process-level behaviour: stdin, exit codes, errors, no-newline markers |
| `tests/differential.py` | Independent Python oracle and GNU `diff` comparison |
| `docs/architecture.md` | Pipeline and memory limits |
| `docs/verification.md` | Verification policy and recorded results |
| `packaging/arch/` | Arch Linux PKGBUILD |

## Benchmarks

Two 4,000-line files (112 KiB each), 100 changed lines evenly spaced, release
build, warm page cache.

- **Hardware:** AMD Ryzen 7 7435HS (8C/16T), 15 GiB RAM, Linux 7.3.4-zen2 x86_64.
- **Workload:** one diff of the pair; the DP matrix is 4001 × 4001 = 16.0 M cells.
- **Methodology:** `/usr/bin/time -f "%e s %M KB"`, three runs, best time
  reported; output discarded.

| Tool | Time | Peak RSS |
|---|---|---|
| `hunkdiff` | 0.03 s | 65 MB |
| GNU `diff -u` | < 0.01 s | 4.7 MB |

The matrix alone accounts for `4 × 16.0 M = 64 MB`, which is the design: the DP
trades memory for a simple, provably optimal LCS. GNU diff uses a different
(Myers) algorithm with much smaller memory. This is not a throughput claim for
large inputs — the DP is `O(n·m)` by construction and capped at 64 Mi cells.

## Limitations

- `O(n·m)` time and memory; large unrelated files hit the 64 Mi-cell cap and exit
  with status 2 rather than falling back to another algorithm.
- No binary detection, no `--ignore-*` options, no side-by-side or word diff, no
  file/timestamp headers, no patch application.
- Line splitting is LF-only; a CRLF file keeps its `\r` bytes and compares them
  literally.
- Tie-breaking is deterministic but not byte-identical to GNU diff in ambiguous
  repeated-line cases (900/1018 exact matches in the current oracle run).
- Whole inputs are read into memory; there is no streaming mode and no separate
  input-size limit.
- Packaged artifacts under `packaging/arch/` include a source snapshot from
  0.1.1 and are not regenerated by CI.

## Roadmap (NOT IMPLEMENTED)

- `--stat`, `-U<n>` and `--ignore-space-change` options.
- A linear-space (Hirschberg/Myers) path for inputs above the DP cap.
- Binary detection with a “Binary files differ” report.
- Word-level diff mode.
- Regenerating the Arch package from the current tree.
- Side-by-side output.

## License

MIT. See [LICENSE](LICENSE).

---

<p align="center">
  <img src="assets/negative-mark.svg" alt="Negative mark" width="40" height="40"><br>
  Part of the <strong>Negative</strong> portfolio · <a href="README.ar.md">العربية</a>
</p>
