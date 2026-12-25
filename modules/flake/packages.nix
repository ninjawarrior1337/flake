# Packages defined in this repo, exposed both as flake outputs and through
# `overlays.default` (i.e. as `pkgs.<name>` on every host).
{inputs, ...}: let
  mkPackages = pkgs: {
    apple-fonts = pkgs.callPackage ../../packages/fonts/apple.nix {};
    corporate-logo = pkgs.callPackage ../../packages/fonts/corporate-logo.nix {};
    furifont-plex-sans = pkgs.callPackage ../../packages/fonts/furifont {
      base = pkgs.ibm-plex.sans-jp + "/share/fonts/opentype/IBMPlexSansJP-Regular.otf";
      family = "Furifont Plex Sans";
    };
    helium = pkgs.callPackage ../../packages/helium.nix {};
    kagi-cli = pkgs.callPackage ../../packages/kagi-cli {};
  };
in {
  flake.overlays.default = final: prev:
    (mkPackages final)
    // {
      agenix = inputs.agenix.packages.${final.stdenv.hostPlatform.system}.default;
      zen-browser = inputs.zen-browser.packages.${final.stdenv.hostPlatform.system}.default;
    };

  perSystem = {
    pkgs,
    lib,
    system,
    ...
  }: let
    isx86_64Linux = system == "x86_64-linux";
    isLinux = pkgs.stdenv.hostPlatform.isLinux;
    sharedPackages = mkPackages pkgs;
  in {
    packages =
      {
        inherit (sharedPackages) apple-fonts corporate-logo furifont-plex-sans;
        update-helium = pkgs.writeShellApplication {
          name = "update-helium";
          runtimeInputs = with pkgs; [
            jq
            curl
            gnused
          ];
          text = builtins.readFile ../../scripts/update-helium.sh;
        };
      }
      # The upstream Helium build is an x86_64 AppImage.
      // lib.optionalAttrs isx86_64Linux {
        helium = sharedPackages.helium;
      }
      # kagi-cli only declares Linux support.
      // lib.optionalAttrs isLinux {
        inherit (sharedPackages) kagi-cli;
      };
  };
}
