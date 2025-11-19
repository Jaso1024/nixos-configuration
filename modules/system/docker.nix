{ config, lib, pkgs, ... }:

{
  options.modules.system.docker.enable = lib.mkEnableOption "Docker virtualization";

  config = lib.mkIf config.modules.system.docker.enable {
    virtualisation.docker.enable = true;
    virtualisation.docker.enableOnBoot = true;
  };
}
