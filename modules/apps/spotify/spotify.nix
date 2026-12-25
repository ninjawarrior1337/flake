# Plain Spotify, no spicetify. Mutually exclusive with ./spicetify.nix —
# import one or the other in the host's home.nix.
{
  flake.modules.homeManager.spotify = {pkgs, ...}: {
    home.packages = [(import ./_package.nix {inherit pkgs;})];
  };
}
