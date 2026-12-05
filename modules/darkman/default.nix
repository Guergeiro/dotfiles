{ ... }:
{
  flake.homeModules.darkman =
    { pkgs, ... }:
    {
      services.darkman = {
        enable = pkgs.stdenv.hostPlatform.isLinux;
        settings = {
          lat = 38.74;
          lng = -9.20;
          usegeoclue = false;
        };
      };
    };
}
