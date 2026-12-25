# Sound with pipewire.
{
  flake.modules.nixos.audio = {
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber = {
        extraConfig = {
          "91-suspend-audio-disable" = {
            "monitor.alsa.rules" = [
              {
                matches = [
                  {
                    # Matches all sinks
                    "node.name" = "~alsa_output.*";
                  }
                ];
                actions = {
                  "update-props" = {
                    "session.suspend-timeout-seconds" = 0;
                  };
                };
              }
            ];
          };
        };
      };
      extraConfig.pipewire = {
        "91-raop-discover" = {
          context.modules = [
            {
              name = "libpipewire-module-raop-discover";
              args = {};
            }
          ];
        };
      };
    };
  };
}
