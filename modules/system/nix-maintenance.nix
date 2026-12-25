# Store upkeep, trusted users and (auto-)upgrades.
{
  flake.modules.nixos.nix-maintenance = {
    config,
    user,
    ...
  }: {
    nix.settings = {
      auto-optimise-store = true;
      trusted-users = [
        "root"
        "@wheel"
      ];
    };

    system.autoUpgrade = {
      enable = false;
      flake = "github:ninjawarrior1337/flake";
      dates = "3:00";
      flags = [
        "--accept-flake-config"
      ];

      allowReboot = true;
      rebootWindow = {
        lower = "02:00";
        upper = "05:00";
      };
    };

    programs.nh = {
      enable = true;
      flake = "${config.users.users.${user}.home}/.flake";
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 4d --keep 3";
      };
    };
  };
}
