{ config, lib, pkgs, ... }:

{
  options.modules.system.gaming.enable = lib.mkEnableOption "Steam and gaming support";

  config = lib.mkIf config.modules.system.gaming.enable {
    programs.steam.enable = true;
  };
}
