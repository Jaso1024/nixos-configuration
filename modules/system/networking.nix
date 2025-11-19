{ config, lib, pkgs, ... }:

{
  options.modules.system.networking.enable = lib.mkEnableOption "networking configuration";

  config = lib.mkIf config.modules.system.networking.enable {
    networking.hostName = "nixos";
    networking.networkmanager.enable = true;

    # Enable tailscale
    services.tailscale.enable = true;

    # Enable the OpenSSH daemon
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };

    # Open ports in the firewall
    networking.firewall.enable = true;
    networking.firewall.trustedInterfaces = [ "tailscale0" ];
    networking.firewall.allowedTCPPorts = [ ];
    networking.firewall.allowedUDPPorts = [ ];

    # Allow SSH only on tailscale
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 22 ];
  };
}
