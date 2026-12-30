# Swap left Alt and left Win below the compositor, so apps that read raw
# keycodes (games, Wine, VMs) see the swap too. Don't also swap them with an
# altwin:* XKB option in niri or Hyprland: the two would cancel out.
#
# If a bad config locks up the keyboard, Backspace+Escape+Enter makes keyd quit.
{
  flake.modules.nixos.desktop.services.keyd = {
    enable = true;
    keyboards.default = {
      ids = ["*"];
      settings.main = {
        leftalt = "leftmeta";
        leftmeta = "leftalt";
      };
    };
  };
}
