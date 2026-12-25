{pkgs, ...}: {
  imports = [
    ../../home/modules/git.nix
    ../../home/modules/dotfiles.nix
    ../../home/modules/cli.nix
    ../../home/modules/devtools
  ];

  # Only the shared mise config; desktop dotfiles are Linux-only.
  treelar.dotfiles.groups = ["mise"];

  home.packages = with pkgs; [
    osu-lazer-bin
  ];

  home.stateVersion = "24.11";
}
