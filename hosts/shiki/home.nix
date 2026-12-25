{
  pkgs,
  inputs,
  ...
}: {
  imports = with inputs.self.modules.homeManager; [
    git
    dotfiles
    cli
    devtools
  ];

  # Only the shared mise config; desktop dotfiles are Linux-only.
  treelar.dotfiles.groups = ["mise"];

  home.packages = with pkgs; [
    osu-lazer-bin
  ];

  home.stateVersion = "24.11";
}
