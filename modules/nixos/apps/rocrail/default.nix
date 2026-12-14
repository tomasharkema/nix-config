{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.services.rocrail;
  pkg = cfg.package;
  workingDir = "/var/lib/rocrail";
in {
  options.services.rocrail = {
    enable = lib.mkEnableOption "rocrail";

    package = lib.mkPackageOption pkgs "rocrail" {};
  };

  config = lib.mkIf cfg.enable {
    systemd.services.rocrail = {
      script = "${pkg}/bin/rocrail -l ${pkg}/bin -w ${workingDir}";
      description = "Rocrail";
      after = ["network.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];

      startLimitIntervalSec = 200;
      startLimitBurst = 5;

      serviceConfig = {
        WorkingDirectory = workingDir;
        Restart = "always";
        RestartSec = 30;
      };
    };
  };
}
