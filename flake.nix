{
  description = "Treelar's Flake";

  # Inputs are managed by tack: see .tack/pins.toml (`tack update`, `tack look`).
  #
  # Every file under ./modules is a flake-parts module and is imported
  # automatically; see AGENTS.md for the layout.
  outputs = {self, ...} @ args: let
    pins = (import ./.tack) {overrides = args.tackOverrides or {};};
    # flake-parts derives `inputs'` from `self.inputs`, which is empty here
    # because the real inputs live in tack rather than flake.lock.
    inputs = pins // {self = self // {inputs = pins;};};
  in
    inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}
