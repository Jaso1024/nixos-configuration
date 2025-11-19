{ config, lib, pkgs, ... }:

{
  options.modules.home.themes.gtk.enable = lib.mkEnableOption "GTK theme configuration";

  config = lib.mkIf config.modules.home.themes.gtk.enable {
    home.packages = with pkgs; [
      adwaita-icon-theme
      papirus-icon-theme
      # Install both dark and light Catppuccin variants
      (catppuccin-gtk.override {
        accents = [ "mauve" ];
        size = "compact";
        tweaks = [ "rimless" "black" ];
        variant = "mocha";
      })
      (catppuccin-gtk.override {
        accents = [ "mauve" ];
        size = "compact";
        tweaks = [ "rimless" ];
        variant = "latte";
      })
    ];

    gtk = {
      enable = true;
      theme = {
        name = "Catppuccin-Mocha-Compact-Mauve-Dark";
        package = pkgs.catppuccin-gtk.override {
          accents = [ "mauve" ];
          size = "compact";
          tweaks = [ "rimless" "black" ];
          variant = "mocha";
        };
      };
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };
      font = {
        name = "Inter";
        size = 11;
      };
      gtk3.extraConfig = {
        # Don't hardcode dark preference - let theme switcher control this
        gtk-button-images = true;
        gtk-menu-images = true;
        gtk-toolbar-style = "GTK_TOOLBAR_BOTH_HORIZ";
        gtk-toolbar-icon-size = "GTK_ICON_SIZE_LARGE_TOOLBAR";
        gtk-cursor-theme-name = "Catppuccin-Latte-Mauve-Cursors";
        gtk-cursor-theme-size = 24;
      };
      gtk4.extraConfig = {
        # Don't hardcode dark preference - let theme switcher control this
        gtk-cursor-theme-name = "Catppuccin-Latte-Mauve-Cursors";
        gtk-cursor-theme-size = 24;
      };
    };
  };
}
