{ ... }:
{
  flake.homeModules.gradle =
    {
      host,
      lib,
      config,
      ...
    }:
    let
      gradleProperties = host.gradle or { };
    in
    {
      programs.gradle = {
        enable = true;
        home = lib.removePrefix "${config.home.homeDirectory}/" "${config.xdg.dataHome}/gradle";
        settings = lib.mkMerge [
          {
            "org.gradle.jvmargs" = "-Xmx2048m";
          }
          gradleProperties
        ];
      };
    };
}
