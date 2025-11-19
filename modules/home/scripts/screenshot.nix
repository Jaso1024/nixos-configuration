{ config, lib, pkgs, ... }:

{
  options.modules.home.scripts.screenshot.enable = lib.mkEnableOption "Screenshot utility scripts";

  config = lib.mkIf config.modules.home.scripts.screenshot.enable {
    home.packages = [
      (pkgs.writeShellScriptBin "screenshot-clip" ''
        #!/usr/bin/env bash
        set -euo pipefail
        if grim -g "$(slurp)" - | wl-copy; then
          notify-send "Screenshot" "Selection copied to clipboard" -i camera
        else
          notify-send -u critical "Screenshot failed" "Could not capture selection"
        fi
      '')
    ];
  };
}
