{ inputs, lib, config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/boot.nix
    ../../modules/system/locale.nix
    ../../modules/system/networking.nix
    ../../modules/system/audio.nix
    ../../modules/system/bluetooth.nix
    ../../modules/system/docker.nix
    ../../modules/system/gaming.nix
    ../../modules/system/printing.nix
    ../../modules/system/nix.nix
  ];

  # Enable all system modules
  modules.system = {
    boot.enable = true;
    locale.enable = true;
    networking.enable = true;
    audio.enable = true;
    bluetooth.enable = true;
    docker.enable = true;
    gaming.enable = true;
    printing.enable = true;
    nix.enable = true;
  };

  # Wayland + Hyprland + SDDM
  services.xserver.enable = true;
  services.xserver.xkb.options = "caps:ctrl_modifier";
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # XDG portals for Wayland screen sharing
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-hyprland ];
  };

  # Power device info for battery monitoring
  services.upower.enable = true;

  # NetworkManager applet (provides a Wi-Fi tray UI)
  programs.nm-applet.enable = true;

  # Users
  users.users.jaso1024 = {
    isNormalUser = true;
    description = "jaso1024";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.zsh;
  };

  # Shells
  programs.zsh.enable = true;

  # System packages (services and system daemons only - hybrid approach)
  environment.systemPackages = with pkgs; [
    neovim
    wget
    awscli2
    hyprlock
    hypridle
    openssl
    brightnessctl
    wireplumber  # provides `wpctl` for volume/mic control
    playerctl    # MPRIS media control (play/pause/next/prev)
    claude-code  # Anthropic's CLI (from nixpkgs unstable)
  ];

  # Allow non-root control of backlight using brightnessctl (udev rule)
  services.udev.packages = [ pkgs.brightnessctl ];

  # Make kitty the default terminal for system processes
  environment.variables.TERMINAL = "kitty";

  # Home Manager: back up clobbered files instead of failing
  home-manager.backupFileExtension = "hm-bak";

  # PAM entry for hyprlock authentication
  security.pam.services.hyprlock = {};

  # Keep stateVersion at initial install release
  system.stateVersion = "24.11"; # Do not change without reading the manual
}
