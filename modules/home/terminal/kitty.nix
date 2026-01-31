{ config, lib, pkgs, ... }:

{
  options.modules.home.terminal.kitty.enable = lib.mkEnableOption "Kitty terminal emulator";

  config = lib.mkIf config.modules.home.terminal.kitty.enable {
    programs.kitty = {
      enable = true;
      extraConfig = ''
        include ${pkgs.kitty-themes}/share/kitty-themes/themes/Monokai_Pro_(Filter_Spectrum).conf
      '';
      font = { name = "JetBrainsMono Nerd Font"; size = 12; };
      settings = {
        shell = "zsh";
        confirm_os_window_close = 0;
        enable_audio_bell = false;
        cursor_shape = "block";
        cursor_trail = 12;
        cursor_trail_decay = "0.10 0.30";
        cursor_trail_start_threshold = 2;
        background_opacity = "0.6";
        background_blur = 0;
      };
    };

    home.sessionVariables.TERMINAL = "kitty";
  };
}
