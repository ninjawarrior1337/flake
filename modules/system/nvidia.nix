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
      package = config.boot.kernelPackages.nvidiaPackages.latest;
    };
  };
}
