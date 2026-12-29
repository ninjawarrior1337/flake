# Keep the desktop responsive when memory runs out, modelled on Fedora:
#   - systemd-oomd kills a runaway app before the machine starts thrashing;
#   - session.slice (niri, Xwayland, PipeWire, DMS, vicinae) keeps its memory while apps
#     are reclaimed first (the job uresourced does on Fedora).
{
  flake.modules.nixos.desktop = {lib, ...}: let
    # The kernel caps a cgroup's protection at what its parents have, so every
    # level from user.slice down to session.slice needs the same values. This
    # is not a reservation: apps can use whatever the session doesn't.
    protection = {
      MemoryMin = "256M"; # never reclaimed
      MemoryLow = "1536M"; # reclaimed only when nothing unprotected is left
    };
  in {
    systemd.oomd = {
      enableSystemSlice = true;
      enableUserSlices = true;
      settings.OOM.DefaultMemoryPressureDurationSec = "20s";
    };

    systemd.slices = {
      # enableUserSlices also watches the whole of user.slice, which would make
      # the compositor a candidate. Like Fedora, only watch the slices inside
      # the user manager.
      user.sliceConfig =
        protection
        // {
          ManagedOOMMemoryPressure = lib.mkForce "auto";
        };

      # Template drop-in for every user-<uid>.slice.
      "user-" = {
        overrideStrategy = "asDropin";
        sliceConfig = protection;
      };
    };

    systemd.services."user@".serviceConfig = protection;

    systemd.user.slices = {
      session = {
        overrideStrategy = "asDropin";
        sliceConfig =
          protection
          // {
            CPUWeight = 500; # default 100
            ManagedOOMMemoryPressure = "auto"; # never kill the session itself
          };
      };

      app = {
        overrideStrategy = "asDropin";
        sliceConfig = {
          # When swap is nearly full, kill the app using the most of it.
          ManagedOOMSwap = "kill";
          # Repeated from enableUserSlices: its drop-in for all slices is also
          # named overrides.conf, so this one replaces it for app.slice.
          ManagedOOMMemoryPressure = "kill";
          ManagedOOMMemoryPressureLimit = "80%";
        };
      };
    };

    # DMS defaults to app.slice. Apps it launches would stay in its cgroup and
    # be protected too, so start each one in its own scope.
    systemd.user.services.dms = {
      environment.DMS_DEFAULT_LAUNCH_PREFIX = "systemd-run --user --scope --collect --quiet --slice=app.slice --";
      serviceConfig = {
        Slice = "session.slice";
        MemoryLow = "640M";
      };
    };

    # Split session.slice's protection explicitly. Otherwise it is shared by
    # usage, and the file cache of vicinae's indexer takes most of it. Keep the
    # sum below `protection`; the rest is left for PipeWire and the like.
    systemd.user.services.niri.serviceConfig = {
      MemoryMin = "192M";
      MemoryLow = "384M";
    };
    systemd.user.services.vicinae.serviceConfig.MemoryLow = "256M";
  };
}
