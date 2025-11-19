{ config, lib, pkgs, ... }:

{
  options.modules.home.applications.communication.enable = lib.mkEnableOption "Communication apps (Signal, Zoom)";

  config = lib.mkIf config.modules.home.applications.communication.enable {
    home.packages = [
      pkgs.signal-desktop
      pkgs.zoom-us
    ];
  };
}
