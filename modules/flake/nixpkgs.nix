# nixpkgs setup shared by every host, NixOS and darwin alike.
{inputs, ...}: {
  flake.modules.generic.nixpkgs = {
    nix.settings.nix-path = ["nixpkgs=${inputs.nixpkgs}"];
    nixpkgs.config.allowUnfree = true;
    nixpkgs.overlays = [
      inputs.self.overlays.default
      # Built with llm-agents' own nixpkgs, not ours (overlays.shared-nixpkgs):
      # its fixed-output hashes, such as t3code's pnpm deps, only match there.
      (final: _prev: {
        llm-agents = inputs.llm-agents.packages.${final.stdenv.hostPlatform.system};
      })
    ];
  };
}
