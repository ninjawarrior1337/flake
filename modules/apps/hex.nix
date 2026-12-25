{inputs, ...}: {
  # Kept separate from `default` so hosts that don't ask for Hex never
  # evaluate it (the upstream package is x86_64-linux only).
  flake.overlays.hex = final: prev:
    prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
      hex = inputs.hex.packages.x86_64-linux.default.overrideAttrs (old: {
        # Hex's dev branch currently has one UI test that fails inside the
        # Nix sandbox: rune_ui::tests::the_wheel_scrolls_the_model_picker
        # panics with "no element model-scroll". Keep the rest of the
        # suite; drop this once the input is bumped past the upstream fix.
        checkFlags =
          (old.checkFlags or [])
          ++ [
            "--skip"
            "rune_ui::tests::the_wheel_scrolls_the_model_picker"
          ];
      });
    };

  flake.modules.nixos.hex = {pkgs, ...}: {
    imports = [inputs.hex.nixosModules.hex];

    nixpkgs.overlays = [inputs.self.overlays.hex];

    programs.hex = {
      enable = true;
      # Test-fixed build, see `overlays.hex` above.
      package = pkgs.hex;
    };

    home-manager.sharedModules = [inputs.self.modules.homeManager.hex];
  };

  flake.modules.homeManager.hex = {pkgs, ...}: {
    imports = [inputs.hex.homeManagerModules.hex];

    programs.hex = {
      enable = true;
      # Test-fixed build, see `overlays.hex` above.
      package = pkgs.hex;
      # Start `hex service` with the graphical session (niri/hyprland both
      # activate graphical-session.target).
      autostart = true;
    };
  };
}
