{ config, lib, pkgs, ... }:

{
  options.modules.home.applications.keepassxc.enable = lib.mkEnableOption "KeePassXC password manager";

  config = lib.mkIf config.modules.home.applications.keepassxc.enable {
    home.packages = [ pkgs.keepassxc ];

    xdg.mimeApps.defaultApplications = {
      "application/x-keepass2" = [ "org.keepassxc.KeePassXC.desktop" ];
    };
  };
}
