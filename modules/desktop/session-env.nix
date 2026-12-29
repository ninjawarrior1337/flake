# Environment for the whole graphical session. niri-session imports the login
# environment into systemd, so niri, user services (DMS, vicinae) and the apps
# any of them launch all see the same values. A change needs a new login.
#
# LIBVA_DRIVER_NAME (nvidia.nix) and XMODIFIERS (the fcitx5 module) are set
# elsewhere. GTK_IM_MODULE is intentionally unset: GTK3/4 use text-input-v3
# natively.
{
  flake.modules.nixos.desktop.environment.sessionVariables = {
    QT_QPA_PLATFORM = "wayland";
    QT_IM_MODULE = "fcitx";
    SDL_IM_MODULE = "fcitx";
    _JAVA_AWT_WM_NONREPARENTING = "1";

    # Keep GTK4 off the Vulkan renderer: the NVIDIA Vulkan Wayland WSI
    # segfaults inside wl_display dispatch during gdk_vulkan_context_begin_frame.
    GSK_RENDERER = "ngl";

    # Keep in sync with `cursor` in dotfiles/.config/niri/config.kdl.
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "32";
  };
}
