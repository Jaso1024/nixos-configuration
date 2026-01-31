{ config, lib, pkgs, ... }:

{
  options.modules.home.development.python.enable = lib.mkEnableOption "Python development tools";

  config = lib.mkIf config.modules.home.development.python.enable {
    home.packages = [
      pkgs.python312
      pkgs.python312Packages.huggingface-hub
    ];
  };
}
