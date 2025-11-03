NixOS Flake Setup
=================

This repo defines a flake-driven NixOS configuration with Home Manager.

Quick commands
--------------

- Build and switch on this host:
  - `sudo nixos-rebuild switch --flake .#nixos`

- Dry-run and show diff:
  - `sudo nixos-rebuild switch --flake .#nixos --show-trace --option eval-cache false --dry-run`

- Update inputs (pin new versions) and rebuild:
  - `nix flake update`
  - `sudo nixos-rebuild switch --flake .#nixos`

Layout
------

- `flake.nix` — Inputs and the `nixosConfigurations` output.
- `hosts/nixos/` — System config for host `nixos`.
- `home/jaso1024/home.nix` — Home Manager config for user `jaso1024`.
 

Notes
-----

- Existing legacy `configuration.nix` and `hardware-configuration.nix` are left untouched.
- To migrate fully, copy `hardware-configuration.nix` into `hosts/nixos/` (already done) and use the flake.

 
