{ config, pkgs, lib, ... }:

{
  imports = [
    ../../modules/home/shell/cli-tools.nix
    ../../modules/home/shell/zsh.nix
    ../../modules/home/shell/starship.nix
    ../../modules/home/editors/neovim.nix
    ../../modules/home/terminal/kitty.nix
    ../../modules/home/wayland/hyprland.nix
    ../../modules/home/wayland/hyprlock.nix
    ../../modules/home/wayland/hypridle.nix
    ../../modules/home/wayland/fuzzel.nix
    ../../modules/home/wayland/wayland-tools.nix
    ../../modules/home/browsers/firefox.nix
    ../../modules/home/themes/gtk.nix
    ../../modules/home/themes/cursor.nix
    ../../modules/home/themes/fonts.nix
    ../../modules/home/applications/gui-apps.nix
    ../../modules/home/applications/obsidian.nix
    ../../modules/home/applications/keepassxc.nix
    ../../modules/home/applications/nautilus.nix
    ../../modules/home/applications/communication.nix
    ../../modules/home/media/audio-video.nix
    ../../modules/home/notifications/swaync.nix
    ../../modules/home/services/battery-notifier.nix
    ../../modules/home/scripts/system.nix
    ../../modules/home/scripts/toggles.nix
    ../../modules/home/scripts/screenshot.nix
    ../../modules/home/scripts/theme-switcher.nix
    ../../modules/home/scripts/hidpi.nix
    ../../modules/home/development/rust.nix
    ../../modules/home/development/python.nix
    ../../modules/home/development/ai-tools.nix
    ../../modules/home/development/c-cpp.nix
  ];

  # Enable all home modules
  modules.home = {
    shell = {
      cli-tools.enable = true;
      zsh.enable = true;
      starship.enable = true;
    };
    editors.neovim.enable = true;
    terminal.kitty.enable = true;
    wayland = {
      hyprland.enable = true;
      hyprlock.enable = true;
      hypridle.enable = true;
      fuzzel.enable = true;
      wayland-tools.enable = true;
    };
    browsers.firefox.enable = true;
    themes = {
      gtk.enable = true;
      cursor.enable = true;
      fonts.enable = true;
    };
    applications = {
      gui-apps.enable = true;
      obsidian.enable = true;
      keepassxc.enable = true;
      nautilus.enable = true;
      communication.enable = true;
    };
    media.audio-video.enable = true;
    notifications.swaync.enable = true;
    services.battery-notifier.enable = true;
    scripts = {
      system.enable = true;
      toggles.enable = true;
      screenshot.enable = true;
      theme-switcher.enable = true;
      hidpi.enable = true;
    };
    development = {
      rust.enable = true;
      python.enable = true;
      ai-tools.enable = true;
      c-cpp.enable = true;
    };
  };

  home.username = "jaso1024";
  home.homeDirectory = "/home/jaso1024";

  # MIME associations for default applications
  xdg.mimeApps.defaultApplications = {
    "text/html" = [ "firefox.desktop" ];
    "x-scheme-handler/http" = [ "firefox.desktop" ];
    "x-scheme-handler/https" = [ "firefox.desktop" ];
    "x-scheme-handler/ftp" = [ "firefox.desktop" ];
  };

  # Required by Home Manager
  home.stateVersion = "24.11";
}
