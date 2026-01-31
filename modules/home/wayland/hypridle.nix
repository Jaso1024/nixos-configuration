{ config, lib, pkgs, ... }:

{
  options.modules.home.wayland.hypridle.enable = lib.mkEnableOption "Hypridle idle management daemon";

  config = lib.mkIf config.modules.home.wayland.hypridle.enable {
    xdg.configFile."hypr/hypridle.conf".text = ''
      general {
        lock_cmd = pidof hyprlock >/dev/null || hyprlock
        before_sleep_cmd = loginctl lock-session
        after_sleep_cmd = hyprctl dispatch dpms on
      }

      listener {
        timeout = 1800             # 30 minutes
        on-timeout = pidof hyprlock >/dev/null || hyprlock
      }

      listener {
        timeout = 1860             # 31 minutes
        on-timeout = hyprctl dispatch dpms off
        on-resume  = hyprctl dispatch dpms on
      }

      listener {
        timeout = 3600             # 60 minutes
        on-timeout = systemctl suspend
      }
    '';
  };
}
