{ ... }:
{
  flake.homeModules.aerospace =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      programs.aerospace = {
        enable = pkgs.stdenv.hostPlatform.isDarwin;
        launchd.enable = true;
        settings =
          let
            mainKeys = map (key: toString key) (lib.range 1 9);
            secondaryKeys = [
              "q"
              "w"
              "e"
              "r"
              "t"
              "y"
              "u"
              "i"
              "o"
            ];
            allKeys = mainKeys ++ secondaryKeys;
          in
          {
            config-version = 2;
            mode.main.binding = {
              alt-enter = ''
                exec-and-forget open -n "${config.home.homeDirectory}/Applications/Home Manager Apps/Alacritty.app";
              '';
              alt-shift-r = "reload-config";
              alt-f = "layout floating tiling";
              f11 = "macos-native-fullscreen";
            }
            // (lib.genAttrs' allKeys (key: {
              name = "alt-${key}";
              value = "workspace ${key}";
            }))
            // (lib.genAttrs' allKeys (key: {
              name = "alt-shift-${key}";
              value = "move-node-to-workspace ${key}";
            }));
            persistent-workspaces = allKeys;
            gaps.inner.horizontal = 4;
            gaps.inner.vertical = 4;
            on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];
            workspace-to-monitor-force-assignment =
              (lib.genAttrs mainKeys (key: "main")) // (lib.genAttrs secondaryKeys (key: "secondary"));
          };
      };
    };
}
