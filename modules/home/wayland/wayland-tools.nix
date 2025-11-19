{ config, lib, pkgs, ... }:

{
  options.modules.home.wayland.wayland-tools.enable = lib.mkEnableOption "Wayland utilities and tools";

  config = lib.mkIf config.modules.home.wayland.wayland-tools.enable {
    home.packages = with pkgs; [
      wl-clipboard
      wlsunset
      grim
      slurp
      cliphist
      swaybg
    ];

    home.sessionVariables.NIXOS_OZONE_WL = "1";
    home.sessionVariables.WLSUNSET_LAT = "40.7128";
    home.sessionVariables.WLSUNSET_LON = "-74.0060";
    home.sessionVariables.WLSUNSET_TEMP_NIGHT = "5600";
    home.sessionVariables.WLSUNSET_TEMP_DAY = "6500";
  };
}
