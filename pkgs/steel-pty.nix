# steel-pty: terminal plugin for the Steel-enabled Helix.
# Builds the native library (libsteel_pty) that term.scm loads with
# #%require-dylib, and ships the Scheme sources alongside it.
{ lib
, rustPlatform
, fetchFromGitHub
, stdenv
}:

rustPlatform.buildRustPackage {
  pname = "steel-pty";
  version = "0.1.0-unstable-2026-02-22";

  src = fetchFromGitHub {
    owner = "mattwparas";
    repo = "steel-pty";
    rev = "4d41b6988107b50777d87e587fba7b6b272f069e";
    hash = "sha256-7teIMyLmfPkNEhTFlzmtKaewwwDrlcgmx06prUqXz1g=";
  };

  # Keep multi-byte UTF-8 characters intact across pty reads (otherwise box
  # drawing / icons split between two reads render as U+FFFD)
  patches = [ ./steel-pty-utf8.patch ];

  # Vendored with fetchCargoVendor: Cargo.lock has filedescriptor 0.8.3 both
  # from crates.io and from the wezterm git fork, which cargoLock can't handle.
  cargoHash = "sha256-vUlSStpLgcOgpCgqWlcNFgDxemIoP0Hak3BG+iR6agc=";

  # rust-toolchain.toml pins 1.87; build with the nixpkgs toolchain instead
  postPatch = ''
    rm -f rust-toolchain.toml
  '';

  # wezterm-term does include_bytes!("../../../termwiz/data/wezterm"), which
  # assumes the wezterm repo layout. Vendored crates are named
  # <crate>-<version>, so put the terminfo file where it's expected.
  preBuild = ''
    found=
    for d in "$NIX_BUILD_TOP"/*-vendor/source-git-*; do
      if [ -f "$d/termwiz-0.24.0/data/wezterm" ]; then
        chmod u+w "$d"
        mkdir -p "$d/termwiz/data"
        cp "$d/termwiz-0.24.0/data/wezterm" "$d/termwiz/data/wezterm"
        found=1
      fi
    done
    [ -n "$found" ] || { echo "steel-pty: termwiz terminfo not found in vendor dir" >&2; exit 1; }
  '';

  doCheck = false;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/native $out/cog
    cp target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/libsteel_pty${stdenv.hostPlatform.extensions.sharedLibrary} $out/native/ \
      || cp target/release/libsteel_pty${stdenv.hostPlatform.extensions.sharedLibrary} $out/native/
    cp cog.scm term.scm $out/cog/
    runHook postInstall
  '';

  meta = {
    description = "Terminal emulator plugin for Helix (Steel)";
    homepage = "https://github.com/mattwparas/steel-pty";
    platforms = lib.platforms.unix;
  };
}
