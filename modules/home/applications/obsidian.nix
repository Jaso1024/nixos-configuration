{ config, lib, pkgs, ... }:

{
  options.modules.home.applications.obsidian.enable = lib.mkEnableOption "Obsidian note-taking app with purge service";

  config = lib.mkIf config.modules.home.applications.obsidian.enable {
    home.packages = [ pkgs.obsidian ];

    # Obsidian purge: daily remove any files/folders with "untitled" in the name under your vault
    systemd.user.services.obsidian-purge-untitled = {
      Unit.Description = "Purge 'untitled' items in Obsidian vault";
      Service = {
        Type = "oneshot";
        Environment = [
          "OBSIDIAN_ROOT=/home/jaso1024/Documents/code/everything"
          "DELETE_MODE=trash"
        ];
        ExecStart = "${pkgs.writeShellScript "obsidian-purge-untitled" ''
          #!/usr/bin/env bash
          set -euo pipefail

          ROOT="''${OBSIDIAN_ROOT:-\"$HOME/Documents/code/everything\"}"
          if [[ -z "$ROOT" || "$ROOT" == "/" || "$ROOT" == "$HOME" ]]; then
            echo "Refusing to operate on unsafe ROOT: '$ROOT'" >&2
            exit 1
          fi
          if [[ ! -d "$ROOT" ]]; then
            echo "Obsidian root not found: $ROOT (nothing to do)"
            exit 0
          fi

          # Count matches (NULs)
          COUNT="$(find "$ROOT" -mindepth 1 -depth -iname '*untitled*' -print0 | tr -cd '\0' | wc -c || true)"

          if [[ "''${DRY_RUN:-0}" != "0" ]]; then
            if [[ "$COUNT" -eq 0 ]]; then
              echo "No matching items in $ROOT"
              exit 0
            fi
            echo "Would remove $COUNT item(s):"
            find "$ROOT" -mindepth 1 -depth -iname '*untitled*' -print0 | tr '\0' '\n' || true
            exit 0
          fi

          if [[ "$COUNT" -eq 0 ]]; then
            echo "No matching items in $ROOT"
            exit 0
          fi

          if [[ "''${DELETE_MODE:-trash}" == "trash" ]]; then
            "${pkgs.trash-cli}/bin/trash-put" --version >/dev/null 2>&1 || true
            find "$ROOT" -mindepth 1 -depth -iname '*untitled*' -print0 | xargs -0 -r -n1 -- "${pkgs.trash-cli}/bin/trash-put" --
          else
            find "$ROOT" -mindepth 1 -depth -iname '*untitled*' -print0 | xargs -0 -r -n1 -- rm -rf --
          fi

          echo "Removed $COUNT item(s) from $ROOT"
        ''}";
      };
      Install.WantedBy = [ "default.target" ];
    };

    systemd.user.timers.obsidian-purge-untitled = {
      Unit.Description = "Daily purge of 'untitled' items in Obsidian vault";
      Timer = {
        OnCalendar = "daily";
        Persistent = true;
        RandomizedDelaySec = "20m";
        Unit = "obsidian-purge-untitled.service";
      };
      Install.WantedBy = [ "timers.target" ];
    };
  };
}
