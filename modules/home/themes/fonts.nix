{ config, lib, pkgs, ... }:

{
  options.modules.home.themes.fonts.enable = lib.mkEnableOption "Font configuration";

  config = lib.mkIf config.modules.home.themes.fonts.enable {
    home.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      comic-mono
      inter
    ];

    fonts.fontconfig.enable = true;
  };
}
