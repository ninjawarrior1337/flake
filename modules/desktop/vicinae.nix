# Vicinae launcher as a systemd user service, so it can live in the protected
# session.slice (see ./memory-pressure.nix) instead of a niri-spawn scope.
#
# Apps it launches must not stay in its cgroup, or they would be protected too:
# `launchPrefix` in dotfiles/.config/vicinae/settings.json gives each one its
# own scope in app.slice.
#
# Hyprland is started without graphical-session.target here, so it still
# spawns vicinae itself (dotfiles/.config/hypr/hyprland.lua).
{
  flake.modules.nixos.desktop = {pkgs, ...}: {
    systemd.packages = [pkgs.vicinae];

    systemd.user.services.vicinae = {
      wantedBy = ["graphical-session.target"];
      # Keep the session's PATH; launched apps inherit it.
      enableDefaultPath = false;
      serviceConfig.Slice = "session.slice";
    };
  };
}
