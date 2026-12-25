{
  flake.modules.nixos.tailscale = {
    services.tailscale.enable = true;

    # Trust the Tailnet — Tailnet peers are already authenticated/encrypted
    # via WireGuard, so don't filter them like the open LAN/WAN.
    networking.firewall.trustedInterfaces = ["tailscale0"];
    # Open UDP 41641 for reliable Tailscale direct connections
    # (otherwise peers fall back to slow DERP relays).
    services.tailscale.openFirewall = true;
  };
}
