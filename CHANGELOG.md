# Changelog

## 0.1.2

- The crate ships the current `README.md`, `README.ar.md` and `docs/`
  (architecture, verification, benchmarks). The 0.1.1 archive carried the older
  documentation.
- Removed `assets/negative-mark.svg`, the retired identity mark, from the
  packaged sources. `assets/mark.svg` is the only mark that ships.
- `packaging/` is no longer part of the crate archive. The AUR and Nix recipes
  live in the repository and build the published crate.
- Diff output, command-line options and exit codes are unchanged from 0.1.1.
