{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  sqlite,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "calinator";
  version = "0.1.8";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "smanookian";
    repo = "calinator";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Pxe5U3zaJyQc1+vRDhAOfdUHKVRsjxTX11GxQzVVrYM=";
  };

  cargoHash = "sha256-U7zSW2m3ZnWMAy0OHbbGAX5escfNKckHtAsKOgvgOpw=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    sqlite
  ];

  env = {
    LIBSQLITE3_SYS_USE_PKG_CONFIG = true;
  };

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "A modern terminal calendar with two-way sync (Google, iCloud, CalDAV). Made for Omarchy";
    homepage = "https://github.com/smanookian/calinator";
    changelog = "https://github.com/smanookian/calinator/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [];
    mainProgram = "calinator";
  };
})
