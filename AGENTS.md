# AGENTS.md — NixOS Configurations Guide

This repository is a **Nix flake** for managing NixOS, nix-darwin, and home-manager configurations.

## Targets

| Host            | Type          | Attribute                                    | System            |
|-----------------|---------------|----------------------------------------------|-------------------|
| `miku`          | NixOS         | `nixosConfigurations.miku`                   | `x86_64-linux`    |
| `shiki`         | nix-darwin    | `darwinConfigurations."shiki"`               | `aarch64-darwin`  |

---

## NixOS — Build, Switch, Boot

The Justfile auto-detects OS and wraps `nixos-rebuild` / `darwin-rebuild`:

```
nix-management-cmd := if os() == "macos" { "sudo darwin-rebuild" } else { "sudo nixos-rebuild" }
```

### Build only (does not activate)

```bash
just build
# Equivalent: sudo nixos-rebuild build --flake .
```

### Switch (build + activate, add to bootloader)

```bash
just switch
# Equivalent: sudo nixos-rebuild switch --flake .
```

### Boot (build + set as default boot entry, activate next boot)

```bash
just boot
# Equivalent: sudo nixos-rebuild boot --flake .
```

### Build a specific flake output directly

```bash
# Build the miku toplevel (system closure)
nix build .#nixosConfigurations.miku.config.system.build.toplevel
```

---

## nix-darwin — Build, Switch

Run these **on the Mac (shiki)**:

```bash
# Build only
sudo darwin-rebuild build --flake .

# Switch (build + activate)
sudo darwin-rebuild switch --flake .

# Rollback
sudo darwin-rebuild switch --rollback
```

---

## Flake Update

```bash
# Update all inputs (`tack update`) and helium
just update

# Full update + boot into new system
just up
```

---

## Important Notes

- **`build`, `switch`, and `boot` targets `git add .` first** — Nix flakes only see tracked files, so this is done automatically by the Justfile.
- **Dotfiles** live in `dotfiles/`, which mirrors the layout of `$HOME` (e.g. `dotfiles/.config/niri` → `~/.config/niri`). `modules/cli/dotfiles.nix` defines named groups of paths and symlinks the selected ones with `mkOutOfStoreSymlink`, so edits in the checkout apply without a rebuild. Hosts and features opt in with `treelar.dotfiles.groups = ["desktop" "mise"];`; add new groups/paths to the `groups` attrset in that module. The checkout location defaults to `${config.home.homeDirectory}/.flake` and can be overridden with `treelar.dotfiles.root` (an absolute path; interpolate `config.home.homeDirectory` yourself).
- **Agenix secrets** are managed via [agenix](https://github.com/ryantm/agenix). Ensure secrets are decrypted before building.
- **DMS wallpapers** are declarative on `miku` via `treelar.dms.wallpaper` (`modules/desktop/dms.nix`). It applies `dms ipc call wallpaper setFor <output> <path>` for each declared output during activation and from a user unit after `dms.service` starts (activation alone runs before the graphical session). The images are tracked in `dotfiles/.wallpapers` and linked to `~/.wallpapers` by the `wallpapers` dotfiles group.
- **`system.autoUpgrade`** is configured on `miku` but currently disabled (`enable = false`).
- **`nh clean`** runs weekly on `miku` to garbage-collect old system generations (`--keep-since 4d --keep 3`).
- **Limine** is the bootloader on `miku` (`hosts/miku/limine.nix`), styled after treelar.xyz; it chainloads the Windows Boot Manager from the ESP.
- **nix-darwin on shiki** is configured to use `miku` and `maru` as remote builders (SSH, `nix.buildMachines`).
- **`nh`** is enabled on `miku` via `programs.nh`, pointing at the checkout in `~/.flake`; it is also in the devshell.

---

## File Structure

```
.flake/
├── flake.nix                  # Entry point only: mkFlake + import-tree ./modules
├── .tack/                     # Pinned inputs (pins.toml, pins.lock.json); there is no flake.lock
├── Justfile                   # Convenience targets (build, switch, boot, update)
├── hosts/                     # Plain NixOS / nix-darwin modules, one directory per machine
│   ├── miku/                  #   default.nix (system), home.nix (user), hardware, limine, zfs, nix-ld
│   └── shiki/                 #   default.nix (system), home.nix (user), brew
├── modules/                   # Auto-imported flake-parts modules, one feature per file
│   ├── flake/                 #   flake outputs: hosts, packages + overlay, nixpkgs setup, devshell
│   ├── system/                #   base, fonts, home-manager wiring and other system features
│   ├── desktop/               #   hyprland/niri + DMS; gnome and plasma alternatives
│   ├── cli/                   #   shell, git, dotfiles, devtools
│   └── apps/                  #   application bundles (hex, spotify, zed, ...)
├── packages/                  # `callPackage` definitions, wired up in modules/flake/packages.nix
├── dotfiles/                  # Dotfiles, mirroring the $HOME layout
└── scripts/                   # Misc scripts
```

### How modules work

This is a partial [dendritic](https://github.com/mightyiam/dendritic) layout: features live in `modules/`, machine-specific settings in `hosts/`.

- Every `.nix` file under `modules/` is a **flake-parts module**, not a NixOS module, and is imported automatically. Paths containing `/_` are skipped, so helpers are named like `_package.nix`.
- A feature registers itself as `flake.modules.<class>.<name>`, where class is `nixos`, `darwin`, `homeManager` or `generic` (any class). Files can be moved or renamed freely. Several files may contribute to one name (e.g. `desktop`).
- Hosts import features by name: `imports = with inputs.self.modules.nixos; [desktop shell];`. Importing a feature turns it on; don't add `enable` options for that.
- A feature with a system half and a home half has the system half pull in the other through `home-manager.sharedModules`, so hosts import it once (see `modules/apps/hex.nix`).
- Registry modules are **not deduplicated**: import each at most once per host, including through other features (`base` already imports `fonts`; `devtools` already imports `devtools-core`, `zed` and `dev-apps`).
- Don't name a feature after a module argument (`user`, `pkgs`, `inputs`, ...): the argument shadows it inside `with inputs.self.modules.nixos; [...]`.
- To add a host, create `hosts/<name>/{default,home}.nix` and an entry in `modules/flake/hosts.nix`. The directory name must equal `networking.hostName`.

CI (`.github/workflows/eval.yml`) evaluates both hosts on every push to `master` and on pull requests.
