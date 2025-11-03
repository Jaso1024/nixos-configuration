{ inputs, lib, config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hostname & networking
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Time & locale
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Wayland + Hyprland + SDDM
  services.xserver.enable = true;
  # Keyboard: make Caps behave as Control at the XKB level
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

  # Printing
  services.printing.enable = true;

  # Bluetooth stack + Blueman integration
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # NetworkManager applet (provides a Wi‑Fi tray UI)
  programs.nm-applet.enable = true;

  # Power device info for battery monitoring
  services.upower.enable = true;

  # PipeWire audio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Users
  users.users.jaso1024 = {
    isNormalUser = true;
    description = "jaso1024";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.zsh;
  };

  # Shells
  programs.zsh.enable = true;

  # System packages
  environment.systemPackages = with pkgs; [
    neovim
    wget
    kitty
    firefox
    hyprland
  ];

  # Make kitty the default terminal for system processes
  environment.variables.TERMINAL = "kitty";

  # Nix settings and Flakes
  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    warn-dirty = false;
  };

  # Home Manager: back up clobbered files instead of failing
  home-manager.backupFileExtension = "hm-bak";

  # Keep stateVersion at initial install release
  system.stateVersion = "24.11"; # Do not change without reading the manual
}
