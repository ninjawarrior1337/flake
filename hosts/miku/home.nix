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

    chrome
    hacking
    messaging
    multimedia
    # Plain Spotify instead of spicetify: `spotify`
    spicetify
  ];

  # The shared mise config; the `desktop` feature adds its own groups.
  treelar.dotfiles.groups = ["mise"];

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
    # itself is oo7 (services.oo7, see modules/desktop/hyprland.nix).
    libsecret
  ];

  home.stateVersion = "24.05";
}
