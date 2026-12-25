# nixpkgs setup shared by every host, NixOS and darwin alike.
{inputs, ...}: {
  flake.modules.generic.nixpkgs = {
    nix.settings.nix-path = ["nixpkgs=${inputs.nixpkgs}"];
    nixpkgs.config.allowUnfree = true;
    nixpkgs.overlays = [
      inputs.self.overlays.default
      inputs.llm-agents.overlays.shared-nixpkgs
    ];
  };
}
