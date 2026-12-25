{inputs, ...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    imports = [inputs.luciole.nixosModules.default];

    home-manager.sharedModules = [inputs.self.modules.homeManager.desktop];

    programs.luciole.enable = true;

    nix.settings = {
      extra-substituters = ["https://noctalia.cachix.org"];
      extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
    };

    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    programs.niri = {
      enable = true;
      package = inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri;
    };

    services.gvfs.enable = true;

    # Use Luciole as the FileChooser portal (the niri/hyprland modules supply the
    # rest of each desktop's portal preferences).
    xdg.portal.config = {
      niri."org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      hyprland = {
        default = ["hyprland" "gtk"];
        "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      };
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    services.gnome = {
      gnome-keyring.enable = false; # niri enables it by default; oo7 replaces it
      at-spi2-core.enable = true;
    };

    services.oo7.enable = true;

    systemd.user.services.playerctld = {
      description = "playerctld last player tracking";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.playerctl}/bin/playerctld daemon";
      };
      wantedBy = ["default.target"];
    };

    services.displayManager.gdm.enable = true;
    services.displayManager.defaultSession = "niri";

    programs.dux-shell = {
      enable = true;
    };

    programs.noctalia = {
      enable = false;
      systemd.enable = true;
    };

    environment.systemPackages = with pkgs;
      [
        bibata-cursors
        adwaita-icon-theme
        hyprpaper
        wiremix
        satty
        xwayland-satellite

        wl-clipboard
        pavucontrol
        cliphist
        hyprpicker
        slurp
        grim
        blueman
        hyprls
        playerctl
        kitty
        ghostty
        vicinae
      ]
      ++ (with pkgs; [
        gnome-tweaks
        gnome-text-editor
        evince
        eog
        papers
        seahorse
        showtime
        dconf-editor
        # niri's GlobalShortcuts support goes through xdg-desktop-portal-gnome,
        # which expects GNOME Settings (gnome-control-center) to be installed.
        gnome-control-center
      ]);
  };

  # The wallpaper module itself is in ./dms.nix. `treelar.dotfiles` comes from
  # the `dotfiles` feature, which the host's home config has to import.
  flake.modules.homeManager.desktop = {
    treelar.dotfiles.groups = ["desktop" "wallpapers"];
    treelar.dms.wallpaper.enable = true;
  };
}
