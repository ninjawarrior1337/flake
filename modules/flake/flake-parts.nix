{inputs, ...}: {
  # Declares `flake.modules.<class>.<name>`, the registry every feature under
  # ./modules adds itself to and hosts import from by name.
  imports = [inputs.flake-parts.flakeModules.modules];

  # `perSystem` outputs (packages, devShell and formatter) for every supported
  # system. Hosts are declared in ./hosts.nix.
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];
}
