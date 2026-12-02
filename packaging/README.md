# Packaging

Source recipes for hunkdiff 0.1.1. Both build the published crate, so the
binary, tests and licence come from the same artifact that `cargo install`
uses.

| Item | Value |
|---|---|
| Crate tarball | `https://static.crates.io/crates/hunkdiff/hunkdiff-0.1.1.crate` |
| SHA256 | `d040f8d0ee3e067b6982da5b9c4b94511e0d779817158a819872fcd53372d7ef` |
| SRI hash of the unpacked tree | `sha256-gHrLtub0haylG5MlZDOGD+HpDkIRPyfbaoWHw1IJdEA=` |
| Archive root | `hunkdiff-0.1.1` |

Layout:

```
packaging/
  README.md
  aur/PKGBUILD
  aur/.SRCINFO
  nix/default.nix
```

## AUR

`aur/PKGBUILD` builds from the crates.io tarball, runs the Cargo tests and
`tests/differential.py`, and installs `/usr/bin/hunkdiff` plus the MIT licence.
It has no runtime dependencies and covers `x86_64` and `aarch64`. The
`sha256sums` entry above is the checksum of the tarball.

From `packaging/aur`:

```sh
makepkg --printsrcinfo > .SRCINFO
makepkg -f
makepkg -si
```

`makepkg --printsrcinfo` must match `aur/.SRCINFO` after any PKGBUILD edit.

## Nix

`nix/default.nix` uses `fetchCrate` and the `callPackage` form used by
`pkgs/by-name`. The `src.hash` is the recursive hash of the unpacked crate, and
the `cargoHash` covers the vendored dependency tree. The crate has no
dependencies, so that tree is empty.

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./packaging/nix/default.nix {}'
./result/bin/hunkdiff a.txt b.txt
```

## Releasing a new version

1. Tag `vX.Y.Z` and publish the crate to crates.io.
2. Download the published `.crate` and run `sha256sum` on it.
3. In `aur/PKGBUILD`, update `pkgver` and `sha256sums`, then regenerate
   `aur/.SRCINFO` with `makepkg --printsrcinfo`.
4. In `nix/default.nix`, update `version` and both hashes. Recompute them from
   the new crate; do not carry them forward.
5. Build both recipes before publishing.
