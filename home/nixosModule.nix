{
  config,
  inputs,
  user,
  ...
}: {
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = {inherit inputs;};
  home-manager.backupFileExtension = "bak";

  # Per-host user config, selected by hostname.
  home-manager.users.${user} = import ../hosts/${config.networking.hostName}/home.nix;
}
