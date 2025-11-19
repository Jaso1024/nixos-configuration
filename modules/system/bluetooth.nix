{ config, lib, pkgs, ... }:

{
  options.modules.system.bluetooth.enable = lib.mkEnableOption "Bluetooth support";

  config = lib.mkIf config.modules.system.bluetooth.enable {
    # Enable bluetooth
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    services.blueman.enable = true;
  };
}
