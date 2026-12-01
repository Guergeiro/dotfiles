{ inputs, ... }:
{
  flake.homeModules.ssh =
    {
      host,
      lib,
      config,
      ...
    }:
    let
      inherit (inputs) nix-secrets;
    in
    {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        includes = [
          "${config.home.homeDirectory}/.colima/ssh_config"
        ];
        settings = lib.mkMerge [
          host.sshConfig or { }
          {
            "*" = {
              ForwardAgent = false;
              Compression = false;
              ServerAliveInterval = 0;
              ServerAliveCountMax = 3;
              HashKnownHosts = false;
              UserKnownHostsFile = "${config.home.homeDirectory}/.ssh/known_hosts";
              ControlMaster = "no";
              ControlPath = "${config.home.homeDirectory}/.ssh/master-%r@%n:%p";
              ControlPersist = "no";

              AddKeysToAgent = "yes";
            };
          }
        ];
      };

      home.file = lib.genAttrs [ "id_ed25519.pub" "sign_key.pub" ] (name: {
        source = "${nix-secrets}/${name}";
        target = "./.ssh/${name}";
        force = true;
      });

      programs.keychain = {
        enable = true;
        enableBashIntegration = true;
        keys = [
          config.age.secrets.id_ed25519.path
        ];
      };
    };
}
