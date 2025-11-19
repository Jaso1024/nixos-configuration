{ config, lib, pkgs, ... }:

{
  options.modules.home.services.battery-notifier.enable = lib.mkEnableOption "Battery notifier service";

  config = lib.mkIf config.modules.home.services.battery-notifier.enable {
    systemd.user.services.battery-notifier = {
      Unit.Description = "Battery notifier";
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.writeShellScript "run-battery-notifier" ''exec battery-notifier''}";
      };
      Install.WantedBy = [ "default.target" ];
    };

    systemd.user.timers.battery-notifier = {
      Unit.Description = "Run battery notifier periodically";
      Timer = {
        OnBootSec = "1m";
        OnUnitActiveSec = "2m";
        Unit = "battery-notifier.service";
      };
      Install.WantedBy = [ "timers.target" ];
    };

    # XDG configuration for btop
    xdg.configFile."btop/btop.conf".text = ''
      # btop.conf - managed by Home Manager
      # A calmer, htop-like look
      color_theme = "TTY"
      theme_background = False
      truecolor = True
      rounded_corners = False
      graph_symbol = "block"
      proc_gradient = False
      update_ms = 1500
    '';
  };
}
