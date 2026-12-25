# Bluetooth, printers, tablets, smart cards and other attached devices.
{
  flake.modules.nixos.peripherals = {
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    services.blueman.enable = true;

    # Enable CUPS to print documents.
    services.printing.enable = true;

    services.pcscd.enable = true;

    hardware.opentabletdriver.enable = true;
    hardware.flipperzero.enable = true;

    # Grant the logged-in user access to Wacom tablets and the OpenTabletDriver
    # (0ac3:ff0f) USB device via systemd-logind's uaccess tagging.
    services.udev.extraRules = ''
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="056a", TAG+="uaccess"
      SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0ac3", ATTR{idProduct}=="ff0f", TAG+="uaccess"
    '';
  };
}
