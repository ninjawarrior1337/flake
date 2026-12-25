{inputs, ...}: let
  specialArgs = {
    inherit inputs;
    user = "ninjawarrior1337";
  };
in {
  flake.nixosConfigurations.miku = inputs.nixpkgs.lib.nixosSystem {
    inherit specialArgs;
    modules = [
      ../../nixos/configurations/miku/configuration.nix
      ../../home/nixosModule.nix
      inputs.home-manager.nixosModules.home-manager
      inputs.self.modules.generic.nixpkgs
      {nixpkgs.overlays = [inputs.self.overlays.hex];}
    ];
  };

  flake.darwinConfigurations.shiki = inputs.nix-darwin.lib.darwinSystem {
    inherit specialArgs;
    modules = [
      ../../nixos/configurations/shiki
      inputs.home-manager.darwinModules.home-manager
      ../../home/nixosModule.nix
      inputs.self.modules.generic.nixpkgs
    ];
  };
}
