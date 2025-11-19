{ config, lib, pkgs, ... }:

{
  options.modules.home.applications.gui-apps.enable = lib.mkEnableOption "General GUI applications";

  config = lib.mkIf config.modules.home.applications.gui-apps.enable {
    home.packages = with pkgs; [
      pavucontrol
      wasistlos
      blueman
      networkmanagerapplet
      upower
      libnotify
    ];
  };
}
