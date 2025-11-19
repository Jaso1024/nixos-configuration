{ config, lib, pkgs, ... }:

{
  options.modules.home.scripts.hidpi.enable = lib.mkEnableOption "HiDPI launcher scripts";

  config = lib.mkIf config.modules.home.scripts.hidpi.enable {
    home.packages = [
      (pkgs.writeShellScriptBin "steam-hidpi" ''
        #!/usr/bin/env bash
        scale="''${1:-1.25}"
        export STEAM_FORCE_DESKTOPUI_SCALING="$scale"
        exec steam "$@"
      '')
      (pkgs.writeShellScriptBin "zoom-hidpi" ''
        #!/usr/bin/env bash
        scale="''${1:-1.25}"
        export QT_AUTO_SCREEN_SCALE_FACTOR=0
        export QT_SCALE_FACTOR_ROUNDING_POLICY=PassThrough
        export QT_SCALE_FACTOR="$scale"
        export QT_QPA_PLATFORM=wayland;xcb
        exec zoom "$@"
      '')
    ];
  };
}
