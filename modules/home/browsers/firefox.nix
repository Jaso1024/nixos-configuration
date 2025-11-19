{ config, lib, pkgs, ... }:

{
  options.modules.home.browsers.firefox.enable = lib.mkEnableOption "Firefox browser with theme integration";

  config = lib.mkIf config.modules.home.browsers.firefox.enable {
    programs.firefox = {
      enable = true;
      profiles.default = {
        settings = {
          # Automatically detect system dark/light theme from GTK
          "browser.theme.content-theme" = 0; # 0 = auto 
	  "browser.theme.toolbar-theme" = 0; # 0 = auto

          # Allow Firefox to use GTK dark theme when system is in dark mode
          "widget.content.allow-gtk-dark-theme" = true;

          # Automatically prefer dark/light color scheme for websites based on system theme
          "layout.css.prefers-color-scheme.content-override" = 2; # 2 = follow system

          # Enable userChrome.css support for custom UI theming if needed
          "toolkit.legacyUserProfileCustomizations.stylesheets" = true;

          # Use system theme for private windows too
          "browser.theme.dark-private-windows" = false; # follow system
        };
      };
    };

    home.sessionVariables.BROWSER = "firefox";
  };
}
