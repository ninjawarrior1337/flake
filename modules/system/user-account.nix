# The primary user's account; features add the groups they need themselves.
{
  flake.modules.nixos.user-account = {
    pkgs,
    user,
    ...
  }: {
    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users.${user} = {
      isNormalUser = true;
      description = "Treelar";
      extraGroups = [
        "wheel"
        "dialout"
      ];
      shell = pkgs.zsh;
    };
  };
}
