{ config, lib, pkgs, ... }:

{
  options.modules.home.wayland.fuzzel.enable = lib.mkEnableOption "Fuzzel application launcher";

  config = lib.mkIf config.modules.home.wayland.fuzzel.enable {
    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "JetBrainsMono Nerd Font:size=12";
          terminal = "kitty";
          layer = "overlay";
          border-radius = 0;
          border-width = 1;
        };
        border = {
          width = 1;
          radius = 0;
        };
        colors = {
          background = "1e1e2eee";
          text = "e0def4ff";
          match = "9ccfd8ff";
          selection = "2a2a35ff";
          selection-text = "e0def4ff";
          border = "6e6a86ff";
        };
      };
    };
  };
}
