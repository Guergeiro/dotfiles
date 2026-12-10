{
  flake.homeModules.nh =
    {
      hostname,
      config,
      standalone,
      lib,
      pkgs,
      ...
    }:
    let
      updateCmd = "${lib.getExe pkgs.nh} ${
        if standalone then "home" else (if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "os")
      } switch -H ${hostname}";
    in
    {
      programs.nh = {
        enable = true;
        homeFlake = "${config.home.homeDirectory}/Documents/guergeiro/dotfiles";
        flake = "${config.home.homeDirectory}/Documents/guergeiro/iac";
      };

      home.shellAliases = {
        "update" = updateCmd;
      };
    };
}
