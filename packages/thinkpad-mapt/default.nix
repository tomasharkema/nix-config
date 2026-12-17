{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "thinkpad-mapt";
  version = "0-unstable-2026-07-14";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "lenovo";
    repo = "thinkpad-mapt";
    rev = "97a937b89878e14fcc23884f19ed5f2ef571c356";
    hash = "sha256-iE0WZq7y/9YmzcUVZ+5m/ayYpFnBhkg2GSLX6SZQCGc=";
  };

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Enable MAC pass-through on Thinkpad platforms";
    homepage = "https://github.com/lenovo/thinkpad-mapt";
    license = lib.licenses.unfree; # FIXME: nix-init did not find a license
    maintainers = with lib.maintainers; [];
    mainProgram = "thinkpad-mapt";
    platforms = lib.platforms.all;
  };
})
