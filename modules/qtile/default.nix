{ inputs, ... }:
{
  flake.homeModules.qtile =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      qtileDir = "${inputs.self}/modules/qtile/qtile";
      kanshi_exec = [ ];

      external_1 = {
        id = "CNK107263B";
        width = "1920";
        height = "1080";
        hz = "60";
      };
      external_2 = {
        id = "CNK107262X";
        width = "1920";
        height = "1080";
        hz = "60";
      };
      external_3 = {
        id = "HTHM101954";
        width = "1920";
        height = "1080";
        hz = "120";
      };
      laptop = {
        id = "eDP-1";
        width = "1920";
        height = "1200";
        hz = "60";
      };

      output_external_1 = {
        criteria = "HP Inc. HP E27 G4 ${external_1.id}";
        mode = "${external_1.width}x${external_1.height}@${external_1.hz}";
      };

      output_external_2 = {
        criteria = "HP Inc. HP E27 G4 ${external_2.id}";
        mode = "${external_2.width}x${external_2.height}@${external_2.hz}";
      };
      output_laptop = {
        criteria = laptop.id;
        mode = "${laptop.width}x${laptop.height}@${laptop.hz}";
      };

    in
    {
      xdg.configFile."qtile/" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        source = config.lib.file.mkOutOfStoreSymlink "${qtileDir}/";
        force = true;
        recursive = true;
      };
      xdg.configFile."qtile/constants.py" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        text = ''
          MONITORS = [
              ("serial", "${external_1.id}"),
              ("serial", "${external_2.id}"),
              ("serial", "${external_3.id}"),
              ("port", "${laptop.id}"),
          ]

          MAX_SIZE = 9

          MAIN_KEYS = ["1", "2", "3", "4", "5", "6", "7", "8", "9"]
          SECONDARY_KEYS = ["q", "w", "e", "r", "t", "y", "u", "i", "o"]

          MOD = "mod4"
          ALT = "mod1"
          LSHIFT = "shift"
          CTRL = "control"
          TERMINAL = "${lib.getExe pkgs.ghostty}"
          ROFI = "${lib.getExe pkgs.rofi} -show drun"
          SCREENSHOOTER = "xfce4-screenshooter"
          MONITORTOOL = "xfce4-display-settings"
          DRACULA = "${config.xdg.configHome}/qtile/dracula";
        '';
        force = true;
      };
      xdg.configFile."qtile/dracula/" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        source = "${inputs.qtile-dracula}";
        force = true;
        recursive = true;
      };

      services.clipcat.enable = pkgs.stdenv.hostPlatform.isLinux;
      services.blueman-applet.enable = pkgs.stdenv.hostPlatform.isLinux;
      services.kanshi = {
        enable = pkgs.stdenv.hostPlatform.isLinux;
        settings = [
          {
            profile.name = "undocked";
            profile.exec = kanshi_exec;
            profile.outputs = [
              (lib.mergeAttrs output_laptop { position = "0,0"; })
            ];
          }
          {
            profile.name = "docked";
            profile.exec = kanshi_exec;
            profile.outputs = [
              (lib.mergeAttrs output_laptop { status = "disable"; })
              (lib.mergeAttrs output_external_1 { position = "${external_2.width},-${laptop.height}"; })
              (lib.mergeAttrs output_external_2 { position = "0,-${laptop.height}"; })
            ];
          }
          {
            profile.name = "laptop_monitor";
            profile.exec = kanshi_exec;
            profile.outputs = [
              (lib.mergeAttrs output_laptop { position = "0,0"; })
              {
                criteria = "*";
                position = "0,-${laptop.height}";
              }
            ];
          }
        ];
      };

      home.packages =
        with pkgs;
        lib.mkIf pkgs.stdenv.hostPlatform.isLinux [
          python3Packages.dbus-fast
          python3Packages.iwlib
          python3Packages.pulsectl-asyncio
          python3Packages.xdg

          pavucontrol
          xfce4-taskmanager
          xfce4-screenshooter
          xfce4-power-manager
          xfce4-settings
        ];

      dconf.settings = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };
      home.pointerCursor = {
        enable = pkgs.stdenv.hostPlatform.isLinux;
        name = "Dracula-cursors";
        package = pkgs.dracula-theme;
        size = 16;
      };
      gtk =
        let
          theme = {
            name = "Dracula";
            package = pkgs.dracula-theme;
          };
        in
        {
          enable = pkgs.stdenv.hostPlatform.isLinux;
          cursorTheme = {
            name = "Dracula-cursors";
            package = pkgs.dracula-theme;
          };
          iconTheme = {
            name = "Dracula";
            package = pkgs.dracula-icon-theme;
          };
          theme = theme;
          gtk4.theme = theme;
          gtk3.bookmarks = [
            "file:///${config.home.homeDirectory}/Documents"
            "file:///${config.home.homeDirectory}/Music"
            "file:///${config.home.homeDirectory}/Pictures"
            "file:///${config.home.homeDirectory}/Videos"
            "file:///${config.home.homeDirectory}/Downloads"
          ];
        };

      xdg.portal = {
        enable = pkgs.stdenv.hostPlatform.isLinux;
        extraPortals = [
          pkgs.xdg-desktop-portal-gtk
          pkgs.xdg-desktop-portal-wlr
          pkgs.xdg-desktop-portal-gnome
        ];
        config = {
          common.default = "*";
          qtile."org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
          qtile-wayland = {
            "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
            "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
            "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
          };
        };
      };
    };
}
