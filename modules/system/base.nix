{inputs, ...}: {
  flake.modules.generic.base = {
    config,
    lib,
    pkgs,
    user,
    ...
  }: {
    imports = [
      inputs.self.modules.generic.fonts
    ];

    services.openssh.enable = true;

    nix.settings = {
      trusted-users = ["root" user];
      experimental-features = ["nix-command" "flakes"];
    };

    environment.systemPackages = with pkgs;
      [
        wget
        just
        fastfetch
        dua
        duf
        micro
        minicom
        htop
        btop
        p7zip
        jq
        file
        zstd
        zip
        unzip
        curl
        dig
        iftop
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        iotop
      ];

    programs.zsh.enable = true;

    security.pki.certificateFiles = [
      ../../EikyuuRootA1.pem
    ];
  };
}
