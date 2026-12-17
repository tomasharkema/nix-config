{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  buildDotnetModule,
  dotnetCorePackages,
}:
buildDotnetModule (
  finalAttrs: {
    pname = "gb2ms2-updater";
    version = "0-unstable-2020-10-01";
    __structuredAttrs = true;
    strictDeps = true;

    src = fetchFromGitHub {
      owner = "mmame";
      repo = "GB2MS2Updater";
      rev = "5904006a244c3a36e3c52fe58ebed8cb323c621a";
      hash = "sha256-caT/adLlQJiILxiUabgxe9cd3b+K6k4CD5E/7TFu8aA=";
    };

    nugetDeps = ./deps.json;

    dotnet-sdk = dotnetCorePackages.sdk_10_0;
    dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

    passthru.updateScript = nix-update-script {};

    postPatch = ''
      substituteInPlace GB2MS2Updater/GB2MS2Updater.csproj --replace-fail "netcoreapp3.1" "net10.0"
    '';

    meta = {
      description = "Maerklin Gleisbox 2 and Mobile Station 2 Updater";
      homepage = "https://github.com/mmame/GB2MS2Updater";
      license = lib.licenses.unfree; # FIXME: nix-init did not find a license
      maintainers = with lib.maintainers; [];
      mainProgram = "gb2ms2-updater";
      platforms = lib.platforms.all;
    };
  }
)
