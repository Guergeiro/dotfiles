{ inputs, ... }:
{
  flake.homeModules.rofi = { pkgs, ... }: {
    programs.rofi = {
      enable = pkgs.stdenv.hostPlatform.isLinux;
      theme = "${inputs.rofi-dracula}/theme/config1.rasi";
      settings = {
        matching = "fuzzy";
        sort-method = "fzf";
        sort = true;
        font = "FantasqueSansM Nerd Font";
      };
    };
  };
}
