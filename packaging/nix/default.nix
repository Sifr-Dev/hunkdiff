{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hunkdiff";
  version = "0.1.1";

  src = fetchCrate {
    pname = "hunkdiff";
    version = finalAttrs.version;
    hash = "sha256-gHrLtub0haylG5MlZDOGD+HpDkIRPyfbaoWHw1IJdEA=";
  };

  # The crate has no dependencies, so the vendored tree is empty.
  cargoHash = "sha256-Nggx0J7WgwOx7TXo/mcB2gM8/fVsYNFOYDk4DNZWUuw=";

  meta = {
    description = "Zero-dependency byte-preserving unified line diff";
    homepage = "https://github.com/Sifr-Dev/hunkdiff";
    license = lib.licenses.mit;
    mainProgram = "hunkdiff";
    platforms = lib.platforms.unix;
  };
})
