{
  config,
  pkgs,
  lib,
  options,
  inputs,
  ...
}: let
in {
  config = {
    assertions = [
      # {
      #   assertion = (builtins.length config.boot.kernelPatches) == 0;
      #   message = "Kernelpatches require recompilation :(";
      # }

      #   (assertPackage pkgs "_389-ds-base")
      #   (assertPackage pkgs "freeipa")
      #   (assertPackage pkgs "sssd")
    ];

    age.secrets = {
      snmp.rekeyFile = ./snmp.age;
    };

    hardware.facter.detected.dhcp.enable = false;

    catppuccin = {
      cache.enable = true;
    };

    system = {
      build = {
        # self = inputs.self;
      };
      nixos.tags = [
        "${config.boot.kernelPackages.kernel.modDirVersion}"
        (lib.mkIf pkgs.stdenv.hostPlatform.sse3Support "sse3")
        (lib.mkIf pkgs.stdenv.hostPlatform.ssse3Support "ssse3")
        (lib.mkIf pkgs.stdenv.hostPlatform.sse4_1Support "sse4")
      ];

      etc.overlay.enable = true;
      nixos-init.enable = true;
    };

    systemd = {
      settings.Manager = {
        RebootWatchdogSec = "5m";
        # default /dev/watchdog0
        WatchdogDevice = "/dev/watchdog";
        RuntimeWatchdogSec = "1m";
        RuntimeWatchdogPreSec = "30s";
        KExecWatchdogSec = "5m";
      };
    };

    # Set your time zone.
    time.timeZone = "Europe/Amsterdam";

    # Select internationalisation properties.
    i18n = {
      defaultLocale = "en_US.UTF-8";

      extraLocaleSettings = {
        LC_ADDRESS = "nl_NL.UTF-8";
        LC_IDENTIFICATION = "nl_NL.UTF-8";
        LC_MEASUREMENT = "nl_NL.UTF-8";
        LC_MONETARY = "nl_NL.UTF-8";
        LC_NAME = "nl_NL.UTF-8";
        LC_NUMERIC = "nl_NL.UTF-8";
        LC_PAPER = "nl_NL.UTF-8";
        LC_TELEPHONE = "nl_NL.UTF-8";
        LC_TIME = "nl_NL.UTF-8";
      };
    };

    virtualisation.spiceUSBRedirection.enable = true;

    zramSwap = {
      enable = lib.mkDefault true;
    };

    console = {
      enable = true;
      earlySetup = true;
      # font = "ter-v32n";
      # packages = with pkgs; [terminus_font];
      # keyMap = "us";
      useXkbConfig = true;
    };

    boot = {
      # recovery = lib.mkIf (pkgs.stdenvNoCC.hostPlatform.isx86_64 && false) {
      #   enable = lib.mkDefault true;
      #   extraConfigurations = [
      #     ../../../installer/installer.nix
      #   ];
      # };

      initrd = lib.mkIf (pkgs.stdenvNoCC.hostPlatform.isx86_64) {
        compressor = "zstd";
        compressorArgs = ["-19"];
        systemd = {
          dmVerity.enable = true;
          emergencyAccess = "$y$j9T$64ZNdE.W4HRiD11NcJQpM/$isl.nLUveFXNP8kqedrJDZQWU8kmoLGhKu7lM2tnfS8";
        };

        includeDefaultModules = true;

        # unl0kr = {enable = config.disks.btrfs.encrypt;};

        kernelModules = [
          "ramoops"
          "pstore"
          "crc32"
          "cryptd"
          "rng"
          "krb5enc"
          "krb5"
          "crc32c-cryptoapi"
        ];
      };

      hardwareScan = true;

      extraModulePackages = lib.mkIf (pkgs.stdenvNoCC.hostPlatform.isx86_64 && false) [
        # config.boot.kernelPackages.cryptodev
        # config.boot.kernelPackages.acpi_call
        # config.boot.kernelPackages.fanout
      ];

      kernelParams = [
        # "zswap.enabled=1"
        # "efi_pstore.pstore_disable=0"
        # "printk.always_kmsg_dump"
        # "crash_kexec_post_notifiers"

        # "netconsole=@/,@192.168.0.100/"
      ];

      kernel = {
        sysctl = lib.mkIf (pkgs.stdenvNoCC.hostPlatform.isx86_64) {
          "net.ipv4.ip_forward" = lib.mkDefault 1;
          "vm.swappiness" = lib.mkDefault 180;
          "vm.watermark_boost_factor" = lib.mkDefault 0;
          "vm.watermark_scale_factor" = lib.mkDefault 125;
          "vm.page-cluster" = lib.mkDefault 0;
          "vm.overcommit_memory" = lib.mkDefault "1";
          # "kernel.printk" = "8 4 1 7";
        };

        sysfs = {
          kernel.mm.transparent_hugepage = {
            enabled = "madvise";
            defrag = "defer";
            shmem_enabled = "within_size";
          };
        };
      };

      tmp = {
        useTmpfs = lib.mkDefault true;
        tmpfsHugeMemoryPages = "within_size";
        cleanOnBoot = lib.mkDefault true;
        # useZram = lib.mkDefault true;
      };

      kernelPackages = lib.mkIf (pkgs.stdenv.hostPlatform.isx86_64) (
        lib.mkDefault pkgs.linuxPackages_cachyos-lto
        # pkgs.linuxPackages-cachyos-latest-lto-x86_64-v4;
        # pkgs.linuxPackages-cachyos-latest-x86_64-v4
      );

      kernelModules = lib.mkIf (pkgs.stdenv.hostPlatform.isx86_64) [
        "wireguard"
        # "netconsole"
        # "apfs"
        "ramoops"
        "efi_pstore"
        "pstore"
        "drivetemp"
        "crc32"
        "cryptd"
        "rng"
        "krb5enc"
        "krb5"
        "crc32c-cryptoapi"
      ];

      blacklistedKernelModules = [
        "dvb_usb_rtl28xxu"
        "rtl2832"
      ];

      supportedFilesystems = {
        zfs = lib.mkForce false;
        nfs = true;
        ntfs = true;
      };

      binfmt.preferStaticEmulators = true;

      bootspec.enableValidation = true;

      loader = {
        systemd-boot = {
          netbootxyz.enable = true;
          configurationLimit = lib.mkDefault 8;
          editor = false;
          consoleMode = "max";
          edk2-uefi-shell.enable = true;
          memtest86.enable = !pkgs.stdenv.isAarch64;
          # graceful = true;
        };
      };
    };

    # environment.etc = {
    #   "current-system-packages".source = pkgs.custom.pkgs-index.override {
    #     packages = config.environment.systemPackages;
    #   };
    # };

    # environment.etc."current-system-packages.csv".text = let
    #   packages = builtins.map (p: "${p.name}") config.environment.systemPackages;
    #   sortedUnique = builtins.sort builtins.lessThan (pkgs.lib.lists.unique packages);
    #   formatted = builtins.concatStringsSep "\n" sortedUnique;
    # in
    #   formatted;

    environment = {
      # memoryAllocator = {
      #   provider = "graphene-hardened";
      # };
      shells = [
        pkgs.bashInteractive
        pkgs.zsh
      ];
      homeBinInPath = true;

      systemPackages = (
        map (x: x.terminfo) (
          with pkgs.pkgsBuildBuild; [
            alacritty
            # contour
            foot
            ghostty
            kitty
            mtm
            rio
            # rxvt-unicode-unwrapped
            # rxvt-unicode-unwrapped-emoji
            st
            tmux
            wezterm
            yaft
          ]
        )
      );

      pathsToLink = [
        "/share/zsh"
        "/share/xdg-desktop-portal"
        "/share/applications"
        "/share/fonts"
        "/share/icons"
        "/share/terminfo"
      ];

      variables.NH_FLAKE = "/home/tomas/Developer/nix-config";

      # enableAllTerminfo = true;
    };

    apps = {
      ipa.enable = lib.mkDefault true;
      atop.enable = lib.mkDefault true;
      cockpit.enable = lib.mkDefault true;
    };

    users = {
      users.uuidd = {
        group = "uuidd";
        isSystemUser = true;
      };
      groups = let
        groupMembers = [
          "root"
          "tomas"
        ];
      in {
        logindev = {
          members = groupMembers;
        };
        ftdi = {
          members = groupMembers;
        };
        spi = {
          members = groupMembers;
        };
        gpio = {
          members = groupMembers;
        };
        uuidd = {
          members = groupMembers;
        };
      };
    };
    # proxy-services.enable = lib.mkDefault true;

    services = {
      # geoipupdate.enable = true;
      earlyoom.enableNotifications = true;
      # locate.enable = true;

      # envfs.enable = true;
      lvm = {
        enable = true;
        dmeventd.enable = true;
      };
      userborn.enable = true;
      uptimed.enable = true;
      tuptime.enable = true;
      # esdm.enable = true; # ???

      ssh-agent-switcher.enable = true;

      snmpd = {
        enable = true;
        configFile = config.age.secrets.snmp.path;
      };

      # fanout.enable = true;

      # journald = {
      #   extraConfig = ''
      #     SystemMaxUse=1G
      #     MaxRetentionSec=90day
      #   '';
      # };

      smartd = lib.mkIf (pkgs.stdenv.hostPlatform.isx86_64) {
        enable = true;
        notifications = {
          wall.enable = true;
          systembus-notify.enable = true;
        };
      };

      watchdogd.enable = true;

      # sysstat.enable = lib.mkDefault true;
      irqbalance.enable = true;
      # aria2.enable = true;

      rpcbind.enable = true;
      cachefilesd.enable = true;

      # acpid = lib.mkIf (pkgs.stdenv.hostPlatform.isx86_64) {
      #   enable = true;
      #   logEvents = true;
      # };

      dbus = {
        enable = true;
        # packages = with pkgs; [mpv];
      };

      # atd = {
      #   enable = true;
      #   allowEveryone = true;
      # };

      # actkbd.enable = lib.mkForce false;

      fstrim.enable = true;

      throttled.enable = lib.mkDefault pkgs.stdenv.hostPlatform.isx86_64;

      # cron.enable = true;

      zram-generator = {
        enable = lib.mkDefault true;
        settings = {
          zram0 = {
            # zram-size = "ram / 2";
            compression-algorithm = "zstd";
          };
        };
      };

      # earlyoom = {
      #   enable = true;
      #   enableNotifications = true;
      # };

      seatd.enable = true;

      udisks2 = {
        enable = true;
      };

      openssh = {
        enable = true;
        package = pkgs.openssh_gssapi;
        settings = {
          PasswordAuthentication = lib.mkForce false;
          PermitRootLogin = lib.mkForce "no";

          KerberosTicketCleanup = true;
          KerberosAuthentication = true;
          GSSAPIAuthentication = true;
          UsePAM = true;
          ChallengeResponseAuthentication = true;
          UseDns = true;

          #AuthorizedKeysCommand = "${pkgs.sssd}/bin/sss_ssh_authorizedkeys";
          #AuthorizedKeysCommandUser = "nobody";

          # PasswordAuthentication = false;
          # KbdInteractiveAuthentication = true;
          # AcceptEnv = "*";
          # KexAlgorithms = [
          #   "sntrup761x25519-sha512"
          #   "sntrup761x25519-sha512@openssh.com"
          #   "mlkem768x25519-sha256"
          # ];
        };
      };

      fwupd.enable = lib.mkDefault true;

      avahi = {
        enable = true;
        # allowInterfaces = ["tailscale0"];
        settings = {
          publish = {
            publish-addresses = true;
            publish-domain = true;
            publish-hinfo = true;
            publish-workstation = true;
          };
          reflector.enable-reflector = false;
        };

        nssmdns4 = true;
        openFirewall = true;

        package = pkgs.avahi.override (old: {
          gtk3Support = true;
          # qt5Support = true;
          # withPython = true;
        });

        extraServiceFiles = {
          ssh = "${pkgs.avahi}/etc/avahi/services/ssh.service";
          sftp-ssh = "${pkgs.avahi}/etc/avahi/services/sftp-ssh.service";
          nfs = ''
            <?xml version="1.0" standalone='no'?>
            <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
            <service-group>
              <name replace-wildcards="yes">home %h</name>
              <service>
                <type>_nfs._tcp</type>
                <port>2049</port>
                <txt-record>path=/home/tomas</txt-record>
              </service>
            </service-group>
          '';

          # vnc = ''
          #   <?xml version="1.0" standalone='no'?>
          #   <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
          #   <service-group>
          #     <name replace-wildcards="yes">%h</name>
          #     <service>
          #       <type>_rfb._tcp</type>
          #       <port>5900</port>
          #     </service>
          #   </service-group>
          # '';
          # smb = ''
          #   <?xml version="1.0" standalone='no'?>
          #    <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
          #    <service-group>
          #      <name replace-wildcards="yes">%h</name>
          #      <service>
          #        <type>_smb._tcp</type>
          #        <port>445</port>
          #      </service>
          #    </service-group>
          # '';
          # rdp = ''
          #   <?xml version="1.0" standalone='no'?>
          #    <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
          #    <service-group>
          #      <name replace-wildcards="yes">%h</name>
          #      <service>
          #        <type>_rdp._tcp</type>
          #        <port>${toString config.services.xrdp.port}</port>
          #      </service>
          #    </service-group>
          # '';
        };
      };

      udev = {
        enable = lib.mkDefault true;
        packages = with pkgs; [
          picoprobe-udev-rules
          libusb1
          platformio-core
        ];

        # SUBSYSTEM=="usb", MODE="0660", GROUP="plugdev", TAG+="uaccess"

        extraRules = ''
          SUBSYSTEM=="hidraw", SUBSYSTEMS=="usb", \
            ATTRS{idVendor}=="1915", \
            ATTRS{idProduct}=="521f", \
            ATTRS{product}=="OpenSK", \
            MODE="0660", \
            GROUP="logindev", \
            TAG+="uaccess"

          KERNEL=="rtc0", GROUP="audio"
          KERNEL=="hpet", GROUP="audio"

          # Enable runtime PM for NVIDIA VGA/3D controller devices on driver bind
          ACTION=="add|bind", SUBSYSTEM=="pci", DRIVERS=="nvidia", \
              ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", \
              TEST=="power/control", ATTR{power/control}="auto"

          # Disable runtime PM for NVIDIA VGA/3D controller devices on driver unbind
          ACTION=="remove|unbind", SUBSYSTEM=="pci", DRIVERS=="nvidia", \
              ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", \
              TEST=="power/control", ATTR{power/control}="on"

          # When used with ZRAM, it is better to prefer page out only anonymous pages,
          # because it ensures that they do not go out of memory, but will be just
          # compressed. If we do frequent flushing of file pages, that increases the
          # percentage of page cache misses, which in the long term gives additional
          # cycles to re-read the same data from disk that was previously in page cache.
          # This is the reason why it is recommended to use high values from 100 to keep
          # the page cache as hermetic as possible, because otherwise it is "expensive"
          # to read data from disk again. At the same time, uncompressing pages from ZRAM
          # is not as expensive and is usually very fast on modern CPUs.
          #
          # Also it's better to disable Zswap, as this may prevent ZRAM from working
          # properly or keeping a proper count of compressed pages via zramctl.
          ACTION=="change", KERNEL=="zram0", ATTR{initstate}=="1", SYSCTL{vm.swappiness}="150", \
              RUN+="/bin/sh -c 'echo N > /sys/module/zswap/parameters/enabled'"

          DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
        '';

        #   ACTION=="add", SUBSYSTEM=="usb", \
        #     ATTR{idVendor}=="1d50", ATTR{idProduct}=="6170", \
        #     RUN+="${pkgs.kmod}/bin/modprobe -b dln2"

        #   ACTION=="add", SUBSYSTEM=="drivers", ENV{DEVPATH}=="/bus/usb/drivers/dln2", \
        #     ATTR{new_id}="1d50 6170 ff"

        #   SUBSYSTEMS=="usb", ATTRS{idVendor}=="16d0", ATTRS{idProduct}=="0753", MODE:="0666"
        #   KERNEL=="ttyACM*", ATTRS{idVendor}=="16d0", ATTRS{idProduct}=="0753", MODE:="0666", ENV{ID_MM_DEVICE_IGNORE}="1"
        # '';
      };

      chrony = {
        enable = true;

        servers = [
          #"timepi.local"
          "time.cloudflare.com"
          "nl.pool.ntp.org"
        ];

        extraConfig = ''
          #   makestep 1.1 100
          #   server 192.168.1.149 iburst minpoll 1 maxpoll 2

          #   pool  nl.pool.ntp.org           iburst  minpoll 4  maxpoll 4
          #   #pool  europe.pool.ntp.org    iburst  minpoll 4  maxpoll 4
          #   #pool  de.pool.ntp.org        iburst  minpoll 4  maxpoll 4

          #   server  ntp0.nl.uu.net  iburst  minpoll 4  maxpoll 4
          #   server  ntp1.nl.uu.net  iburst  minpoll 4  maxpoll 4
          #   server  ntp1.time.nl    iburst  minpoll 4  maxpoll 4
          # '';
      };

      ntp = {
        enable = lib.mkForce false; # true;
        servers = [
          "0.nl.pool.ntp.org"
          "1.nl.pool.ntp.org"
          "2.nl.pool.ntp.org"
          "3.nl.pool.ntp.org"
        ];
      };
    };

    security = {
      audit.enable = lib.mkDefault false;
      auditd.enable = lib.mkDefault false;
      pam = {
        sshAgentAuth.enable = true;
        services.sudo.sshAgentAuth = true;

        loginLimits = [
          {
            domain = "@users";
            item = "rtprio";
            type = "-";
            value = 1;
          }
        ];
      };
      # pam.rssh = {
      #   enable = true;
      #   settings = {
      #     authorized_keys_command = config.services.openssh.authorizedKeysCommand;
      #     authorized_keys_command_user = config.services.openssh.authorizedKeysCommandUser;
      #   };
      # };
      # sudo.enable = false;
      # sudo-rs.enable = true;
    };

    programs = {
      fzf.fuzzyCompletion = true;
      # mosh.enable = true;
      dconf.enable = true;
      sharing.enable = true;
      autojump.enable = true;
      bandwhich.enable = true;
      cpu-energy-meter.enable = pkgs.stdenvNoCC.hostPlatform.isx86_64;
      flashrom.enable = true;
      flashprog.enable = true;
      git-worktree-switcher.enable = true;
      iftop.enable = true;
      localsend = {
        enable = true;
        openFirewall = true;
      };

      oddjobd.enable = true;

      git = {
        enable = true;
        lfs.enable = true;
      };
      # udevil.enable = true;
      usbtop.enable = true;
      wavemon.enable = true;
      trippy.enable = true;
      ydotool.enable = true;
      iotop.enable = true;

      htop = {
        enable = true;
        package = pkgs.htop;
        settings = {
          show_program_path = false;
          hide_xkernel_threads = true;
          hide_userland_threads = true;
          screen_tabs = true;
        };
      };

      ssh = {
        # startAgent = true;
        # forwardX11 = true;
        # extraConfig = ''
        #  ForwardAgent yes
        # '';
        # kexAlgorithms = config.services.openssh.settings.KexAlgorithms;
      };

      nix-ld = {
        enable = lib.mkDefault true;
        libraries = with pkgs;
          [
            # keep-sorted start
            acl
            attr
            bzip2
            dbus
            expat
            fontconfig
            freetype
            fuse3
            glibc
            icu
            libnotify
            libsecret
            libsecret.dev
            libsodium
            libssh
            libunwind
            libusb1.dev
            libusb1.out
            libuuid
            libxml2_13.dev
            libxml2_13.out
            ncurses6
            ncurses6.dev
            nspr
            nss
            sqlite
            sqlite.dev
            stdenv.cc.cc
            systemd
            systemdLibs
            util-linux
            zlib
            zstd
            # keep-sorted end
          ]
          ++ lib.optionals (config.hardware.graphics.enable) [
            # keep-sorted start
            alsa-lib
            at-spi2-atk
            at-spi2-core
            atk
            cairo
            cups
            gdk-pixbuf
            glib
            gtk3
            libGL
            libappindicator-gtk3
            libdrm
            libglvnd
            libpulseaudio
            libxkbcommon
            mesa
            pango
            pipewire
            vulkan-loader
            # keep-sorted end
          ];
      };

      zsh = {
        enable = true;
        vteIntegration = true;

        # interactiveShellInit = ''
        #   # XDG_SESSION_TYPE=tty
        #   if [[ "$XDG_SESSION_TYPE" == "tty" ]]; then
        #     if [[ -z "$ZELLIJ" ]]; then
        #       if [[ "$ZELLIJ_AUTO_ATTACH" == "true" ]]; then
        #         zellij attach -c
        #       else
        #         zellij
        #       fi

        #       if [[ "$ZELLIJ_AUTO_EXIT" == "true" ]]; then
        #         exit
        #       fi
        #     fi
        #   fi
        # '';
      };
      mtr.enable = true;
      command-not-found.enable = false;
    };

    hardware = {
      enableAllFirmware = lib.mkDefault true;
      enableRedistributableFirmware = lib.mkDefault true;
      firmware = [pkgs.wireless-regdb];

      sensor.hddtemp = lib.mkIf (pkgs.stdenvNoCC.hostPlatform.isx86_64 && false) {
        enable = true;
        drives = ["/dev/disk/by-path/*"];
      };
      libftdi.enable = true;
      # mcelog.enable = true;
      # rasdaemon.enable = true;

      # usbStorage.manageShutdown = true;
    };

    networking = {
      firewall = {
        enable = lib.mkDefault true;
      };

      networkmanager = {
        enable = lib.mkDefault true;

        wifi = {
          scanRandMacAddress = lib.mkDefault true;
        };
        plugins = with pkgs; [
          networkmanager-ssh
        ];
      };

      # timeServers = ["192.168.9.49"];

      useNetworkd = lib.mkIf config.networking.networkmanager.enable false;
    };
  };
}
