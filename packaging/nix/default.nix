{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hunkdiff";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "Sifr-Dev";
    repo = "hunkdiff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/t7V52CPO6GW2whOAguXkGevfQ0j924mlfN2/vGn974=";
  };

  # The crate has no dependencies, so the vendored tree is empty.
  cargoHash = "sha256-Nggx0J7WgwOx7TXo/mcB2gM8/fVsYNFOYDk4DNZWUuw=";

  meta = {
    description = "Zero-dependency byte-preserving unified line diff";
    homepage = "https://github.com/Sifr-Dev/hunkdiff";
    license = lib.licenses.mit;
    mainProgram = "hunkdiff";
    maintainers = with lib.maintainers; [ ];
    platforms = lib.platforms.unix;
  };
})
