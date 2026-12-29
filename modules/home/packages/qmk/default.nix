{
  config,
  pkgs,
  lib,
  ...
}: let
  writeINI = p: lib.generators.toINI {} p;
in {
  config = lib.mkIf pkgs.stdenvNoCC.hostPlatform.isLinux {
    home.packages = with pkgs; [
      qmk
    ];

    xdg.configFile = {
      "qmk/qmk.ini".text = writeINI {
        user = {
          keyboard = "adafruit/macropad";
          keymap = "vial";
        };
      };
    };
  };
}
