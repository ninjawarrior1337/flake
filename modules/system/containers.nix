{
  flake.modules.nixos.containers = {
    pkgs,
    user,
    ...
  }: {
    virtualisation = {
      docker = {
        enable = true;
      };
      podman = {
        enable = true;
        defaultNetwork.settings.dns_enabled = true;
      };
      # waydroid.enable = true;
    };

    users.users.${user}.extraGroups = ["docker"];

    environment.systemPackages = [pkgs.distrobox];
  };
}
