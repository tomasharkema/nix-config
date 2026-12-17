{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "bios-viewer";
  version = "0.2.0";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "farishan";
    repo = "bios-viewer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JI+WtbqGE390MUgIWJWrY3Fhaxs1pWyObnBYxSW2GrE=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  pythonImportsCheck = [
    "ubuntu_native_app_starter"
  ];

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Read-only BIOS/firmware settings viewer for Linux (ThinkPad): Python 3 + GTK 3 + WebKit2GTK 4.0. Aggregates firmware-attributes, fwupd HSI, boot, EC, firmware. GPL-3.0-or-later";
    homepage = "https://github.com/farishan/bios-viewer";
    changelog = "https://github.com/farishan/bios-viewer/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [];
    mainProgram = "bios-viewer";
  };
})
