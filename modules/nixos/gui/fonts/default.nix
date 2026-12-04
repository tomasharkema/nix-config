{
  pkgs,
  config,
  lib,
  ...
}: {
  options.gui.fonts = {enable = lib.mkEnableOption "gui.fonts";};

  config = lib.mkIf config.gui.fonts.enable {
    systemd = {
      tmpfiles.settings."10-fonts" = {
        "/usr/local/share/fonts"."L+" = {
          argument = "/run/current-system/sw/share/X11/fonts";
        };
      };
      user.tmpfiles.users.tomas.rules = [
        "L+ /home/tomas/.local/share/fonts - - - - /run/current-system/sw/share/X11/fonts"
      ];
    };

    # system.fsPackages = [pkgs.bindfs];
    # fileSystems = let
    #   mkRoSymBind = path: {
    #     device = path;
    #     fsType = "fuse.bindfs";
    #     options = ["ro" "resolve-symlinks" "x-gvfs-hide"];
    #   };
    #   aggregatedIcons = pkgs.buildEnv {
    #     name = "system-icons";
    #     paths = with pkgs; [
    #       #libsForQt5.breeze-qt5  # for plasma
    #       gnome-themes-extra
    #       nixos-icons
    #       adwaita-icon-theme

    #       config.home-manager.users.tomas.gtk.iconTheme.package
    #     ];
    #     pathsToLink = ["/share/icons"];
    #     ignoreCollisions = true;
    #   };
    #   aggregatedFonts = pkgs.buildEnv {
    #     name = "system-fonts";
    #     paths = config.fonts.packages;
    #     pathsToLink = ["/share/fonts"];
    #     ignoreCollisions = true;
    #   };
    # in {
    #   "/usr/share/icons" = mkRoSymBind "${aggregatedIcons}/share/icons";
    #   "/usr/local/share/fonts" = mkRoSymBind "${aggregatedFonts}/share/fonts";
    # };

    fonts = {
      enableDefaultPackages = true;
      fontDir.enable = true;
      enableGhostscriptFonts = true;
      fontconfig = {
        enable = true;
        antialias = true;
        cache32Bit = true;
        allowType1 = true;
        allowBitmaps = true;
        useEmbeddedBitmaps = true;
        defaultFonts = {
          monospace = ["JetBrainsMono Nerd Font Mono"];
          serif = ["Inter Display"];
          sansSerif = ["Inter Display"];
        };
        # hinting = {
        #   autohint = true;
        #   enable = true;
        # };
      };

      packages = with pkgs;
        (builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts))
        ++ [
          # keep-sorted start
          adwaita-fonts
          b612
          bakoma_ttf
          cm_unicode
          constructium
          corefonts
          custom.alte-din
          custom.b612-nerdfont
          custom.computer-modern
          custom.din
          custom.fast-font
          custom.futura
          custom.neue-haas-grotesk
          # custom.san-francisco
          dina-font
          encode-sans
          exult
          # fairfax
          # fairfax-hd
          fira-code
          fira-code-symbols
          font-awesome
          foremost
          google-fonts
          inter
          kreative-square
          liberation_ttf
          lmmath
          mplus-outline-fonts.githubRelease
          nerd-fonts.iosevka
          nerd-fonts.jetbrains-mono
          noto-fonts
          noto-fonts-cjk-sans
          # noto-fonts-color-emoji
          open-dyslexic
          open-sans
          # openmoji-color
          powerline-fonts
          powerline-symbols
          proggyfonts
          roboto-mono
          terminus_font
          terminus_font_ttf
          ubuntu-classic
          vegur
          vista-fonts
          # keep-sorted end
        ];
    };
  };
}
