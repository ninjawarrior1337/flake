# Not imported by any host at the moment.
{
  flake.modules.homeManager.firefox = {pkgs, ...}: {
    programs.firefox = {
      enable = true;
    };
  };
}
