# Benchmarks

**English** | [العربية](ar/benchmarks.md)

A diff of two 4,000-line text files with 100 changed lines, release build, warm
page cache. The DP matrix for this pair is 4001 × 4001, about 16.0 million
cells.

- **Machine:** AMD Ryzen 7 7435HS (8 cores, 16 threads), 15 GiB RAM, Linux
  7.3.6-zen1-1-zen. Rust 1.100.0, release profile.
- **Input:** two files of 76 KiB and 77 KiB, generated once; every 40th line of
  the second file has one word appended.
- **Method:** `/usr/bin/time -f "%e s %M KB"` around one invocation, output
  discarded, three runs. Both tools exit 1 because the files differ.

| Tool | Time | Peak RSS |
|---|---|---|
| `hunkdiff` | 0.05 s | 65 MB |
| GNU `diff -u` | under 0.01 s | 4.7 MB |

The matrix alone is `4 bytes × 16.0 M = 64 MB`, which is the whole design: the DP
trades memory for a simple, provably optimal LCS. GNU diff uses a Myers
algorithm with much smaller memory. This is not a throughput claim for large
inputs, because the DP is `O(n·m)` by construction and stops at 67,108,864 cells.

To repeat it:

```sh
python3 - <<'PY'
lines = [f"line {i:05d} content" for i in range(4000)]
open("a.txt", "w").write("\n".join(lines) + "\n")
changed = list(lines)
for i in range(0, 4000, 40):
    changed[i] = changed[i] + " changed"
open("b.txt", "w").write("\n".join(changed) + "\n")
PY
/usr/bin/time -f "%e s %M KB" ./target/release/hunkdiff a.txt b.txt > /dev/null
/usr/bin/time -f "%e s %M KB" diff -u a.txt b.txt > /dev/null
```
