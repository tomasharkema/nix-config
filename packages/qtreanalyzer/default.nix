{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  ghidra,
}:
ghidra.buildGhidraExtension (finalAttrs: {
  pname = "qt-re-analyzer";
  version = "0-unstable-2025-04-27";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "diommsantos";
    repo = "QtREAnalyzer";
    rev = "9d221f065a1943a97ac734cc294fa8b0c1f844dd";
    hash = "sha256-8iHUnvD3mfTMgr8cFwErCvviGZSLR9Fl7CLU73c/KMg=";
  };
  sourceRoot = "${finalAttrs.src}/QtREAnalzyer";
  passthru.updateScript = nix-update-script {};

  meta = {
    description = "QtREAnalyzer, a Ghidra extension to reverse-engineer Qt binaries";
    homepage = "https://github.com/diommsantos/QtREAnalyzer";
    license = lib.licenses.unfree; # FIXME: nix-init did not find a license
    maintainers = with lib.maintainers; [];
    mainProgram = "qt-re-analyzer";
    platforms = lib.platforms.all;
  };
})
