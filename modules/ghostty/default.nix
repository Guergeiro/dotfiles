{ ... }:
let
  fontFamily = "FantasqueSansM Nerd Font";
  style = "Bold";
in
{
  flake.homeModules.ghostty =
    { pkgs, ... }:
    let
      fontSize = if pkgs.stdenv.hostPlatform.isDarwin then 21 else 16;
    in
    {
      programs.ghostty = {
        enable = true;
        package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
        enableBashIntegration = true;
        enableZshIntegration = pkgs.stdenv.hostPlatform.isDarwin;
        clearDefaultKeybinds = true;
        settings = {
          theme = "Dracula";
          font-family = fontFamily;
          font-size = fontSize;
          font-style = style;
          font-style-bold = style;
          font-style-italic = style;
          font-style-bold-italic = style;
          font-feature = "-calt, -liga, -dlig";
          cursor-style = "block";
          cursor-style-blink = true;
          shell-integration-features = "no-cursor";
          window-padding-x = 0;
          window-padding-y = 0;
          keybind = [
            "ctrl+shift+v=paste_from_clipboard"
            "ctrl+shift+c=copy_to_clipboard"
            "ctrl+==increase_font_size:1"
            "ctrl+-=decrease_font_size:1"
          ];
        };
      };
    };
}
