{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.hex.homeManagerModules.hex

    ../../home/modules/shell.nix
    ../../home/modules/git.nix
    ../../home/modules/dotfiles.nix
    ../../home/modules/dms.nix

    ../../home/modules/cli.nix
    ../../home/modules/devtools

    ../../home/modules/applications/chrome.nix
    ../../home/modules/applications/hacking.nix
    ../../home/modules/applications/messaging.nix
    ../../home/modules/applications/multimedia.nix
    # Plain Spotify instead of spicetify: ../../home/modules/applications/spotify
    ../../home/modules/applications/spotify/spicetify.nix
  ];

  # Desktop configs plus the shared mise config.
  treelar.dotfiles.groups = ["desktop" "mise" "wallpapers"];

  treelar.dms.wallpaper.enable = true;

  programs.hex = {
    enable = true;
    # Test-fixed build, see `overlays.hex` in flake.nix.
    package = pkgs.hex;
    # Start `hex service` with the graphical session (niri/hyprland both
    # activate graphical-session.target).
    autostart = true;
  };

  home.packages = with pkgs; [
    kagi-cli
    zen-browser
    llm-agents.t3code.unwrapped
    llm-agents.t3code.unwrapped.desktop

    # OpenCode 2 desktop client (wraps the upstream .deb). The `opencode`
    # CLI itself still comes from mise.
    llm-agents.opencode2-desktop
    llm-agents.herdr-app
    llm-agents.herdr-core

    # Upstream flake wraps the release AppImage (x86_64/aarch64 Linux only).
    inputs.metrolist.packages.${stdenv.hostPlatform.system}.default

    # Real-ESRGAN upscaler (CLI + GPUI app).
    inputs.maizou.packages.${stdenv.hostPlatform.system}.default

    # `secret-tool` for Metrolist's saved-login flow; the keyring daemon
    # itself is oo7 (services.oo7, see modules/hyprland).
    libsecret
  ];

  home.stateVersion = "24.05";
}
