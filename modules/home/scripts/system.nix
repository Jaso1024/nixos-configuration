{ config, lib, pkgs, ... }:

{
  options.modules.home.scripts.system.enable = lib.mkEnableOption "System utility scripts";

  config = lib.mkIf config.modules.home.scripts.system.enable {
    home.packages = [
      (pkgs.writeShellScriptBin "nrs" ''
        #!/usr/bin/env bash
        set -euo pipefail
        cd "$HOME/nixos"
        exec sudo nixos-rebuild switch --flake .#nixos --show-trace
      '')
      (pkgs.writeShellScriptBin "neo" ''
        #!/usr/bin/env bash
        exec fastfetch "$@"
      '')
      (pkgs.writeShellScriptBin "typr" ''
        #!/usr/bin/env bash
        exec ttyper "$@"
      '')
      (pkgs.writeShellScriptBin "operge" ''
        #!/usr/bin/env bash
        set -euo pipefail
        systemctl --user restart obsidian-purge-untitled.service
        sleep 1
        journalctl --user -u obsidian-purge-untitled -n 20 -e --no-pager || true
      '')
    ];
  };
}
