{ config, lib, pkgs, ... }:

{
  options.modules.home.services.battery-notifier.enable = lib.mkEnableOption "Battery notifier service";

  config = lib.mkIf config.modules.home.services.battery-notifier.enable {
    systemd.user.services.battery-notifier = {
      Unit.Description = "Battery notifier";
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.writeShellScript "run-battery-notifier" ''
          bat=$(upower -e | grep -m1 battery || true)
          [ -z "''${bat:-}" ] && exit 0
          info=$(upower -i "$bat")
          percent=$(printf '%s\n' "$info" | awk -F': *' '/percentage/ {gsub(/%/,"",$2); print int($2)}')
          state=$(printf '%s\n' "$info" | awk -F': *' '/state/ {print $2}')
          on_ac=$(printf '%s\n' "$info" | awk -F': *' '/online/ {print $2}' | tail -n1)
          cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/battery-notifier"
          mkdir -p "$cache_dir"
          last_file="$cache_dir/last.state"
          last=""
          [ -f "$last_file" ] && last=$(cat "$last_file")
          notify=false
          level="normal"
          msg=""
          icon=""
          if [ "$state" = "discharging" ] && [ "$on_ac" != "yes" ] && [ "''${percent}" -lt 10 ]; then
            notify=true
            if [ "''${percent}" -le 5 ]; then
              level="critical"; msg="Critical battery (''${percent}%). Plug in now."; icon="battery-caution"
            else
              level="critical"; msg="Low battery (''${percent}%)."; icon="battery-low"
            fi
          fi
          current_key="''${state}:''${percent}:''${on_ac}"
          if [ "$current_key" != "$last" ] && [ "$notify" = true ]; then
            notify-send -u "$level" "Battery" "$msg" -i "$icon"
            printf '%s' "$current_key" > "$last_file"
          fi
        ''}";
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
