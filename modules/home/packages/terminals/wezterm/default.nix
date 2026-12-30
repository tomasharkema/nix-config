{
  pkgs,
  lib,
  config,
  ...
}: {
  config = {
    programs.wezterm = {
      enable = true;
      enableZshIntegration = true;
      package = pkgs.wezterm;
    };

    xdg.configFile = {
      "wezterm/wezterm.lua".source = pkgs.replaceVars ./wezterm.lua {
        wezPerProjectWorkspace = "https://github.com/sei40kr/wez-per-project-workspace";
        weztermStatus = "https://github.com/yriveiro/wezterm-status";
      };
    };
  };
}
