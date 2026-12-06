{ inputs, ... }:
{
  flake.homeModules.librewolf =
    {
      lib,
      pkgs,
      host,
      ...
    }:
    let
      nur = import inputs.nur {
        pkgs = pkgs;
        nurpkgs = import inputs.nixpkgs {
          system = pkgs.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
      };
      inherit (host) username;

      alucard = builtins.fromJSON (
        builtins.readFile "${inputs.firefox-dracula}/Addon/light/manifest.json"
      );
      dracula = builtins.fromJSON (
        builtins.readFile "${inputs.firefox-dracula}/Addon/dark/manifest.json"
      );
    in
    {
      programs.librewolf = {
        enable = true;
        languagePacks = [
          "en-GB"
          "pt-PT"
        ];
        settings = {
          # We manage extensions via nix
          "extensions.autoDisableScopes" = 0;
          "extensions.update.enabled" = false;
          "extensions.update.autoUpdateDefault" = false;

          "extensions.activeThemeID" = "{b743f56d-1cc1-4048-8ba6-f9c2ab7aa54d}";
          "browser.theme.content-theme" = 0;
        };

        globalExtensions = with nur.repos.rycee.firefox-addons; [
          dracula-dark-colorscheme
        ];
        profiles."${username}" = {
          settings = {
            "extensions.autoDisableScopes" = 0;

            "extensions.activeThemeID" = "{b743f56d-1cc1-4048-8ba6-f9c2ab7aa54d}";
            "browser.theme.content-theme" = 0;

            # Reopen windows/tabs
            "browser.toolbars.bookmarks.visibility" = "newtab";
            "browser.startup.page" = 3;

            # Some privacy settings are too hardcore
            "privacy.clearOnShutdown.history" = false;
            "privacy.resistFingerprinting" = false;
            "privacy.clearOnShutdown.cookies" = false;
            "privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
          };
          extensions = {
            force = true;
            packages = with nur.repos.rycee.firefox-addons; [
              ublock-origin
              bitwarden
            ];
            settings = {
              "uBlock0@raymondhill.net" = {
                force = true;
                settings = {
                  selectedFilterLists = [
                    "user-filters"
                    "ublock-filters"
                    "ublock-badware"
                    "ublock-privacy"
                    "ublock-quick-fixes"
                    "ublock-unbreak"
                    "easylist"
                    "easyprivacy"
                    "LegitimateURLShortener"
                    "adguard-spyware-url"
                    "urlhaus-1"
                    "curben-phishing"
                    "plowe-0"
                    "fanboy-cookiemonster"
                    "ublock-cookies-easylist"
                    "adguard-cookies"
                    "ublock-cookies-adguard"
                  ];
                };
              };
            };
          };
        };
      };

      # https://wiki.nixos.org/wiki/Default_applications
      xdg.mimeApps.defaultApplications = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        "default-web-browser" = "librewolf.desktop";
        "text/html" = "librewolf.desktop";
        "x-scheme-handler/http" = "librewolf.desktop";
        "x-scheme-handler/https" = "librewolf.desktop";
        "x-scheme-handler/about" = "librewolf.desktop";
        "x-scheme-handler/unknown" = "librewolf.desktop";
      };

      home.sessionVariables.DEFAULT_BROWSER = lib.getExe pkgs.librewolf;

      targets.darwin.search = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin "DuckDuckGo";

      # home.activation.setDefaultBrowser = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
      #   lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      #     echo "Setting default browser to LibreWolf..."

      #     # Create a writeable temporary workspace for compiling this Go package
      #     export GOCACHE=$(mktemp -d)
      #     export GOPATH=$(mktemp -d)
      #     TEMP_WORKSPACE=$(mktemp -d)

      #     # Copy the entire source from the read-only Nix store to our writeable workspace
      #     # This preserves the go.mod, go.sum, and subdirectories
      #     cp -r ${inputs.default-browser}/* "$TEMP_WORKSPACE/"
      #     chmod -R +w "$TEMP_WORKSPACE"

      #     # Run Go from the writeable workspace directory so it resolves dependencies properly
      #     (
      #       cd "$TEMP_WORKSPACE" || exit 1
      #       ${pkgs.go}/bin/go run main.go --identifier org.nixos.librewolf
      #     )

      #     ${pkgs.go}/bin/go clean -modcache
      #     # Clean up all temporary files
      #     rm -rf "$GOCACHE" "$GOPATH" "$TEMP_WORKSPACE"
      #   ''
      # );

      # targets.darwin.defaults."com.apple.LaunchServices/com.apple.launchservices.secure".LSHandlers = [
      #   {
      #     LSHandlerURLScheme = "http";
      #     LSHandlerRoleAll = "org.librewolf.librewolf";
      #   }
      #   {
      #     LSHandlerURLScheme = "https";
      #     LSHandlerRoleAll = "org.librewolf.librewolf";
      #   }
      # ];
    };
}
