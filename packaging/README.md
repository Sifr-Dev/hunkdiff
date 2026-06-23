# Packaging

Source recipes for hunkdiff 0.1.1. Both build from the `v0.1.1` tag tarball.

| Item | Value |
|---|---|
| Release tarball | `https://github.com/Sifr-Dev/hunkdiff/archive/refs/tags/v0.1.1.tar.gz` |
| SHA256 | `3315f9c270c173486af8fa87fd7ae181b7d45dcb3e718af4375ce3448ea9f164` |
| Archive root | `hunkdiff-0.1.1` |

The crate is also published on crates.io as `hunkdiff` 0.1.1; the AUR recipe
uses the GitHub tag so the test harness in `tests/` is part of the source.

## AUR

Files: `aur/PKGBUILD`, `aur/.SRCINFO`. The recipe builds with cargo, runs the
Rust tests plus `tests/differential.py` against the release binary, and installs
`/usr/bin/hunkdiff` and the MIT licence. It has no runtime dependencies and
covers `x86_64` and `aarch64`.

From `packaging/aur`:

```
makepkg --printsrcinfo > .SRCINFO   # after any PKGBUILD edit
makepkg -f                          # build
makepkg -si                         # build and install
```

## Nix

File: `nix/default.nix`, in the `callPackage` form used by `pkgs/by-name`:

```
nix-build -E 'with import <nixpkgs> {}; callPackage ./packaging/nix/default.nix {}'
./result/bin/hunkdiff a.txt b.txt
```

`src.hash` is the recursive Nix hash of the unpacked tag tree.
`cargoHash = "sha256-Nggx0J7WgwOx7TXo/mcB2gM8/fVsYNFOYDk4DNZWUuw="` covers the
vendored crates; the crate has no dependencies, so it is the hash of an empty
vendor tree and changes only if a dependency is added. The expression was built
with Nix 2.36.0 against `nixos-unstable` on 2025-07-10.

## Releasing a new version

1. Tag `vX.Y.Z` and publish the GitHub release.
2. Run `sha256sum` on the tag tarball.
3. In `aur/PKGBUILD`, update `pkgver` and `sha256sums`, then regenerate
   `aur/.SRCINFO` with `makepkg --printsrcinfo`.
4. In `nix/default.nix`, update `version`, `src.hash` (recursive tree hash) and
   `cargoHash` (vendor hash). Recompute both; do not carry them forward.
5. Build both recipes before publishing.
