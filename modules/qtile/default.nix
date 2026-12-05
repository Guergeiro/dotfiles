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
      kanshi_exec = [ "qtile cmd-obj -o cmd -f reload_config" ];

      external_id_1 = "CNK107263B";
      external_id_2 = "CNK107262X";
      external_id_3 = "HTHM101954";
      laptop_id = "eDP-1";

      output_external_1 = {
        criteria = "HP Inc. HP E27 G4 ${external_id_1}";
        mode = "1920x1080@60";
      };

      output_laptop = {
        criteria = laptop_id;
        mode = "1920x1200@60";
      };

      output_external_2 = {
        criteria = "HP Inc. HP E27 G4 ${external_id_2}";
        mode = "1920x1080@60";
      };
    in
    {
      xdg.configFile."qtile/" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        source = config.lib.file.mkOutOfStoreSymlink "${qtileDir}/";
        force = true;
        recursive = true;
      };
      xdg.configFile."qtile/monitors.py" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        text = ''
          MONITORS = [
              ("serial", "${external_id_1}"),
              ("serial", "${external_id_2}"),
              ("serial", "${external_id_3}"),
              ("port", "${laptop_id}"),
          ]
        '';
        force = true;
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
              (lib.mergeAttrs output_external_1 { position = "1920,0"; })
              (lib.mergeAttrs output_external_2 { position = "0,0"; })
            ];
          }
          {
            profile.name = "laptop_monitor";
            profile.exec = kanshi_exec;
            profile.outputs = [
              (lib.mergeAttrs output_laptop { position = "0,1080"; })
              {
                criteria = "*";
                position = "0,0";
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
