{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
  pkg-config,
  cjson,
  soapysdr-with-plugins,
  soapysdr,
  libacars,
  sdrplay,
  airspy,
  rtl-sdr,
  libsndfile,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "acarsdec";
  version = "4.7";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "f00b4r0";
    repo = "acarsdec";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9dDzBe2wNvHqI639C6LVGze/Ta3A2sod1Vlu/DHyjUk=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    cjson
    soapysdr-with-plugins
    # soapysdr
    airspy
    libacars
    # sdrplay
    rtl-sdr
    libsndfile
  ];

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "ACARS SDR decoder";
    homepage = "https://github.com/f00b4r0/acarsdec";
    changelog = "https://github.com/f00b4r0/acarsdec/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [];
    mainProgram = "acarsdec";
    platforms = lib.platforms.all;
  };
})
