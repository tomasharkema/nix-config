{
  lib,
  pkgs,
  config,
  inputs,
  ...
}: let
  cfgDesktop = config.gui.desktop;
  hmConfig = config.home-manager.users.tomas;
  user = config.services.greetd.settings.default_session.user;
in {
  config = lib.mkIf cfgDesktop.enable {
    environment = {
      systemPackages = with pkgs; [
        swaybg
        dex
      ];

      etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".source = pkgs.writers.writeJSON "50-limit-free-buffer-pool-in-wayland-compositors.json" {
        rules = [
          {
            "pattern" = {
              "feature" = "procname";
              "matches" = "niri";
            };
            "profile" = "Limit Free Buffer Pool On Wayland Compositors";
          }
        ];
        profiles = [
          {
            name = "Limit Free Buffer Pool On Wayland Compositors";
            settings = [
              {
                "key" = "GLVidHeapReuseRatio";
                "value" = 0;
              }
            ];
          }
        ];
      };

      # pathsToLink = ["/share/wayland-sessions"];

      sessionVariables.XDG_DATA_DIRS = [
        "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
        "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
      ];
    };

    xdg.portal.config = {
      niri = {
        default = [
          "gtk"
          "gnome"
        ];
      };
    };

    programs = {
      niri = {
        enable = true;
        package = pkgs.niri-unstable;
        # useNautilus = true;
      };

      dms-greeter = {
        enable = true;

        compositor.name = "niri";
        configHome = "/home/tomas";

        # logs = {
        #   save = true;
        #   path = "/var/log/dank/greet.log";
        # };
      };
    };

    systemd = {
      user = {
        services = {
          niri-flake-polkit.enable = false;

          #   wait-tray-ready = {
          #     wantedBy = [
          #       "graphical-session.target"
          #     ];

          #     serviceConfig = {
          #       ExecStartPre = ["${pkgs.coreutils}/bin/sleep 30"];
          #       ExecStart = [
          #         "${pkgs.custom.uwsm-scripts}/bin/wait-tray"
          #       ];

          #       RemainAfterExit = true;
          #       Type = "oneshot";
          #     };

          #     before = [
          #       "tray.target"
          #     ];
          #     after = [
          #       "xdg-desktop-autostart.target"
          #     ];
          #     description = "Wait the status icon tray ready";
          #     partOf = ["graphical-session.target"];
          #   };
        };
        # targets."xdg-desktop-autostart".serviceConfig = {
        #   ExecStartPre = [
        #     "-${pkgs.custom.uwsm-scripts}/bin/wait-tray"
        #   ];
        # };
      };
      tmpfiles.settings."10-dmsgreeter" = {
        "/var/log/dank".d = {
          user = user;
          group = user;
          mode = "0755";
        };
      };
    };

    services = {
      # iio-niri.enable = true;
      orca.enable = lib.mkForce false;
      # clight.enable = true;
      dbus.implementation = "broker";
      colord.enable = true;
    };

    users.users = {
      tomas.extraGroups = [
        user
      ];
      # greeter.home = "/var/lib/greeter";
    };

    security = {
      # soteria.enable = true;

      ipa.ifpAllowedUids = [user];

      pam.services = {
        login.fprintAuth = lib.mkIf config.services.fprintd.enable false;
        greetd.fprintAuth = lib.mkIf config.services.fprintd.enable false;
      };
    };

    # services.greetd = {
    #      settings.terminal = lib.mkForce 5;
    # };
    # settings.default_session.command = lib.mkBefore "cage -s -- ";
    # cage -s --
    # greeterManagesPlymouth = true;
    # };

    home-manager.users.tomas = {
      catppuccin = {
        # mako.enable = true;
        # swaync = {enable = true;};
        # waybar = {enable = true;};
        # swaylock.enable = true;
      };

      services = {
      };
      systemd.user.services.dms = {
        #Unit = {
        #  Wants = ["xdg-desktop-autostart.target"];
        #  Before = ["xdg-desktop-autostart.target"];
        #};
      };

      programs = {
        dank-material-shell = {
          enable = true;
          systemd = {
            enable = true;
            restartIfChanged = false;
          };
          enableSystemMonitoring = true; # System monitoring widgets (dgop)
          enableAudioWavelength = true; # Audio visualizer (cava)
          enableCalendarEvents = false; # true; # Calendar integration (khal)

          # plugins = {
          #   EmojiLauncher = {
          #     enable = true;
          #     src = pkgs.fetchFromGitHub {
          #       owner = "devnullvoid";
          #       repo = "dms-emoji-launcher";
          #       rev = "main";
          #       sha256 = "sha256-h4+6OurB9yo4mJUye9z1PdUjjqTNIur78Y5IrRPY1g0=";
          #     };
          #          #   };
          # };
        };

        niri = {
          # enable = true;
          #package = pkgs.niri-unstable;

          settings = {
            input = {
              mouse = {
                natural-scroll = true;
                accel-speed = -0.5;
              };
              touchpad = {
                click-method = "clickfinger";
                dwt = true;
                dwtp = true;
              };
              keyboard = {
                numlock = true;
              };
            };
            prefer-no-csd = true;

            gestures.hot-corners = {
              top-left = false;
              top-right = false;
              bottom-left = false;
              bottom-right = false;
            };

            cursor = {
              hide-when-typing = true;
              hide-after-inactive-ms = 1000;
            };
            xwayland-satellite = {
              enable = true;
              path = lib.getExe pkgs.xwayland-satellite;
            };
            environment = {
              "NIXOS_OZONE_WL" = "1";
              ELECTRON_OZONE_PLATFORM_HINT = "auto";
              QT_QPA_PLATFORM = "wayland";
              "_JAVA_AWT_WM_NONREPARENTING" = "1";
              # DISPLAY = null;
            };
            hotkey-overlay.skip-at-startup = true;
            window-rules = [
              {
                # Window opened or changed: Window { id: 7, title: Some("Picture-in-Picture"), app_id: Some("firefox"), pid: Some(5057), workspace_id: Some(1), is_focused: true, is_floating: true, is_urgent: false, layout: WindowLayout { pos_in_scrolling_layout: None, tile_size: (527.1111111111111, 291.1111111111111), window_size: (527, 291), tile_pos_in_workspace_view: Some((1120.888888888889, 556.8888888888889)), window_offset_in_tile: (0.0, 0.0) } }
                matches = [
                  {
                    app-id = "firefox$";
                    title = "^Picture-in-Picture$";
                  }
                ];
                open-focused = false;
                open-floating = true;
                default-floating-position = {
                  x = 20;
                  y = 20;
                  relative-to = "bottom-right";
                };
              }
              {
                matches = [{app-id = ''r#"org.quickshell$"#'';}];
                open-floating = true;
              }
            ];

            spawn-at-startup = [
              {command = ["kitty"];}
              {command = ["firefox"];}
              # {command = ["dconf" "write" "/org/gnome/desktop/interface/color-scheme" "'prefer-dark'"];}
              # {command = ["dconf" "write" "/org/gnome/desktop/interface/gtk-theme" "'Adwaita-dark'"];}
              # {command = ["1password"];}
              {command = ["swaybg" "--image" hmConfig.home.file.".background-image".source];}
              # {command = ["~/.config/niri/scripts/startup.sh"];}
            ];
            layout = {
              gaps = 5;
              default-column-width = {proportion = 1.0;};
              focus-ring = {enable = false;};
            };
            binds = with hmConfig.lib.niri.actions; let
              dms-ipc = spawn "dms" "ipc";
              screenshot = spawn "dms" "screenshot";
            in {
              "Mod+SPACE" = {
                action = dms-ipc "spotlight" "toggle";
                hotkey-overlay.title = "Toggle Application Launcher";
              };

              "Mod+M" = {
                action = dms-ipc "processlist" "toggle";
                hotkey-overlay.title = "Toggle Process List";
              };
              # "Alt+Tab" = {
              #   repeat = false;
              #   action = spawn ["niriswitcherctl" "show" "--window"];
              # };

              "Print" = {
                action = screenshot;
                repeat = false;
              };

              # "Ctrl+Print".action = screenshot-screen;
              # "Alt+Print".action = screenshot-window;

              # Keys consist of modifiers separated by + signs, followed by an XKB key name
              # in the end. To find an XKB name for a particular key, you may use a program
              # like wev.
              # "Mod" is a special modifier equal to Super when running on a TTY, and to Alt
              # when running as a winit window.
              # Most actions that you can bind here can also be invoked programmatically with
              # `niri msg action do-something`.

              # Mod-Shift-/, which is usually the same as Mod-?,
              # shows a list of important hotkeys.
              "Mod+Shift+Slash".action = show-hotkey-overlay;

              # Suggested binds for running programs: terminal, app launcher, screen locker.
              "Mod+T" = {
                hotkey-overlay.title = "Open a Terminal: kitty";
                action.spawn = "kitty";
              };
              "Mod+D" = {
                hotkey-overlay.title = "Run an Application: fuzzel";
                action.spawn = "fuzzel";
              };
              # "Super+Alt+L" = {
              #   hotkey-overlay.title = "Lock the Screen: swaylock";
              #   action.spawn = "swaylock";
              # };

              # Example volume keys mappings for PipeWire & WirePlumber.
              # The allow-when-locked=true property makes them work even when the session is locked.
              # Using spawn-sh allows to pass multiple arguments together with the command.
              "XF86AudioRaiseVolume" = {
                allow-when-locked = true;
                action = spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+";
              };
              "XF86AudioLowerVolume" = {
                allow-when-locked = true;
                action = spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-";
              };
              "XF86AudioMute" = {
                allow-when-locked = true;
                action = spawn-sh "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
              };
              "XF86AudioMicMute" = {
                allow-when-locked = true;
                action = spawn-sh "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
              };

              XF86AudioPlay = {
                allow-when-locked = true;
                action = spawn-sh "playerctl play-pause";
              };

              XF86AudioStop = {
                allow-when-locked = true;
                action = spawn-sh "playerctl stop";
              };

              XF86AudioPrev = {
                allow-when-locked = true;
                action = spawn-sh "playerctl previous";
              };

              XF86AudioNext = {
                allow-when-locked = true;
                action = spawn-sh "playerctl next";
              };

              # Example brightness key mappings for brightnessctl.
              # You can use regular spawn with multiple arguments too (to avoid going through "sh"),
              # but you need to manually put each argument in separate "" quotes.
              # "XF86MonBrightnessUp" = {
              #   allow-when-locked = true;
              #   action = spawn "brightnessctl" "--class=backlight" "set" "+10%";
              # };
              # "XF86MonBrightnessDown" = {
              #   allow-when-locked = true;
              #   action = spawn "brightnessctl" "--class=backlight" "set" "10%-";
              # };
              "XF86MonBrightnessUp" = {
                allow-when-locked = true;
                action = dms-ipc "brightness" "increment" "5" "";
              };
              "XF86MonBrightnessDown" = {
                allow-when-locked = true;
                action = dms-ipc "brightness" "decrement" "5" "";
              };

              # Open/close the Overview: a zoomed-out view of workspaces and windows.
              # You can also move the mouse into the top-left hot corner,
              # or do a four-finger swipe up on a touchpad.
              "Mod+O" = {
                repeat = false;
                action = toggle-overview;
              };

              "Mod+Q" = {
                repeat = false;
                action = close-window;
              };

              "Mod+Left".action = focus-column-left;
              "Mod+Down".action = focus-window-down;
              "Mod+Up".action = focus-window-up;
              "Mod+Right".action = focus-column-right;

              "Ctrl+Left".action = focus-column-left;
              "Ctrl+Right".action = focus-column-right;

              "Mod+L" = {
                action = dms-ipc "lock" "lock";
                hotkey-overlay.title = "Toggle Lock Screen";
              };

              "Mod+Ctrl+Left".action = move-column-left;
              "Mod+Ctrl+Down".action = move-window-down;
              "Mod+Ctrl+Up".action = move-window-up;
              "Mod+Ctrl+Right".action = move-column-right;
              "Mod+Ctrl+H".action = move-column-left;
              "Mod+Ctrl+J".action = move-window-down;
              "Mod+Ctrl+K".action = move-window-up;
              "Mod+Ctrl+L".action = move-column-right;

              # Alternative commands that move across workspaces when reaching
              # the first or last window in a column.
              # Mod+J     { focus-window-or-workspace-down; }
              # Mod+K     { focus-window-or-workspace-up; }
              # Mod+Ctrl+J     { move-window-down-or-to-workspace-down; }
              # Mod+Ctrl+K     { move-window-up-or-to-workspace-up; }

              "Mod+Home".action = focus-column-first;
              "Mod+End".action = focus-column-last;
              "Mod+Ctrl+Home".action = move-column-to-first;
              "Mod+Ctrl+End".action = move-column-to-last;

              "Mod+Shift+Left".action = focus-monitor-left;
              "Mod+Shift+Down".action = focus-monitor-down;
              "Mod+Shift+Up".action = focus-monitor-up;
              "Mod+Shift+Right".action = focus-monitor-right;
              "Mod+Shift+H".action = focus-monitor-left;
              "Mod+Shift+J".action = focus-monitor-down;
              "Mod+Shift+K".action = focus-monitor-up;
              "Mod+Shift+L".action = focus-monitor-right;

              "Mod+Shift+Ctrl+Left".action = move-column-to-monitor-left;
              "Mod+Shift+Ctrl+Down".action = move-column-to-monitor-down;
              "Mod+Shift+Ctrl+Up".action = move-column-to-monitor-up;
              "Mod+Shift+Ctrl+Right".action = move-column-to-monitor-right;
              "Mod+Shift+Ctrl+H".action = move-column-to-monitor-left;
              "Mod+Shift+Ctrl+J".action = move-column-to-monitor-down;
              "Mod+Shift+Ctrl+K".action = move-column-to-monitor-up;
              "Mod+Shift+Ctrl+L".action = move-column-to-monitor-right;

              # Alternatively, there are commands to move just a single window:
              # Mod+Shift+Ctrl+Left  { move-window-to-monitor-left; }
              # ...

              # And you can also move a whole workspace to another monitor:
              # Mod+Shift+Ctrl+Left  { move-workspace-to-monitor-left; }
              # ...

              "Mod+Page_Down".action = focus-workspace-down;
              "Mod+Page_Up".action = focus-workspace-up;
              "Mod+U".action = focus-workspace-down;
              "Mod+I".action = focus-workspace-up;
              "Mod+Ctrl+Page_Down".action = move-column-to-workspace-down;
              "Mod+Ctrl+Page_Up".action = move-column-to-workspace-up;
              "Mod+Ctrl+U".action = move-column-to-workspace-down;
              "Mod+Ctrl+I".action = move-column-to-workspace-up;

              # Alternatively, there are commands to move just a single window:
              # Mod+Ctrl+Page_Down { move-window-to-workspace-down; }
              # ...

              "Mod+Shift+Page_Down".action = move-workspace-down;
              "Mod+Shift+Page_Up".action = move-workspace-up;
              "Mod+Shift+U".action = move-workspace-down;
              "Mod+Shift+I".action = move-workspace-up;

              # You can bind mouse wheel scroll ticks using the following syntax.
              # These binds will change direction based on the natural-scroll setting.
              # To avoid scrolling through workspaces really fast, you can use
              # the cooldown-ms property. The bind will be rate-limited to this value.
              # You can set a cooldown on any bind, but it's most useful for the wheel.
              "Mod+WheelScrollDown" = {
                cooldown-ms = 150;
                action = focus-workspace-down;
              };
              "Mod+WheelScrollUp" = {
                cooldown-ms = 150;
                action = focus-workspace-up;
              };
              "Mod+Ctrl+WheelScrollDown" = {
                cooldown-ms = 150;
                action = move-column-to-workspace-down;
              };
              "Mod+Ctrl+WheelScrollUp" = {
                cooldown-ms = 150;
                action = move-column-to-workspace-up;
              };

              "Mod+WheelScrollRight".action = focus-column-right;
              "Mod+WheelScrollLeft".action = focus-column-left;
              "Mod+Ctrl+WheelScrollRight".action = move-column-right;
              "Mod+Ctrl+WheelScrollLeft".action = move-column-left;

              # Usually scrolling up and down with Shift in applications results in
              # horizontal scrolling; these binds replicate that.
              "Mod+Shift+WheelScrollDown".action = focus-column-right;
              "Mod+Shift+WheelScrollUp".action = focus-column-left;
              "Mod+Ctrl+Shift+WheelScrollDown".action = move-column-right;
              "Mod+Ctrl+Shift+WheelScrollUp".action = move-column-left;

              # Similarly, you can bind touchpad scroll "ticks".
              # Touchpad scrolling is continuous, so for these binds it is split into
              # discrete intervals.
              # These binds are also affected by touchpad's natural-scroll, so these
              # example binds are "inverted", since we have natural-scroll enabled for
              # touchpads by default.
              # Mod+TouchpadScrollDown { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.02+"; }
              # Mod+TouchpadScrollUp   { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.02-"; }

              # You can refer to workspaces by index. However, keep in mind that
              # niri is a dynamic workspace system, so these commands are kind of
              # "best effort". Trying to refer to a workspace index bigger than
              # the current workspace count will instead refer to the bottommost
              # (empty) workspace.

              # For example, with 2 workspaces + 1 empty, indices 3, 4, 5 and so on
              # will all refer to the 3rd workspace.
              # "Mod+1".action = focus-workspace 1;
              # "Mod+2".action = focus-workspace 2;
              # "Mod+3".action = focus-workspace 3;
              # "Mod+4".action = focus-workspace 4;
              # "Mod+5".action = focus-workspace 5;
              # "Mod+6".action = focus-workspace 6;
              # "Mod+7".action = focus-workspace 7;
              # "Mod+8".action = focus-workspace 8;
              # "Mod+9".action = focus-workspace 9;
              # "Mod+Ctrl+1".action = move-column-to-index 1;
              # "Mod+Ctrl+2".action = move-column-to-index 2;
              # "Mod+Ctrl+3".action = move-column-to-index 3;
              # "Mod+Ctrl+4".action = move-column-to-index 4;
              # "Mod+Ctrl+5".action = move-column-to-index 5;
              # "Mod+Ctrl+6".action = move-column-to-index 6;
              # "Mod+Ctrl+7".action = move-column-to-index 7;
              # "Mod+Ctrl+8".action = move-column-to-index 8;
              # "Mod+Ctrl+9".action = move-column-to-index 9;

              # Alternatively, there are commands to move just a single window:
              # Mod+Ctrl+1 { move-window-to-workspace 1; }

              # Switches focus between the current and the previous workspace.
              # Mod+Tab { focus-workspace-previous; }

              # The following binds move the focused window in and out of a column.
              # If the window is alone, they will consume it into the nearby column to the side.
              # If the window is already in a column, they will expel it out.
              "Mod+BracketLeft".action = consume-or-expel-window-left;
              "Mod+BracketRight".action = consume-or-expel-window-right;
              "Ctrl+BracketLeft".action = consume-or-expel-window-left;
              "Ctrl+BracketRight".action = consume-or-expel-window-right;

              # Consume one window from the right to the bottom of the focused column.
              "Mod+Comma".action = consume-window-into-column;
              # Expel the bottom window from the focused column to the right.
              "Mod+Period".action = expel-window-from-column;

              "Mod+R".action = switch-preset-column-width;
              # Cycling through the presets in reverse order is also possible.
              # Mod+R { switch-preset-column-width-back; }
              "Mod+Shift+R".action = switch-preset-window-height;
              "Mod+Ctrl+R".action = reset-window-height;
              "Mod+F".action = maximize-column;
              "Mod+Shift+F".action = fullscreen-window;

              # Expand the focused column to space not taken up by other fully visible columns.
              # Makes the column "fill the rest of the space".
              "Mod+Ctrl+F".action = expand-column-to-available-width;

              "Mod+C".action = center-column;

              # Center all fully visible columns on screen.
              "Mod+Ctrl+C".action = center-visible-columns;

              # Finer width adjustments.
              # This command can also:
              # * set width in pixels: "1000"
              # * adjust width in pixels: "-5" or "+5"
              # * set width as a percentage of screen width: "25%"
              # * adjust width as a percentage of screen width: "-10%" or "+10%"
              # Pixel sizes use logical, or scaled, pixels. I.e. on an output with scale 2.0,
              # set-column-width "100" will make the column occupy 200 physical screen pixels.
              "Mod+Minus".action = set-column-width "-10%";
              "Mod+Equal".action = set-column-width "+10%";

              # Finer height adjustments when in column with other windows.
              "Mod+Shift+Minus".action = set-window-height "-10%";
              "Mod+Shift+Equal".action = set-window-height "+10%";

              # Move the focused window between the floating and the tiling layout.
              "Mod+V".action = toggle-window-floating;
              "Mod+Shift+V".action = switch-focus-between-floating-and-tiling;

              # Toggle tabbed column display mode.
              # Windows in this column will appear as vertical tabs,
              # rather than stacked on top of each other.
              "Mod+W".action = toggle-column-tabbed-display;

              # Applications such as remote-desktop clients and software KVM switches may
              # request that niri stops processing the keyboard shortcuts defined here
              # so they may, for example, forward the key presses as-is to a remote machine.
              # It's a good idea to bind an escape hatch to toggle the inhibitor,
              # so a buggy application can't hold your session hostage.

              # The allow-inhibiting=false property can be applied to other binds as well,
              # which ensures niri always processes them, even when an inhibitor is active.
              "Mod+Escape" = {
                allow-inhibiting = false;
                action = toggle-keyboard-shortcuts-inhibit;
              };

              # The quit action will show a confirmation dialog to avoid accidental exits.
              "Mod+Shift+E".action = quit;
              "Ctrl+Alt+Delete".action = quit;

              # Powers off the monitors. To turn them back on, do any input like
              # moving the mouse or pressing any other key.
              "Mod+Shift+P".action = power-off-monitors;
            };
          };
        };
      };
    };
  };
}
