{ config, lib, pkgs, ... }:

{
  options.modules.system.boot.enable = lib.mkEnableOption "bootloader configuration";

  config = lib.mkIf config.modules.system.boot.enable {
    # Bootloader
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
  };
}
