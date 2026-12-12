<div align="center">

<p align="center"><img src="assets/brand/product.svg" alt="hunkdiff" width="64" height="64"></p>

# hunkdiff

```text
█   █ █   █ █   █ █   █ ████  █████ █████ █████
█   █ █   █ ██  █ █  █  █   █   █   █     █
█████ █   █ █ █ █ ███   █   █   █   ████  ████
█   █ █   █ █  ██ █  █  █   █   █   █     █
█   █  ███  █   █ █   █ ████  █████ █     █
```

**Zero-dependency, byte-preserving unified line diff in Rust.**

<p>
  <img alt="Rust 2021" src="https://img.shields.io/badge/RUST-2021-dea584?style=for-the-badge&logo=rust&logoColor=white&labelColor=05070a">
  <img alt="crates.io 0.1.2" src="https://img.shields.io/crates/v/hunkdiff?style=for-the-badge&labelColor=05070a&color=dea584">
  <img alt="Tests: 12 cargo + 1018 oracle cases" src="https://img.shields.io/badge/TESTS-12_CARGO_%2B_1018_ORACLE-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/hunkdiff/actions/workflows/ci.yml/badge.svg">
</p>

</div>

hunkdiff compares two files line by line and prints a unified diff. It works on
raw bytes, so input is never re-encoded, and it returns the status codes of
`diff -u`: 0 when the inputs are identical, 1 when they differ, 2 on error.
Scripts and CI checks can use it without parsing the output. The alignment is a
suffix dynamic-programming LCS with a fixed tie rule, so the same pair of files
produces the same hunks on every run and every platform.

<p align="center"><a href="README.ar.md">العربية</a> · <strong>English</strong></p>

## Install

From crates.io:

```sh
cargo install hunkdiff --locked
```

From source:

```sh
git clone https://github.com/Sifr-Dev/hunkdiff.git
cd hunkdiff
cargo build --release --locked
```

The binary from a source build is `target/release/hunkdiff`, and
`cargo install --path .` puts it on `PATH`. The crate and the command are both named `hunkdiff`. An AUR recipe and a
Nix expression live in `packaging/`; both build the published 0.1.2 crate.
Python 3 is only needed for the differential oracle.

## Run it

Two gateway configurations, fourteen lines each, with one worker count and one
connection limit changed:

```sh
printf 'listen = "0.0.0.0:8443"\nworkers = 4\nkeepalive_s = 75\ntimeout_ms = 30000\ntls_min = "1.2"\n\n[logging]\naccess_log = "/var/log/gateway/access.log"\nerror_log = "/var/log/gateway/error.log"\nformat = "text"\n\n[limits]\nmax_body = 1048576\nmax_connections = 512\n' > before.conf
printf 'listen = "0.0.0.0:8443"\nworkers = 16\nkeepalive_s = 75\ntimeout_ms = 30000\ntls_min = "1.2"\n\n[logging]\naccess_log = "/var/log/gateway/access.log"\nerror_log = "/var/log/gateway/error.log"\nformat = "text"\n\n[limits]\nmax_body = 1048576\nmax_connections = 1024\n' > after.conf
```

```console
$ hunkdiff before.conf after.conf; echo $?
@@ -1,5 +1,5 @@
 listen = "0.0.0.0:8443"
-workers = 4
+workers = 16
 keepalive_s = 75
 timeout_ms = 30000
 tls_min = "1.2"
@@ -11,4 +11,4 @@
 
 [limits]
 max_body = 1048576
-max_connections = 512
+max_connections = 1024
1

$ hunkdiff before.conf before.conf; echo $?
0

$ hunkdiff before.conf missing.conf; echo $?
hunkdiff: cannot read missing.conf: No such file or directory (os error 2)
2
```

The output has no `---`/`+++` headers, because hunkdiff diffs content and not
paths. Standard input is read with `-`, and `hunkdiff - -` compares that stream
with itself.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | The inputs are identical |
| 1 | They differ |
| 2 | Error, such as an unreadable file or inputs above the matrix cap |

## How it behaves

- Lines are split on LF only. A CRLF file keeps its `\r` and compares it as part
  of the line.
- Invalid UTF-8 and NUL bytes pass through unchanged.
- Output uses three context lines. Changes with up to six common lines between
  them merge into one hunk; seven or more split.
- When two alignments are equally short it always picks the same one, deletions
  first, on every run and every platform. In some repeated-line cases this
  differs from GNU diff, and both are valid minimum-edit diffs.
- Paths that are not valid UTF-8 are handled as raw OS strings. On macOS the
  filesystem may reject creating such names, and the diagnostic uses a
  replacement character.

The full policy is in [docs/verification.md](docs/verification.md).

## Limits

- Time and memory grow with the product of the two line counts. The matrix is
  capped at 67,108,864 cells (256 MiB); above that it exits 2 instead of
  switching to another algorithm.
- Whole files are read into memory. There is no streaming mode.

## What it does not do

- No `--stat`, `-U<n>` or `--ignore-space-change`.
- No binary detection, so there is no "Binary files differ" message.
- No word diff and no side-by-side output.
- It does not apply patches.
- No linear-space path for inputs above the matrix cap.

## Testing

```sh
cargo fmt --check
cargo test --locked
cargo clippy --locked --all-targets -- -D warnings
python3 tests/differential.py target/debug/hunkdiff --cases 1000 --seed 20261120
```

```console
$ cargo test --locked
running 6 tests
test result: ok. 6 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
running 6 tests
test result: ok. 6 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out

$ python3 tests/differential.py target/debug/hunkdiff --cases 1000 --seed 20261120
PASS: 1018 cases (1000 random, seed 20261120); 182 uniquely aligned; GNU semantic checks 1018, exact hunk-body matches 900; each output validated twice
```

12 Cargo tests run on Ubuntu, macOS and Windows. The differential job compares
1,018 cases with GNU `diff -u` and an independent Python model on Ubuntu, and
validates each output twice. The gap between 1,018 semantic matches and 900
exact hunk-body matches is the documented tie policy, not a failure.

## Documentation

- [docs/architecture.md](docs/architecture.md): pipeline, data structures and
  the resource limit.
- [docs/verification.md](docs/verification.md): compatibility policy, corpus
  and assertions.
- [docs/benchmarks.md](docs/benchmarks.md): timings and peak memory against GNU
  diff.
- [docs/ar/](docs/ar/): the same documents in Arabic.
- [CHANGELOG.md](CHANGELOG.md): user-visible changes between releases.

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/hunkdiff/">hunkdiff</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## License

MIT, see [LICENSE](LICENSE). Copyright (c) 2026 Mohamed Salahy.
