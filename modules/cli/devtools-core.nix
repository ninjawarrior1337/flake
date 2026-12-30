# Baseline dev tooling, installed on every host that imports the devtools set
# (`devtools` in ./devtools.nix includes it).
{
  flake.modules.homeManager.devtools-core = {
    pkgs,
    lib,
    ...
  }: let
    inherit (pkgs.stdenv.hostPlatform) isDarwin isAarch64;

    # nixpkgs' mise before 2026.12.2 uses Secure Transport on macOS, which stops at TLS 1.2.
    # tuf-repo-cdn.sigstore.dev now requires TLS 1.3, so every aqua:/npm: tool with
    # attestations or provenance fails to install (jdx/mise#16409). Until nixpkgs ships the
    # fix, take the official release binary, which uses rustls. The check falls back to
    # nixpkgs' package by itself once it is new enough; delete this block then.
    mise =
      if isDarwin && isAarch64 && lib.versionOlder pkgs.mise.version "2026.12.2"
      then let
        version = "2026.12.7";
        src = pkgs.fetchurl {
          url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-macos-arm64.tar.gz";
          hash = "sha256-fL0FWCgu8hRgFEteDxKksv3PK8hrlY3YH38qIebbaow=";
        };
      in
        pkgs.runCommand "mise-${version}"
        {
          inherit version;
          meta.mainProgram = "mise";
        }
        ''
          tar xzf ${src}
          mkdir -p $out/share
          mv mise/bin $out/bin
          mv mise/man $out/share/man
        ''
      else pkgs.mise;
  in {
    home.packages = with pkgs;
      [
        ripgrep
        fd
        jujutsu
        gh
        forgejo-cli
        nixd
        alejandra
        hyperfine
        typst
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        gcc
      ];

    # mise's rust backend drives rustup, which installs into ~/.cargo/bin.
    home.sessionPath = ["$HOME/.cargo/bin"];

    programs.mise = {
      enable = true;
      package = mise;
      enableZshIntegration = true;
    };
  };
}
