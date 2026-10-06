{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hunkdiff";
  version = "0.1.2";

  src = fetchCrate {
    pname = "hunkdiff";
    version = finalAttrs.version;
    hash = "sha256-apNjo+9rfBq6GJFGI/Ro3zl2Plwz/8XhgFcoUo1z7vU=";
  };

  # The crate has no dependencies, so the vendored tree holds only Cargo.lock.
  cargoHash = "sha256-c7DEtL7DEAz3rXnCR26ndkgvDA3Vf57iCvS0bHxJM2c=";

  meta = {
    description = "Zero-dependency byte-preserving unified line diff";
    homepage = "https://github.com/Sifr-Dev/hunkdiff";
    license = lib.licenses.mit;
    mainProgram = "hunkdiff";
    platforms = lib.platforms.unix;
  };
})
