{ config, lib, pkgs, ... }:

{
  options.modules.home.applications.nautilus.enable = lib.mkEnableOption "Nautilus file manager";

  config = lib.mkIf config.modules.home.applications.nautilus.enable {
    home.packages = [ pkgs.nautilus ];
  };
}
