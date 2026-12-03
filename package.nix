{
  stdenv,
  rustPlatform,
  rust-bin,
  lld,
}:

let
  # `panic = "immediate-abort"` requires rebuilding core, so rust-src and
  # `-Z build-std` are needed despite the precompiled UEFI rust-std.
  rustToolchain = rust-bin.nightly.latest.default.override {
    targets = [ "x86_64-unknown-uefi" ];
    extensions = [
      "rust-src"
    ];
  };
  uefiTarget = "x86_64-unknown-uefi";
in
stdenv.mkDerivation {
  pname = "reboot-to-windows";
  version = "0.1.0";

  src = ./.;

  nativeBuildInputs = [
    rustToolchain
    rustPlatform.cargoSetupHook
    # `x86_64-unknown-uefi` links through `lld`.
    lld
  ];

  cargoDeps = rustPlatform.importCargoLock { lockFile = ./Cargo.lock; };

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    for crate in ${rustToolchain}/lib/rustlib/src/rust/library/vendor/*; do
      name=$(basename "$crate")
      [ -e "$cargoDepsCopy/$name" ] || ln -s "$crate" "$cargoDepsCopy/$name"
    done
  '';

  buildPhase = ''
    runHook preBuild

    cargo build --release --locked --target ${uefiTarget}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 target/${uefiTarget}/release/reboot-to-windows.efi $out/reboot-to-windows.efi

    runHook postInstall
  '';

  meta = {
    description = "EFI stub for reboot to windows";
    platforms = [ "x86_64-linux" ];
  };
}
