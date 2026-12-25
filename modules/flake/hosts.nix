{inputs, ...}: let
  specialArgs = {
    inherit inputs;
    user = "ninjawarrior1337";
  };
in {
  flake.nixosConfigurations.miku = inputs.nixpkgs.lib.nixosSystem {
    inherit specialArgs;
    modules = [
      ../../hosts/miku
      inputs.self.modules.nixos.home-manager
      inputs.self.modules.generic.nixpkgs
    ];
  };

  flake.darwinConfigurations.shiki = inputs.nix-darwin.lib.darwinSystem {
    inherit specialArgs;
    modules = [
      ../../hosts/shiki
      inputs.self.modules.darwin.home-manager
      inputs.self.modules.generic.nixpkgs
    ];
  };
}
