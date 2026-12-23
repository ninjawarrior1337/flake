{
  pkgs,
  lib,
  inputs,
  ...
}: {
  programs.nix-ld.enable = true;

  programs.nix-ld.libraries =
    (pkgs.callPackage (import "${inputs.nixpkgs}/pkgs/build-support/appimage") {}).defaultFhsEnvArgs.multiPkgs pkgs
    # Electron/Chromium runtime deps (e.g. terminal-browser)
    ++ (with pkgs; [
      glib
      gtk3
      nspr
      nss
      atk
      at-spi2-atk
      at-spi2-core
      cups
      dbus
      cairo
      pango
      gdk-pixbuf
      libgbm
      libdrm
      libxkbcommon
      expat
      alsa-lib
      systemd
      mesa
      libGL
      vulkan-loader
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxcb
      # libtinfo.so.6 for the wasi-sdk clang Zed uses to compile grammars
      ncurses
    ]);
}
