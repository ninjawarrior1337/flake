{
  flake.modules.nixos.nvidia = {
    config,
    inputs,
    lib,
    pkgs,
    ...
  }: {
    services.xserver.videoDrivers = ["nvidia"];

    hardware.graphics = {
      enable = true;
      extraPackages = with pkgs; [
        libva-vdpau-driver
        libvdpau-va-gl
        vulkan-loader
        vulkan-validation-layers
        vulkan-extension-layer
      ];
      enable32Bit = true;
    };

    environment.systemPackages = with pkgs; [
      nvtop
      nvidia-vaapi-driver
    ];

    hardware.nvidia-container-toolkit.enable = true;

    # Required for nvidia-vaapi-driver to be picked up by Chromium/Firefox.
    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      NVD_BACKEND = "direct";
    };

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false;
      powerManagement.finegrained = false;
      open = lib.mkDefault false;
      nvidiaSettings = true;
      # Stops failed GPU VA mappings from corrupting the open module's
      # DevMemoryTable, which freezes the whole desktop.
      # Remove once NVIDIA/open-gpu-kernel-modules#1542 is merged.
      package = config.boot.kernelPackages.nvidiaPackages.latest.overrideAttrs (old: {
        passthru =
          old.passthru
          // {
            open = old.passthru.open.overrideAttrs (o: {
              patches =
                (o.patches or [])
                ++ [
                  (pkgs.fetchurl {
                    url = "https://github.com/NVIDIA/open-gpu-kernel-modules/commit/4e49e2a954817b8a76e1a9cc866f260ea0f93351.patch";
                    hash = "sha256-iGe2P4mx7oTsJQysPXwvz5MB1YCZiX04LiNd5+yqYQk=";
                  })
                ];
            });
          };
      });
    };
  };
}
