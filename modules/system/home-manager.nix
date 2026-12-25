{inputs, ...}: let
  shared = {
    config,
    user,
    ...
  }: {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.extraSpecialArgs = {inherit inputs;};
    home-manager.backupFileExtension = "bak";

    # Per-host user config, selected by hostname.
    home-manager.users.${user} = import ../../hosts/${config.networking.hostName}/home.nix;
  };
in {
  flake.modules.nixos.home-manager.imports = [
    shared
    inputs.home-manager.nixosModules.home-manager
  ];

  flake.modules.darwin.home-manager.imports = [
    inputs.home-manager.darwinModules.home-manager
    shared
  ];
}
