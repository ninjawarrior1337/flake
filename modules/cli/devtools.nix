# Everything in ./devtools-core.nix plus the interactive/GUI dev stack. Import
# `devtools-core` instead on hosts that should stay lean (servers, VMs, remote builders).
{inputs, ...}: {
  flake.modules.homeManager.devtools = {pkgs, ...}: {
    imports = with inputs.self.modules.homeManager; [
      devtools-core
      zed
      dev-apps
    ];

    home.packages = with pkgs; [
      postgresql
    ];
  };
}
