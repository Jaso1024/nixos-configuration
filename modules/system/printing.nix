{ config, lib, pkgs, ... }:

{
  options.modules.system.printing.enable = lib.mkEnableOption "CUPS printing support";

  config = lib.mkIf config.modules.system.printing.enable {
    # Enable CUPS to print documents
    services.printing.enable = true;
  };
}
