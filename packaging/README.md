# Packaging

Source recipes for hunkdiff 0.1.2. Both build the published crate, so the
binary, tests and licence come from the same artifact that `cargo install`
uses.

| Item | Value |
|---|---|
| Crate tarball | `https://static.crates.io/crates/hunkdiff/hunkdiff-0.1.2.crate` |
| SHA256 | `6329de3a0fd52e63e6ca171e4542533147f9c0cfdf03e03317b1415d041d0680` |
| SRI hash of the unpacked tree | `sha256-apNjo+9rfBq6GJFGI/Ro3zl2Plwz/8XhgFcoUo1z7vU=` |
| Archive root | `hunkdiff-0.1.2` |

The hashes above come from the local `cargo package` archive; re-check them
against the crates.io copy immediately after publishing, because the registry is
the authority.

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
dependencies, so that tree holds only `Cargo.lock`.

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./packaging/nix/default.nix {}'
./result/bin/hunkdiff a.txt b.txt
```

## Releasing a new version

1. Tag `vX.Y.Z` and publish the crate to crates.io.
2. Download the published `.crate` and run `sha256sum` on it.
3. In `aur/PKGBUILD`, update `pkgver` and `sha256sums`, then regenerate
   `aur/.SRCINFO` with `makepkg --printsrcinfo`.
4. In `nix/default.nix`, update `version`, `src.hash` and `cargoHash`. Recompute
   them from the new crate; do not carry them forward.
5. Compare both recipes against the published archive before releasing.
