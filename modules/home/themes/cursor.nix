{ config, lib, pkgs, ... }:

{
  options.modules.home.themes.cursor.enable = lib.mkEnableOption "Cursor theme configuration";

  config = lib.mkIf config.modules.home.themes.cursor.enable {
    home.pointerCursor = {
      name = "Catppuccin-Latte-Mauve-Cursors";
      package = pkgs.catppuccin-cursors.latteMauve;
      size = 24;
      gtk.enable = true;
      x11.enable = true;
    };

    # Cursor theme: prefer XCursor Catppuccin via Home Manager
    home.sessionVariables = {
      XCURSOR_THEME = "Catppuccin-Latte-Mauve-Cursors";
      XCURSOR_SIZE = "24";
    };
  };
}
